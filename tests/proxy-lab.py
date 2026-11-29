#!/usr/bin/env python3
"""proxy-lab.py : proxy HTTP de laboratoire pour le test T11.

Il tient la place du proxy d'entreprise du jour J, sur la machine de dev :

- requêtes HTTP en forme absolue (« GET http://hote/chemin ») relayées, avec
  connexions persistantes et requêtes en file (apt en envoie dix d'avance) ;
- méthode CONNECT pour le HTTPS : un tunnel d'octets, rien n'est déchiffré ;
- une ligne de journal par requête terminée.

Deux réglages imitent un proxy d'entreprise moins commode :

- --identifiants : le proxy exige un identifiant. Comme un proxy lié à un
  annuaire, il annonce trois méthodes (Negotiate, NTLM, Basic) et n'accepte
  que Basic ;
- --dechiffrer : le proxy se met à la place du site dans chaque tunnel et
  présente son propre certificat, que le client ne connaît pas. Il ne relaie
  alors rien du HTTPS : seul le refus du client est observé.

Il n'écoute que sur 127.0.0.1 : la cible le joint par un tunnel SSH inverse.
Il ne relaie que vers des adresses publiques, port 80 en clair et port 443 par
CONNECT, comme le réglage d'origine d'un proxy Squid. La cible ne peut donc
pas s'en servir pour atteindre la machine de dev ou le réseau du lab.

Bibliothèque standard de Python seulement.

Usage :
    proxy-lab.py --port 18128 --journal proxy.log
    proxy-lab.py --port 18129 --journal strict.log --identifiants lab:secret
    proxy-lab.py --port 18130 --journal dechiffre.log --dechiffrer certificat-et-cle.pem

Journal, champs séparés par une espace :
    date  méthode  hôte  port  code  octets  durée_ms  détail
« octets » compte ce qui est revenu du serveur vers le client. « détail » est
le chemin demandé (HTTP), ou le compte des octets montants et la cause de la
fin (CONNECT), ou la raison d'un refus. Les codes 400, 403, 407, 501, 502 et
504 accompagnés d'une raison viennent du proxy lui-même.

Arrêt propre sur SIGTERM, SIGINT ou SIGHUP : les connexions en cours sont
coupées, leurs lignes écrites, le port rendu. Code de retour 0, ou 3 si des
lignes du journal n'ont pas pu être écrites. Sur SIGUSR1, le proxy dit combien
de connexions sont en cours. Les messages de service (démarrage, arrêt, état,
erreurs internes) vont sur la sortie d'erreur.
"""

import argparse
import base64
import hmac
import http.client
import http.server
import ipaddress
import select
import signal
import socket
import socketserver
import ssl
import sys
import threading
import time
import urllib.parse

ADRESSE_ECOUTE = "127.0.0.1"
BLOC = 65536
CORPS_MAX = 64 * 1024 * 1024
# Après la fermeture d'un sens d'un tunnel, l'autre sens a ce délai de silence.
DELAI_DEMI_FERMETURE = 5.0
# Attente des connexions en cours à l'arrêt.
DELAI_ARRET = 3.0
# Méthodes rejouables sans risque sur une connexion neuve.
METHODES_SURES = frozenset(("GET", "HEAD", "OPTIONS"))
# En-têtes propres à une connexion, jamais relayés (RFC 9110, section 7.6.1).
EN_TETES_DE_SAUT = frozenset((
    "connection",
    "keep-alive",
    "proxy-authenticate",
    "proxy-authorization",
    "proxy-connection",
    "te",
    "trailer",
    "transfer-encoding",
    "upgrade",
))
LIBELLES = {
    400: "Bad Request",
    403: "Forbidden",
    407: "Proxy Authentication Required",
    413: "Content Too Large",
    501: "Not Implemented",
    502: "Bad Gateway",
    504: "Gateway Timeout",
}


class Refus(Exception):
    """Réponse d'erreur produite par le proxy lui-même."""

    def __init__(self, code, raison):
        super().__init__(raison)
        self.code = code
        self.raison = raison


def message(texte):
    """Message de service, hors journal des requêtes."""
    print("proxy-lab : %s" % texte, file=sys.stderr, flush=True)


def propre(valeur, espaces=False):
    """Rend un champ de journal sans caractère de contrôle, et sans espace
    sauf pour le dernier champ."""
    texte = str(valeur)
    return "".join(c if c.isprintable() and (espaces or not c.isspace()) else "?" for c in texte) or "-"


class Journal:
    """Une ligne par requête, écrite d'un bloc, même avec plusieurs fils."""

    def __init__(self, chemin):
        self._verrou = threading.Lock()
        if chemin:
            self._fichier = open(chemin, "a", encoding="utf-8")
        else:
            self._fichier = sys.stdout
        self.nombre = 0
        self.pertes = 0

    def ecrire(self, methode, hote, port, code, octets, debut, detail=""):
        duree_ms = int((time.monotonic() - debut) * 1000)
        champs = (
            time.strftime("%Y-%m-%dT%H:%M:%S"),
            propre(methode or "?"),
            propre(hote or "-"),
            propre(port or "-"),
            propre(code),
            str(int(octets)),
            str(duree_ms),
            propre(detail, espaces=True)[:300],
        )
        with self._verrou:
            try:
                self._fichier.write(" ".join(champs) + "\n")
                self._fichier.flush()
            except (OSError, ValueError) as erreur:
                # Disque plein, fichier retiré : le relais continue, l'arrêt le dira.
                if self.pertes == 0:
                    message("JOURNAL INCOMPLET : écriture impossible (%s)" % erreur)
                self.pertes += 1
                return
            self.nombre += 1


class Suivi:
    """Connexions en cours, pour les couper à l'arrêt."""

    def __init__(self):
        self._verrou = threading.Lock()
        self._ouvertes = set()
        self._actifs = 0
        self.repos = threading.Event()
        self.repos.set()

    def entrer(self):
        with self._verrou:
            self._actifs += 1
            self.repos.clear()

    def sortir(self):
        with self._verrou:
            self._actifs -= 1
            if self._actifs <= 0:
                self.repos.set()

    def actifs(self):
        with self._verrou:
            return self._actifs

    def suivre(self, connexion):
        with self._verrou:
            self._ouvertes.add(connexion)

    def oublier(self, connexion):
        with self._verrou:
            self._ouvertes.discard(connexion)

    def couper(self):
        with self._verrou:
            ouvertes = list(self._ouvertes)
        for connexion in ouvertes:
            try:
                connexion.shutdown(socket.SHUT_RDWR)
            except OSError:
                pass


class Reglages:
    def __init__(self, arguments):
        self.identifiants = arguments.identifiants
        self.dechiffrement = None
        if arguments.dechiffrer:
            self.dechiffrement = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
            self.dechiffrement.load_cert_chain(arguments.dechiffrer)
        self.ports_http = lire_ports(arguments.ports_http)
        self.ports_connect = lire_ports(arguments.ports_connect)
        self.local = arguments.destinations_locales
        self.delai_connexion = arguments.delai_connexion
        self.delai_inactivite = arguments.delai_inactivite


def lire_ports(texte):
    """« 80,8080 » donne {80, 8080} ; « tous » donne None (aucune limite)."""
    if texte.strip().lower() == "tous":
        return None
    ports = set()
    for morceau in texte.split(","):
        port = int(morceau)
        if not 0 < port < 65536:
            raise ValueError("port hors limites : %s" % morceau)
        ports.add(port)
    return ports


def identifiants_valides(entete, attendus):
    genre, _, valeur = entete.strip().partition(" ")
    if genre.lower() != "basic":
        return False
    try:
        recus = base64.b64decode(valeur.strip(), validate=True)
    except ValueError:
        return False
    return hmac.compare_digest(recus, attendus.encode("utf-8"))


def ouvrir_amont(hote, port, reglages):
    """Rend une connexion vers hote:port, ou lève Refus.

    Seules les adresses publiques sont acceptées, sauf réglage contraire.
    """
    try:
        infos = socket.getaddrinfo(hote, port, type=socket.SOCK_STREAM)
    except socket.gaierror as erreur:
        raise Refus(502, "nom introuvable : %s" % hote) from erreur
    except (UnicodeError, ValueError, OverflowError) as erreur:
        raise Refus(400, "nom d'hôte illisible") from erreur
    candidats = []
    for famille, genre, protocole, _nom, adresse in infos:
        try:
            ip = ipaddress.ip_address(adresse[0].split("%")[0])
        except ValueError:
            continue
        if ip.version == 6 and ip.ipv4_mapped is not None:
            ip = ip.ipv4_mapped
        if reglages.local or ip.is_global:
            candidats.append((famille, genre, protocole, adresse))
    if not candidats:
        raise Refus(403, "destination non publique : %s" % hote)
    # IPv4 d'abord : pas d'attente sur une route IPv6 absente.
    candidats.sort(key=lambda candidat: candidat[0] != socket.AF_INET)
    limite = time.monotonic() + 2 * reglages.delai_connexion
    derniere = None
    for famille, genre, protocole, adresse in candidats:
        if time.monotonic() > limite:
            break
        connexion = socket.socket(famille, genre, protocole)
        connexion.settimeout(reglages.delai_connexion)
        try:
            connexion.connect(adresse)
        except OSError as erreur:
            connexion.close()
            derniere = erreur
            continue
        connexion.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
        connexion.settimeout(reglages.delai_inactivite)
        return connexion
    if isinstance(derniere, TimeoutError):
        raise Refus(504, "pas de réponse de %s:%s" % (hote, port))
    raise Refus(502, "connexion impossible vers %s:%s (%s)" % (hote, port, derniere))


class ConnexionAmont(http.client.HTTPConnection):
    """Connexion HTTP vers le serveur d'origine, ouverte par ouvrir_amont."""

    def __init__(self, hote, port, reglages):
        super().__init__(hote, port, timeout=reglages.delai_inactivite)
        self._reglages = reglages

    def connect(self):
        self.sock = ouvrir_amont(self.host, self.port, self._reglages)


class Tunnel:
    """Relais d'octets dans les deux sens, un fil par sens."""

    def __init__(self, client, amont, reglages, arret):
        self.client = client
        self.amont = amont
        self.delai_inactivite = reglages.delai_inactivite
        self.arret = arret
        self.fini = threading.Event()
        self.dernier = time.monotonic()
        self.demi = None
        self.cause = ""
        self.montants = 0
        self.descendants = 0

    def _pomper(self, source, destination, montant):
        try:
            while not self.fini.is_set():
                if self.arret.is_set():
                    self.cause = self.cause or "arrêt du proxy"
                    self.fini.set()
                    break
                prets, _, _ = select.select([source], [], [], 1.0)
                if not prets:
                    silence = time.monotonic() - self.dernier
                    if silence > self.delai_inactivite:
                        self.cause = self.cause or "inactivité"
                        self.fini.set()
                    elif self.demi is not None and silence > DELAI_DEMI_FERMETURE:
                        self.fini.set()
                    continue
                bloc = source.recv(BLOC)
                if not bloc:
                    break
                destination.sendall(bloc)
                self.dernier = time.monotonic()
                if montant:
                    self.montants += len(bloc)
                else:
                    self.descendants += len(bloc)
        except (OSError, ValueError) as erreur:
            self.cause = self.cause or type(erreur).__name__
            self.fini.set()
        finally:
            if self.demi is None:
                self.demi = time.monotonic()
                self.dernier = self.demi
            try:
                destination.shutdown(socket.SHUT_WR)
            except OSError:
                pass

    def relayer(self):
        fil = threading.Thread(target=self._pomper, args=(self.client, self.amont, True), daemon=True)
        fil.start()
        self._pomper(self.amont, self.client, False)
        fil.join()


class Relais(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    server_version = "proxy-lab"
    sys_version = ""
    # Lecture sans tampon : aucun octet du client ne reste dans un tampon au
    # moment où la connexion devient un tunnel.
    rbufsize = 0

    def setup(self):
        self.timeout = self.server.reglages.delai_inactivite
        self.amonts = {}
        super().setup()
        # Après setup : si elle échoue, finish n'est pas appelée.
        self.server.suivi.entrer()
        self.server.suivi.suivre(self.connection)

    def finish(self):
        try:
            for amont in self.amonts.values():
                amont.close()
            self.amonts.clear()
            self.server.suivi.oublier(self.connection)
            super().finish()
        except OSError:
            pass
        finally:
            self.server.suivi.sortir()

    def log_message(self, format, *args):  # pylint: disable=redefined-builtin
        # Les requêtes vont dans le journal ; ceci ne sert qu'aux incidents.
        message("%s : %s" % (self.client_address[1], format % args))

    def log_request(self, code="-", size="-"):
        pass

    def send_error(self, code, message=None, explain=None):  # pylint: disable=redefined-outer-name
        # Requête refusée par l'analyseur (ligne illisible, en-têtes trop longs).
        self.server.journal.ecrire(
            getattr(self, "command", None), "-", "-", code, 0, time.monotonic(), message or "requête illisible"
        )
        super().send_error(code, message, explain)

    def __getattr__(self, nom):
        # Toutes les méthodes HTTP passent par le même relais.
        if nom.startswith("do_"):
            return self.relayer
        raise AttributeError(nom)

    # --- Communs -----------------------------------------------------------

    def _controler_acces(self, methode, hote, port):
        reglages = self.server.reglages
        if reglages.identifiants is not None:
            recu = self.headers.get("Proxy-Authorization", "")
            if not identifiants_valides(recu, reglages.identifiants):
                raise Refus(407, "identifiant du proxy absent ou faux")
        ports = reglages.ports_connect if methode == "CONNECT" else reglages.ports_http
        if ports is not None and port not in ports:
            raise Refus(403, "port %s refusé pour %s" % (port, methode))

    def _refuser(self, refus, methode, hote, port, debut):
        corps = ("proxy-lab : %s\n" % refus.raison).encode("utf-8")
        lignes = [
            "HTTP/1.1 %d %s" % (refus.code, LIBELLES.get(refus.code, "Error")),
            "Content-Type: text/plain; charset=utf-8",
            "Content-Length: %d" % len(corps),
            "Proxy-Agent: proxy-lab",
            "Connection: close",
        ]
        if refus.code == 407:
            # Comme un proxy lié à un annuaire : trois méthodes, Basic en dernier.
            lignes.append("Proxy-Authenticate: Negotiate")
            lignes.append("Proxy-Authenticate: NTLM")
            lignes.append('Proxy-Authenticate: Basic realm="proxy-lab"')
        self.close_connection = True
        entete = ("\r\n".join(lignes) + "\r\n\r\n").encode("ascii")
        try:
            self.wfile.write(entete if methode == "HEAD" else entete + corps)
        except OSError:
            pass
        self.server.journal.ecrire(methode, hote, port, refus.code, 0, debut, refus.raison)

    # --- HTTP en clair ------------------------------------------------------

    def relayer(self):
        debut = time.monotonic()
        methode = self.command
        hote, port, chemin = "-", 0, self.path
        try:
            try:
                url = urllib.parse.urlsplit(self.path)
                port = url.port or 80
            except ValueError as erreur:
                raise Refus(400, "adresse illisible") from erreur
            if url.scheme.lower() != "http" or not url.hostname:
                raise Refus(400, "requête de proxy attendue en forme absolue : http://hôte/chemin")
            hote = url.hostname
            chemin = (url.path or "/") + ("?" + url.query if url.query else "")
            if self.headers.get("Proxy-Connection", "").strip().lower() == "close":
                self.close_connection = True
            self._controler_acces(methode, hote, port)
            corps = self._lire_corps()
            reponse, amont = self._interroger(methode, hote, port, chemin, corps)
        except Refus as refus:
            self._refuser(refus, methode, hote, port, debut)
            return
        except OSError as erreur:
            # Le client est parti pendant l'envoi de sa requête.
            self.close_connection = True
            self.server.journal.ecrire(methode, hote, port, 499, 0, debut, "client : %s" % type(erreur).__name__)
            return
        octets, incident = self._renvoyer(reponse, amont, (hote, port))
        self.server.journal.ecrire(
            methode, hote, port, reponse.status, octets, debut, chemin + (" [%s]" % incident if incident else "")
        )

    def _lire_corps(self):
        if "chunked" in self.headers.get("Transfer-Encoding", "").lower():
            raise Refus(501, "corps de requête en morceaux : non géré par ce proxy")
        annonce = self.headers.get("Content-Length")
        if annonce is None:
            return None
        try:
            reste = int(annonce)
        except ValueError as erreur:
            raise Refus(400, "Content-Length illisible") from erreur
        if reste < 0:
            raise Refus(400, "Content-Length négatif")
        if reste > CORPS_MAX:
            raise Refus(413, "corps de requête trop long")
        morceaux = []
        while reste > 0:
            bloc = self.rfile.read(min(reste, BLOC))
            if not bloc:
                raise Refus(400, "corps de requête incomplet")
            morceaux.append(bloc)
            reste -= len(bloc)
        return b"".join(morceaux)

    def _interroger(self, methode, hote, port, chemin, corps):
        """Envoie la requête au serveur d'origine, rend (réponse, connexion)."""
        cle = (hote, port)
        exclus = set(EN_TETES_DE_SAUT)
        exclus.update(nom.strip().lower() for nom in self.headers.get("Connection", "").split(","))
        for essai in (1, 2):
            amont = self.amonts.pop(cle, None)
            if amont is not None and methode not in METHODES_SURES:
                # Une requête non rejouable part toujours sur une connexion neuve.
                amont.close()
                amont = None
            reutilisee = amont is not None
            if amont is None:
                amont = ConnexionAmont(hote, port, self.server.reglages)
            try:
                amont.putrequest(methode, chemin, skip_host=True, skip_accept_encoding=True)
                hote_annonce = False
                for nom, valeur in self.headers.items():
                    bas = nom.lower()
                    if bas in exclus:
                        continue
                    if bas == "host":
                        hote_annonce = True
                    amont.putheader(nom, valeur)
                if not hote_annonce:
                    amont.putheader("Host", hote if port == 80 else "%s:%d" % (hote, port))
                amont.endheaders(corps)
                return amont.getresponse(), amont
            except Refus:
                amont.close()
                raise
            except (ValueError, http.client.InvalidURL) as erreur:
                amont.close()
                raise Refus(400, "requête refusée : %s" % erreur) from erreur
            except (http.client.HTTPException, OSError) as erreur:
                amont.close()
                if reutilisee and essai == 1:
                    # Le serveur a fermé une connexion gardée ouverte : on rejoue.
                    continue
                if isinstance(erreur, TimeoutError):
                    raise Refus(504, "pas de réponse de %s:%s" % (hote, port)) from erreur
                raise Refus(502, "échange impossible avec %s:%s (%s)" % (hote, port, type(erreur).__name__)) from erreur
        raise Refus(502, "échange impossible avec %s:%s" % (hote, port))

    def _renvoyer(self, reponse, amont, cle):
        """Renvoie la réponse au client. Rend (octets du corps, incident)."""
        sans_corps = self.command == "HEAD" or reponse.status in (204, 304) or reponse.status < 200
        en_morceaux = bool(reponse.chunked)
        if sans_corps:
            mode = "aucun"
        elif en_morceaux and self.request_version == "HTTP/1.1":
            mode = "morceaux"
        elif not en_morceaux and reponse.length is not None:
            mode = "longueur"
        else:
            # Corps délimité par la fermeture de la connexion.
            mode = "fermeture"
            self.close_connection = True

        exclus = set(EN_TETES_DE_SAUT)
        exclus.update(nom.strip().lower() for nom in (reponse.getheader("Connection") or "").split(","))
        lignes = ["HTTP/1.1 %d %s" % (reponse.status, reponse.reason or "")]
        for nom, valeur in reponse.getheaders():
            bas = nom.lower()
            if bas in exclus or (bas == "content-length" and en_morceaux):
                continue
            lignes.append("%s: %s" % (nom, valeur.replace("\r", " ").replace("\n", " ")))
        lignes.append("Via: 1.1 proxy-lab")
        if mode == "morceaux":
            lignes.append("Transfer-Encoding: chunked")
        lignes.append("Connection: close" if self.close_connection else "Connection: keep-alive")

        attendus = reponse.length if mode == "longueur" else None
        octets = 0
        incident = ""
        try:
            self.wfile.write(("\r\n".join(lignes) + "\r\n\r\n").encode("latin-1", "replace"))
            if mode == "aucun":
                reponse.read()
            else:
                while True:
                    bloc = reponse.read1(BLOC)
                    if not bloc:
                        break
                    octets += len(bloc)
                    if mode == "morceaux":
                        self.wfile.write(b"%x\r\n%s\r\n" % (len(bloc), bloc))
                    else:
                        self.wfile.write(bloc)
                if attendus is not None and octets != attendus:
                    incident = "réponse tronquée : %d octets sur %d" % (octets, attendus)
                elif mode == "morceaux":
                    self.wfile.write(b"0\r\n\r\n")
        except (http.client.HTTPException, OSError) as erreur:
            incident = "coupure : %s" % type(erreur).__name__

        if incident:
            # Le client doit voir la coupure : pas de fin propre, connexion fermée.
            self.close_connection = True
            amont.close()
        elif reponse.will_close or mode == "fermeture" or not reponse.isclosed():
            amont.close()
        else:
            self.amonts[cle] = amont
        return octets, incident

    # --- CONNECT ------------------------------------------------------------

    def do_CONNECT(self):  # pylint: disable=invalid-name
        debut = time.monotonic()
        hote, port = "-", 0
        self.close_connection = True
        try:
            hote, port = decouper_autorite(self.path)
            self._controler_acces("CONNECT", hote, port)
            if self.server.reglages.dechiffrement is not None:
                self._dechiffrer(hote, port, debut)
                return
            amont = ouvrir_amont(hote, port, self.server.reglages)
        except Refus as refus:
            self._refuser(refus, "CONNECT", hote, port, debut)
            return
        tunnel = Tunnel(self.connection, amont, self.server.reglages, self.server.arret)
        self.server.suivi.suivre(amont)
        try:
            self.wfile.write(b"HTTP/1.1 200 Connection established\r\nProxy-Agent: proxy-lab\r\n\r\n")
            tunnel.relayer()
        except OSError as erreur:
            tunnel.cause = tunnel.cause or type(erreur).__name__
        finally:
            self.server.suivi.oublier(amont)
            amont.close()
        if self.server.arret.is_set():
            tunnel.cause = "arrêt du proxy"
        detail = "montants=%d" % tunnel.montants
        if tunnel.cause:
            detail += " [%s]" % tunnel.cause
        self.server.journal.ecrire("CONNECT", hote, port, 200, tunnel.descendants, debut, detail)

    def _dechiffrer(self, hote, port, debut):
        """Se met à la place du site : le client doit refuser le certificat."""
        detail = "déchiffrement : certificat refusé par le client"
        try:
            self.wfile.write(b"HTTP/1.1 200 Connection established\r\nProxy-Agent: proxy-lab\r\n\r\n")
            self.connection.settimeout(10.0)
            chiffree = self.server.reglages.dechiffrement.wrap_socket(self.connection, server_side=True)
            # Un client qui accepte le certificat envoie sa requête ; celui qui
            # le refuse ferme la connexion. Rien n'est relayé dans les deux cas.
            if chiffree.recv(1):
                detail = "déchiffrement : certificat accepté par le client"
            chiffree.close()
        except (OSError, ValueError) as erreur:
            detail += " (%s)" % type(erreur).__name__
        self.server.journal.ecrire("CONNECT", hote, port, 200, 0, debut, detail)


def decouper_autorite(autorite):
    """« hote:port » ou « [ipv6]:port » donne (hote, port)."""
    hote, separateur, port = autorite.rpartition(":")
    if not separateur or not hote or not port.isdigit():
        raise Refus(400, "CONNECT attend hôte:port")
    numero = int(port)
    if not 0 < numero < 65536:
        raise Refus(400, "port hors limites")
    return hote.strip("[]").lower(), numero


class Serveur(socketserver.ThreadingMixIn, socketserver.TCPServer):
    allow_reuse_address = True
    daemon_threads = True
    block_on_close = False
    request_queue_size = 128

    def __init__(self, adresse, reglages, journal):
        self.reglages = reglages
        self.journal = journal
        self.suivi = Suivi()
        self.arret = threading.Event()
        super().__init__(adresse, Relais)

    def handle_error(self, request, client_address):
        erreur = sys.exc_info()[1]
        if isinstance(erreur, (ConnectionError, TimeoutError)):
            # Client parti sans prévenir : rien d'anormal pour un proxy.
            return
        message("ERREUR INTERNE pendant une requête de %s" % (client_address,))
        super().handle_error(request, client_address)


def lire_arguments():
    analyseur = argparse.ArgumentParser(
        description="Proxy HTTP de laboratoire (GET en forme absolue et CONNECT), en écoute sur 127.0.0.1 seulement."
    )
    analyseur.add_argument("--port", type=int, required=True, help="port d'écoute sur 127.0.0.1")
    analyseur.add_argument("--journal", default="", help="fichier du journal des requêtes (par défaut : sortie standard)")
    analyseur.add_argument(
        "--identifiants", metavar="NOM:MOT", default=None, help="exige cet identifiant (authentification Basic), sinon 407"
    )
    analyseur.add_argument(
        "--dechiffrer",
        metavar="FICHIER",
        default="",
        help="présente ce certificat (fichier PEM, clé comprise) à la place du site dans chaque tunnel CONNECT",
    )
    analyseur.add_argument("--ports-http", default="80", help="ports acceptés en clair (défaut : 80 ; « tous » pour tout accepter)")
    analyseur.add_argument("--ports-connect", default="443", help="ports acceptés par CONNECT (défaut : 443 ; « tous »)")
    analyseur.add_argument(
        "--destinations-locales",
        action="store_true",
        help="accepte aussi les adresses non publiques (essais du proxy lui-même, jamais pendant un cycle)",
    )
    analyseur.add_argument("--delai-connexion", type=float, default=15.0, help="secondes pour joindre un serveur (défaut : 15)")
    analyseur.add_argument(
        "--delai-inactivite", type=float, default=120.0, help="secondes de silence avant de fermer une connexion (défaut : 120)"
    )
    arguments = analyseur.parse_args()
    if not 1024 <= arguments.port <= 65535:
        analyseur.error("--port doit être entre 1024 et 65535")
    if arguments.identifiants is not None and ":" not in arguments.identifiants:
        analyseur.error("--identifiants attend NOM:MOT")
    if arguments.delai_connexion <= 0 or arguments.delai_inactivite <= 0:
        analyseur.error("les délais doivent être positifs")
    try:
        reglages = Reglages(arguments)
    except (ValueError, OSError) as erreur:
        analyseur.error(str(erreur))
    return arguments, reglages


def principal():
    arguments, reglages = lire_arguments()
    try:
        journal = Journal(arguments.journal)
    except OSError as erreur:
        message("journal impossible à ouvrir : %s" % erreur)
        return 1
    try:
        serveur = Serveur((ADRESSE_ECOUTE, arguments.port), reglages, journal)
    except OSError as erreur:
        message("écoute impossible sur %s:%d : %s" % (ADRESSE_ECOUTE, arguments.port, erreur))
        return 1

    def demander_arret(numero, _cadre):
        if not serveur.arret.is_set():
            serveur.arret.set()
            message("signal %s reçu, arrêt" % signal.Signals(numero).name)
            # shutdown() attend la fin de serve_forever : jamais depuis le fil principal.
            threading.Thread(target=serveur.shutdown, daemon=True).start()

    def dire_etat(_numero, _cadre):
        # Le banc attend « 0 » avant de lire le journal : un tunnel ne s'y
        # inscrit qu'à sa fermeture.
        message("connexions en cours : %d" % serveur.suivi.actifs())

    for numero in (signal.SIGTERM, signal.SIGINT, signal.SIGHUP):
        signal.signal(numero, demander_arret)
    signal.signal(signal.SIGUSR1, dire_etat)

    message(
        "en écoute sur %s:%d (identifiant %s, HTTPS %s, destinations %s)"
        % (
            ADRESSE_ECOUTE,
            arguments.port,
            "exigé" if reglages.identifiants is not None else "non exigé",
            "déchiffré" if reglages.dechiffrement is not None else "relayé sans être lu",
            "locales comprises" if reglages.local else "publiques seulement",
        )
    )
    try:
        serveur.serve_forever(poll_interval=0.2)
    finally:
        serveur.arret.set()
        serveur.server_close()
        serveur.suivi.couper()
        au_repos = serveur.suivi.repos.wait(DELAI_ARRET)
        message(
            "arrêté, %d requête(s) au journal%s%s"
            % (
                journal.nombre,
                "" if au_repos else ", des connexions étaient encore en cours",
                ", %d ligne(s) perdue(s)" % journal.pertes if journal.pertes else "",
            )
        )
    # Un journal incomplet ne peut pas servir de preuve : le banc doit le voir.
    return 3 if journal.pertes else 0


if __name__ == "__main__":
    sys.exit(principal())
