Ce que la boucle de test ne peut pas vérifier, et qui reste à valider par l'encadrant :

- **Lisibilité pour un élève de 3e** : les énoncés et les indices (`ctf/niveaux/*/mission.txt` et `indices.txt`), le message d'accueil, le fichier LISEZ-MOI, le mémo. Ils ont été relus par des relecteurs automatiques, pas par un élève.
- **Impression du mémo** : `docs/memo-commandes.html` doit tenir sur une page A4. Le lab n'a pas d'imprimante.
- **Répétition sous VirtualBox** : les tests tournent sur Proxmox. VirtualBox, VMware et Hyper-V ne sont pas essayés : tout ce que `docs/jour-J.md` dit de VirtualBox vient de son manuel et de son code. Dérouler `docs/jour-J.md` une fois sur un PC Windows avec VirtualBox 7, et noter :
  - la version de VirtualBox, le libellé et l'état de la case d'installation sans surveillance ;
  - le type proposé et les valeurs proposées (mémoire, processeurs, disque) ;
  - la taille de l'écran de la VM, le mode mise à l'échelle, les lignes « vmwgfx » au démarrage ;
  - les durées ;
  - le tube en AltGr + 6, la variante en deux commandes sans tube, Ctrl+Alt+T ;
  - le retrait de l'ISO au redémarrage ;
  - le partage de connexion du téléphone : le poste puis la VM ont Internet, et le volume consommé par le bootstrap (environ 75 Mo sur le lab) ;
  - l'heure de la VM après une pause, puis après un arrêt complet et un démarrage ;
  - le retour à l'instantané.

  Juste après le contrôle de la section 5, avant tout essai de la chasse ou du serveur web, exporter la VM en `.ova` : c'est le plan B (`docs/jour-J.md`, section 9), lui-même non essayé. Un stagiaire promu, un serveur web démarré et les tickets d'un incident resteraient dans la VM exportée, et relancer le bootstrap ne les défait pas (pour les défaire à la main : `sudo decouverte-admin retrograder`, `sudo systemctl disable --now nginx`, `rm -r /home/stagiaire/tickets` dans la session du stagiaire, et `sudo decouverte-admin reset` pour la chasse). Le proxy n'est pas couvert par cette répétition.
- **Le poste du jour J** : VirtualBox déjà installé (et sa version) ou droits d'administrateur pour l'installer, processeur x64, virtualisation activée, et une VM qui démarre (`docs/jour-J.md`, section 1).
- **L'ISO sur le poste du jour J** : téléchargement et contrôle de l'empreinte SHA256.
- **Un vrai clavier AZERTY dans la VM** : les touches du mémo sont lues dans la définition de la disposition, et le tube a été tapé à l'écran par le moniteur de la VM, pas sur un clavier physique.
- **Le vrai proxy de l'entreprise**, seulement si le poste passe par le réseau de l'entreprise et non par le partage de connexion d'un téléphone : la section 3 de `docs/depannage.md` est essayée avec un proxy de lab (test T11 : proxy simple, proxy à mot de passe simple, refus et leurs lignes « Cause probable »), la sortie directe de la cible étant coupée. Ce proxy de lab annonce trois méthodes (Negotiate, NTLM, Basic) mais n'accepte que le mot de passe simple (Basic), et la cible le joint par une adresse, pas par un nom. Ne sont pas essayés :
  - un vrai proxy d'entreprise ;
  - l'authentification par la session Windows (NTLM, Kerberos) ;
  - l'installation du certificat d'un proxy qui déchiffre le HTTPS, et le moyen de faire entrer ce certificat dans la VM ;
  - la frappe au clavier des commandes du shell root, et l'historique de ce shell.
- **Les réponses à obtenir la veille**, dans ce même cas (`docs/depannage.md`, section 3, « Avant vendredi : les questions à poser ») : l'adresse et le port du proxy, en nom et en adresse IP ; s'il demande un identifiant, et de quel type ; s'il déchiffre le HTTPS ; si les quatre adresses de la liste s'ouvrent dans le navigateur du poste. Sans ces réponses, le chemin en ligne se découvre le matin même.
- **Le navigateur sous VirtualBox** : dans la session du stagiaire, l'entrée « Navigateur Web » du menu doit ouvrir une fenêtre, qui affiche sa page une fois le serveur web démarré. La boucle de test le joue sur un écran virtuel. Sur l'écran de la VM de test (Proxmox, installation minimale), cela a été déroulé une fois à la main : menu, ouverture du navigateur léger sur `http://localhost`, page affichée avec ses accents, touche F5. VirtualBox, sans accélération 3D, n'est pas essayé, et Firefox (installation complète) n'a été vu que sur l'écran virtuel. Si le navigateur ne s'affiche pas, la fiche se suit avec `curl`.
- **La deuxième partie avec un élève** : la fiche `less /srv/site/LISEZ-MOI.txt` et les deux tickets ont été relus par des relecteurs automatiques, pas par un élève, et la partie n'a pas été chronométrée. Le clic dans le menu, la frappe d'une adresse et la touche F5 du navigateur ne sont pas joués par la boucle de test : elle lance ce que lance l'entrée du menu. La barre d'adresse du navigateur léger déforme une adresse tapée vite : c'est pourquoi il s'ouvre de lui-même sur le site.
- **ISO hors ligne et image disque** (prévues par la spec) : non écrites. Le jour J passe par le partage de connexion d'un téléphone ; le secours sans réseau est la VM exportée de la répétition (`docs/jour-J.md`, section 9).
