# Cahier des charges : journée découverte Linux pour un stagiaire de 3e

Ce document est la source de vérité du projet. Il décrit ce que le dépôt doit produire, pas comment l'écrire ligne par ligne. En cas de doute ou de contradiction, demander à Mathieu plutôt que deviner.

## 1. Contexte

- Public : un stagiaire de 3e (14-15 ans) en stage d'observation, une seule journée. Niveau inconnu, à considérer comme n'ayant jamais ouvert un terminal. Francophone, clavier AZERTY.
- Encadrant : Mathieu, administrateur système Linux, assis à côté. Il doit pouvoir continuer à travailler pendant que le stagiaire avance seul.
- Contrainte forte : Mathieu n'a aucun accès au poste du stagiaire avant le jour J. Sur place, il crée une VM, installe l'OS, lance une seule commande, et tout doit être prêt. Aucun temps de configuration ni de débogage n'est acceptable ce jour-là.
- Conséquence : tout ce qui peut échouer doit avoir échoué avant, dans le lab, sur une VM identique à celle du jour J. La fiabilité passe avant la richesse fonctionnelle.

## 2. Paramètres

| Paramètre | Valeur par défaut |
|---|---|
| OS cible | Ubuntu 26.04 LTS amd64 (resolute) avec environnement de bureau. Une seule ISO, figée : nom de fichier et SHA256 consignés dans le README. Version initialement prévue : 24.04 (noble) ; changement décidé par Mathieu le 27 novembre 2026, voir `docs/journal.md` pour les autres écarts validés |
| Bureau | Xubuntu recommandé (fluide en VM sans accélération 3D), Ubuntu Desktop accepté. Le provisioning ne dépend pas du bureau |
| Hyperviseur du jour J | Inconnu (VirtualBox, VMware ou Hyper-V). Le provisioning ne dépend pas de l'hyperviseur : pas d'additions invité, pas de dossier partagé, pas de passthrough USB |
| Gabarit de VM | 2 vCPU, 4 Go de RAM, 25 Go de disque, une carte réseau en NAT |
| Compte admin | Créé par Mathieu à l'installation de l'OS, nom libre, membre de `sudo` |
| Compte stagiaire | `stagiaire`, créé par le provisioning, mot de passe par défaut `linux` (option `--mot-de-passe`) |
| Prénom du stagiaire | Option `--prenom`, utilisée dans les messages d'accueil. Valeur par défaut neutre |
| Réseau du jour J | Inconnu : Internet direct, proxy, ou rien. Les trois cas sont prévus (section 4) |
| Dépôt | Public, sans secret ni information interne |

## 3. Déroulé du jour J (le parcours à rendre infaillible)

1. Mathieu crée la VM et installe l'OS depuis l'ISO figée : langue française, clavier français, compte admin, installation minimale, sans téléchargement de mises à jour.
2. Il ouvre un terminal dans sa session admin et lance une seule commande :
   - en ligne (exemple pour GitHub) : `wget -qO- https://raw.githubusercontent.com/<COMPTE>/<DEPOT>/main/bootstrap.sh | sudo bash -s -- --prenom <Prenom>`
   - hors ligne : `sudo bash <point de montage>/bootstrap.sh --prenom <Prenom>`, depuis l'ISO du bundle attachée à la VM comme lecteur CD virtuel (section 4.3)
3. Le script affiche sa progression puis un bilan. Bilan vert : Mathieu ferme sa session, le stagiaire ouvre la session `stagiaire`.

Objectifs de durée pour l'étape 2, à mesurer et à consigner : moins de 5 minutes en ligne, moins de 3 minutes hors ligne.

La commande ne doit utiliser que ce qui existe sur une installation fraîche de la cible. Ne pas supposer que `git`, `curl` ou `ansible` sont présents : le vérifier sur le snapshot propre.

## 4. Exigences de fiabilité (prioritaires sur tout le reste)

### 4.1 Bootstrap

- B1. Une seule commande, aucune question interactive. Toutes les options ont une valeur par défaut.
- B2. `bootstrap.sh` est en bash strict. Tout le corps est dans une fonction appelée à la dernière ligne, pour qu'un téléchargement tronqué n'exécute rien.
- B3. Contrôles préalables avant toute modification du système : exécution en root, distribution, version et architecture attendues, espace disque libre (échec sous 5 Go), RAM (avertissement sous 2 Go), horloge système plausible, accès au miroir apt et au dépôt git ou présence du bundle hors ligne, disposition du clavier (avertissement si ce n'est pas `fr`). Chaque échec affiche en français la cause et la commande ou l'action qui corrige.
- B4. Verrou dpkg : sur une Ubuntu fraîchement installée, les mises à jour automatiques tiennent souvent le verrou au premier démarrage. Le bootstrap doit s'en accommoder sans intervention (attente avec délai maximal et message clair, ou arrêt propre des services et timers concernés puis remise en état de dpkg). Ce cas doit être reproduit et testé.
- B5. Idempotence : relancer la commande sur une machine déjà préparée ne casse rien, ne régénère pas les codes et ne remet pas la progression à zéro. La remise à zéro est explicite (`decouverte-admin reset`).
- B6. Versions figées : tout ce qui ne vient pas d'apt est embarqué dans le dépôt, ou téléchargé depuis une URL de version précise avec vérification SHA256. Aucune dépendance à une URL `latest` le jour J.
- B7. Paquets requis et paquets optionnels sont séparés. L'échec d'un paquet optionnel n'interrompt pas le run et apparaît dans le bilan.
- B8. Installation par apt uniquement. Pas de snap, pip, npm, ni de collection ou rôle téléchargé depuis Ansible Galaxy. Pas de `apt upgrade`.
- B9. Journal complet dans `/var/log/decouverte-bootstrap.log` (root, 0600). À l'écran : étapes numérotées, puis un bilan final OK ou KO par composant, et un code de retour non nul en cas de KO.
- B10. Vérification intégrée : la dernière étape exécute `decouverte-admin verifier` (section 9.2).
- B11. Tenue au redémarrage : après un reboot, l'état est strictement le même (services, processus, fichiers).
- B12. Nettoyage : après le run, aucune trace exploitable par `stagiaire` (section 6).
- B13. Le dépôt et la référence git utilisés par le bootstrap sont surchargeables par variables d'environnement (`DECOUVERTE_REPO_URL`, `DECOUVERTE_REF`), pour tester une branche locale servie depuis la VM de dev sans rien pousser.

### 4.2 Proxy

Le bootstrap respecte `http_proxy` et `https_proxy` s'ils sont définis et accepte `--proxy URL`, appliqué à wget, apt et git pour la durée du run uniquement.

### 4.3 Mode hors ligne

- `tools/build-offline-iso.sh` produit `dist/decouverte-offline-<date>-<commit>.iso` (nom de volume `DECOUVERTE`) avec son SHA256. L'image contient : une copie du dépôt au commit testé, tous les paquets .deb requis et optionnels avec leurs dépendances sous forme de dépôt apt local, et `bootstrap.sh` à la racine.
- La liste des .deb est calculée sur le snapshot propre de la cible (transaction apt complète, dépendances et montées de version comprises). Le bundle n'est donc valable que pour l'ISO figée et le même type d'installation : l'écrire en clair dans la documentation et le contrôler dans les contrôles préalables (par exemple en comparant `/var/log/installer/media-info` à la valeur enregistrée dans le bundle, si ce fichier existe sur la cible).
- Le format ISO est voulu : on l'attache à la VM comme lecteur CD virtuel, ce qui fonctionne sur tout hyperviseur sans additions invité ni USB. Documenter le point de montage réel sur le bureau retenu, et la commande de montage manuel si le bureau ne monte pas le CD tout seul.
- Lancé depuis le bundle, le bootstrap n'effectue aucun accès réseau et doit réussir carte réseau débranchée.

## 5. Architecture attendue

- `bootstrap.sh` : installe le strict nécessaire (`git`, `ansible-core`), récupère le dépôt dans `/opt/decouverte` (root, 0700) ou utilise la copie du bundle, lance le playbook en local, puis la vérification et le nettoyage.
- Ansible : `ansible-core` seul, modules `ansible.builtin` uniquement, noms complets (FQCN), exécution `-c local`. Un rôle par composant : `base`, `comptes`, `gameshell`, `ctf`, `site_web`, `incidents`, `gadgets`, `memo`.
- Niveaux du CTF décrits par des données : un dossier par niveau (`mission.txt`, `indices.txt`, tâches de mise en place, étape correspondante du solveur). Ajouter un niveau ne doit pas demander de toucher au moteur.
- Commandes du stagiaire dans `/usr/local/bin` : `aide`, `mission`, `indice`, `valider`, `progression`, `gameshell`.
- Commande de l'encadrant : `/usr/local/sbin/decouverte-admin` (root) avec `verifier`, `etat`, `reset`, `promouvoir`, `retrograder`, `incident <n>`, `reparer`.
- État : `/var/lib/decouverte/secrets` (root, 0700, codes en clair), `/var/lib/decouverte/etat` (progression, accessible à `stagiaire`).

Arborescence indicative du dépôt :

```text
bootstrap.sh
site.yml
roles/
ctf/niveaux/NN-nom/
third_party/gameshell/
tools/      lab-reset.sh, build-offline-iso.sh
tests/      run-all.sh, solve.sh, ...
docs/       jour-J.md, depannage.md, memo-commandes.md, image-disque.md, journal.md, rapport-tests.md
README.md   SPEC.md   CLAUDE.md
```

## 6. Comptes, droits et étanchéité des solutions

- `stagiaire` : shell bash, membre de `adm` (lecture des journaux), pas membre de `sudo`.
- Fichier `/etc/sudoers.d/decouverte`, validé par `visudo -cf` avant installation, contenant uniquement les commandes exactes nécessaires aux niveaux (section 7.3), en `NOPASSWD`.
- `decouverte-admin promouvoir` ajoute `stagiaire` au groupe `sudo` pour la deuxième partie de la journée. `retrograder` fait l'inverse.
- Les codes sont générés à l'installation et ne figurent jamais dans le dépôt. Format : trois mots français simples séparés par des tirets, en minuscules, sans accent ni chiffre (exemple : `manchot-noyau-racine`), tirés d'une liste du dépôt. Seule exception : la réponse du niveau 4 est un nombre.
- Rien de ce que `stagiaire` peut lire ne doit contenir une solution en dehors de l'endroit prévu par chaque niveau : pas de clone lisible, pas de journal lisible, pas de fichier temporaire, pas de cache Ansible, pas d'historique shell. Les codes des niveaux 5 à 8 ne sont accessibles que par la commande que le niveau enseigne.
- Les programmes exécutés en root à partir d'une saisie du stagiaire valident strictement leurs arguments.

## 7. Contenu de la journée

### 7.1 Accueil

- À l'ouverture d'un terminal par `stagiaire` : bannière courte avec le prénom, puis cinq lignes au plus : touche Tab, flèche haut, Ctrl+C, commandes `aide`, `gameshell` et `mission`.
- `aide` affiche le mémo (section 7.6). `~/LISEZ-MOI.txt` reprend l'essentiel.
- Tous les textes destinés au stagiaire : français simple, tutoiement, phrases courtes, chaque terme technique expliqué en une ligne à sa première apparition.
- Clavier AZERTY : éviter dans les énoncés et dans les codes les caractères qui demandent AltGr tant qu'ils ne sont pas enseignés. Quand un tel caractère devient nécessaire (le tube `|` par exemple), l'énoncé rappelle la combinaison de touches.

### 7.2 GameShell (matinée)

- GameShell (https://github.com/phyver/GameShell, GPLv3) est le parcours du matin. Embarquer dans `third_party/gameshell/` une copie de `gameshell.sh` à une version figée et testée, avec le fichier de licence, l'attribution aux auteurs et le lien vers le dépôt d'origine. Ne pas modifier le fichier.
- Dépendances : reprendre la liste du README amont au moment de figer la version (à ce jour : `gettext man-db procps psmisc nano tree ncal x11-apps wget`).
- La commande `gameshell` lance le jeu en français dans `~/gameshell/`. S'il existe une sauvegarde, elle la reprend. Le mécanisme de sauvegarde (`gameshell-save.sh`) et l'option de langue sont à vérifier dans la documentation amont et à tester, pas à supposer.
- Test : démarrage en français, affichage de la première mission, validation d'au moins une mission, sortie, reprise de la sauvegarde.

### 7.3 CTF maison (après-midi, en autonomie)

Fil rouge : l'ancien administrateur a caché 8 codes dans la machine. Chaque code validé rapproche le stagiaire du grade d'administrateur.

Mécanique :

- `mission` affiche la mission en cours. `indice` affiche l'indice suivant de la mission en cours (trois indices progressifs, le troisième donne la commande exacte). `valider <code>` vérifie le code du niveau en cours, félicite et affiche la mission suivante. `progression` affiche une barre d'avancement.
- `valider` ignore la casse et les espaces autour, et répond clairement dans les cas d'erreur courants (code vide, code d'un niveau déjà validé, mauvais code).
- Vérification par empreinte salée : les codes en clair restent dans `/var/lib/decouverte/secrets`.
- Niveau 0 : tutoriel de la mécanique, avec un code d'entraînement donné dans l'énoncé.
- Une notion par niveau. Énoncé de 6 lignes au plus. La nouvelle commande est présentée en une ligne.
- Après le niveau 8 : un « diplôme » en ASCII et la consigne d'appeler son tuteur, qui lancera `decouverte-admin promouvoir`.

| N° | Nom | Notion | Commande clé | Emplacement du code |
|---|---|---|---|---|
| 1 | Cachette | Fichiers cachés | `ls -a`, `cat` | Fichier caché parmi des leurres dans `~/missions/01-cachette/` |
| 2 | Labyrinthe | Arborescence, recherche | `cd`, `find -name` | Un fichier unique dans une arborescence d'environ 200 dossiers sous `~/missions/02-labyrinthe/` |
| 3 | Journal | Chercher dans un fichier | `grep` | Une seule ligne marquée `ALERTE` dans un faux journal web d'au moins 5 000 lignes, `/var/log/decouverte/serveur.log` |
| 4 | Comptage | Tube et comptage | `grep`, `wc -l` reliés par un tube | La réponse est le nombre de lignes contenant `ERREUR` dans le même journal (nombre tiré au hasard à l'installation) |
| 5 | Coffre | Droits et sudo | `ls -l`, `sudo cat` | `/srv/coffre/code-secret.txt`, root, 0600, lisible via une règle sudoers exacte |
| 6 | Balise | Services | `systemctl status`, `sudo systemctl start` | Le service `balise`, arrêté par défaut, publie le code dans `/run/balise/code.txt` tant qu'il tourne |
| 7 | Espion | Processus | `ps aux` filtré par `grep` | Le code est dans la ligne de commande d'un processus lancé au démarrage, et nulle part ailleurs de lisible (ni unité systemd, ni script) |
| 8 | Vitrine | Web en local | `curl http://localhost:8080` | Page servie par un petit service HTTP local, fichiers source illisibles pour `stagiaire` |

Chaque commande donnée dans un indice doit fonctionner telle quelle sur la cible : le solveur de test exécute exactement ces commandes.

### 7.4 Deuxième partie, guidée : « ton premier serveur web »

Après promotion par l'encadrant.

- nginx est installé par le provisioning mais arrêté et désactivé. L'activité : le démarrer, l'activer, ouvrir `http://localhost` dans le navigateur de la VM, modifier sa page, regarder ses requêtes arriver dans le journal d'accès.
- Racine web `/srv/site`, appartenant à `stagiaire`, avec un lien `~/site`. Page de départ simple, en français, personnalisée avec le prénom.
- `tail -f /var/log/nginx/access.log` doit fonctionner pour `stagiaire`.
- Fiche pas à pas pour le stagiaire dans `~/site/LISEZ-MOI.txt`.

### 7.5 Incidents simulés (lancés par l'encadrant)

`sudo decouverte-admin incident <n>` casse quelque chose sur le site web et dépose un faux ticket client dans `~/tickets/`. `sudo decouverte-admin reparer` remet tout en état nominal, quel que soit l'état de départ.

| N° | Panne | Symptôme | Diagnostic attendu |
|---|---|---|---|
| 1 | nginx arrêté | Le site ne répond plus | `systemctl status nginx`, `sudo systemctl start nginx` |
| 2 | Droits cassés sur la page | Erreur 403 | `ls -l`, `chmod` |
| 3 | Disque plein (optionnel) | Impossible d'enregistrer la page | `df -h`, `du`, `rm` |

L'incident 3 ne doit jamais remplir le système de fichiers racine : volume dédié de petite taille, créé et détruit par les commandes d'incident. À ne livrer que s'il est fiable et réversible.

### 7.6 Mémo et gadgets

- `docs/memo-commandes.md` et une version HTML imprimable sur une page A4. Contenu : se déplacer, lire et manipuler des fichiers, chercher, obtenir de l'aide, raccourcis du terminal (Tab, flèches, Ctrl+C, Ctrl+L, copier-coller), touches utiles en AZERTY (`|`, `~`, `/`, `\`, `-`, `_`, `>`, `*`, `$`), commandes du CTF. Le même contenu est installé dans `~/memo-commandes.txt` et affiché par `aide`.
- Gadgets installés s'ils existent dans les dépôts de la cible (paquets optionnels) : `cowsay`, `sl`, `cmatrix`, `figlet`, `lolcat`, `fortune-mod`, `htop`, `tree`, `curl`. `aide` en donne la liste avec un exemple.

### 7.7 Confort de la session

- Désactiver pour la journée les mises à jour automatiques et leurs notifications, y compris la proposition de montée de version de la distribution.
- Optionnel, si c'est simple et fiable sur le bureau retenu : pas d'assistant de première connexion, pas de verrouillage d'écran ni de mise en veille pendant la session de `stagiaire`.

## 8. Documentation à livrer

- `README.md` : objet du dépôt, prérequis de la VM, procédure du jour J en quelques lignes, durées mesurées, ISO de référence.
- `docs/jour-J.md` : liste du matériel à emporter (ISO de l'OS, ISO du bundle, installeur de l'hyperviseur, mémo imprimé), procédure pas à pas avec les choix exacts à faire dans l'installeur de l'OS, contrôle visuel de 2 minutes avant de laisser la main, déroulé conseillé de la journée, solutions de tous les niveaux.
- `docs/depannage.md` : pannes probables le jour J et correction en une commande (verrou dpkg, proxy, DNS, horloge, miroir apt injoignable, clavier en QWERTY, CD du bundle non monté, session graphique lente).
- `docs/image-disque.md` (plan B) : exporter la VM de test validée en image disque importable ailleurs (`qemu-img convert` vers VMDK, VDI, VHDX), points d'attention (même mode de démarrage BIOS ou UEFI, type de contrôleur disque, carte réseau). Section à marquer « non testée automatiquement, à valider par Mathieu sur son propre PC ».
- `docs/journal.md` : décisions prises, écarts par rapport à ce document et leur raison.
- `docs/rapport-tests.md` : date, ISO (nom, SHA256), commit, durées, résultat de chaque test avec la sortie réelle.

## 9. Tests et critères d'acceptation

### 9.1 Boucle de test (depuis la VM de dev)

`tests/run-all.sh` enchaîne sans intervention : remise de la cible au snapshot propre, attente du SSH, bootstrap lancé comme le jour J, puis les tests ci-dessous. La cible de test diffère du jour J sur deux points seulement, à documenter : serveur SSH installé et sudo sans mot de passe pour le compte admin.

| Test | Contenu |
|---|---|
| T1 | Bootstrap en ligne sur cible propre : code de retour 0, bilan vert, durée mesurée |
| T2 | Second bootstrap : aucun changement, codes et progression conservés |
| T3 | `tests/solve.sh` : en tant que `stagiaire`, pour chaque niveau, exécute la commande de l'indice 3, extrait le code, le valide. Progression finale 8 sur 8 |
| T4 | Étanchéité : en tant que `stagiaire`, recherche de chaque code en clair dans tout ce qui lui est lisible. Seuls répondent les emplacements prévus par les niveaux (fichiers des niveaux 1 à 3, ligne de commande du processus du niveau 7) |
| T5 | Reboot de la cible, `decouverte-admin reset`, puis T3 de nouveau |
| T6 | GameShell : test décrit en section 7.2 |
| T7 | Deuxième partie : promotion, nginx, page servie, journal d'accès lisible, chaque incident (déclenchement, symptôme constaté, correction documentée appliquée en tant que `stagiaire`, retour à la normale), `reparer` |
| T8 | Hors ligne : cible propre sans accès Internet, bootstrap depuis l'ISO du bundle, puis T2 à T5 |
| T9 | Contrôles préalables : mauvais OS simulé, ni réseau ni bundle, disque insuffisant simulé, verrou dpkg tenu pendant le lancement |
| T10 | Qualité : `bash -n` et `shellcheck` sur tous les scripts, `ansible-playbook --syntax-check`, `ansible-lint` s'il est disponible |
| T11 | Proxy (optionnel) : Internet direct bloqué, accès par un proxy HTTP monté dans le lab |

Pour T8 et T11, simuler l'absence d'Internet sans couper le SSH du lab (par exemple une règle de pare-feu qui ne laisse passer que la VM de dev).

### 9.2 `decouverte-admin verifier`

Vérifie sur la machine elle-même, sans rien révéler ni modifier : comptes et groupes, règles sudoers, présence et état des services, processus du niveau 7, réponse HTTP du niveau 8, présence des fichiers de chaque niveau, cohérence des empreintes, commandes installées, paquets requis, droits des répertoires sensibles. Sortie : une ligne OK ou KO par contrôle, code de retour non nul s'il y a au moins un KO.

### 9.3 Définition de « terminé »

- Trois cycles complets consécutifs verts en ligne (T1 à T7, T9, T10) depuis le snapshot propre, sans intervention manuelle.
- Un cycle hors ligne vert (T8).
- Une dernière épreuve après publication : la commande exacte du jour J, depuis l'URL publique, sur cible propre.
- `docs/rapport-tests.md` à jour, avec la liste de ce qui reste à valider à la main par Mathieu : lisibilité des énoncés pour un élève de 3e, import de l'image disque, impression du mémo.

## 10. Priorités

- P0 : bootstrap en ligne, comptes et droits, GameShell, CTF complet, mémo, `verifier`, tests T1 à T6, T9, T10, `README.md`, `docs/jour-J.md`, `docs/depannage.md`.
- P1 : mode hors ligne et T8, deuxième partie (site web, incidents 1 et 2) et T7, `docs/image-disque.md`.
- P2 : incident 3, proxy testé (T11), confort de session.

Ne pas entamer une priorité tant que la précédente n'est pas verte.

## 11. Hors périmètre

- Création de la VM et installation de l'OS : manuelles, décrites dans `docs/jour-J.md`.
- Additions invité, dossiers partagés, réglages propres à un hyperviseur.
- Tout contenu au-delà du niveau débutant.
