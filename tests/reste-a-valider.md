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
  - les libellés du câble virtuel, pour le débrancher puis le rebrancher ;
  - l'heure de la VM après une pause, puis après un arrêt complet et un démarrage ;
  - le retour à l'instantané.

  À la fin, exporter la VM en `.ova` : c'est le plan B (`docs/jour-J.md`, section 9), lui-même non essayé. Le proxy n'est pas couvert par cette répétition.
- **Le poste du jour J** : VirtualBox déjà installé (et sa version) ou droits d'administrateur pour l'installer, processeur x64, virtualisation activée, et une VM qui démarre (`docs/jour-J.md`, section 1).
- **L'ISO sur le poste du jour J** : téléchargement et contrôle de l'empreinte SHA256.
- **Un vrai clavier AZERTY dans la VM** : les touches du mémo sont lues dans la définition de la disposition, et le tube a été tapé à l'écran par le moniteur de la VM, pas sur un clavier physique.
- **Le vrai proxy de l'entreprise** : la section 3 de `docs/depannage.md` est essayée avec un proxy de lab (test T11 : proxy simple, proxy à mot de passe simple, refus et leurs lignes « Cause probable »), la sortie directe de la cible étant coupée. Ce proxy de lab annonce trois méthodes (Negotiate, NTLM, Basic) mais n'accepte que le mot de passe simple (Basic), et la cible le joint par une adresse, pas par un nom. Ne sont pas essayés :
  - un vrai proxy d'entreprise ;
  - l'authentification par la session Windows (NTLM, Kerberos) ;
  - l'installation du certificat d'un proxy qui déchiffre le HTTPS, et le moyen de faire entrer ce certificat dans la VM ;
  - l'installeur du système sur un réseau à proxy (câble virtuel débranché) ;
  - la frappe au clavier des commandes du shell root, et l'historique de ce shell.
- **Les réponses à obtenir la veille** (`docs/jour-J.md`, section 1, « Le réseau du poste ») : l'adresse et le port du proxy, en nom et en adresse IP ; s'il demande un identifiant, et de quel type ; s'il déchiffre le HTTPS ; si les quatre adresses de la liste s'ouvrent dans le navigateur du poste. Sans ces réponses, le chemin en ligne se découvre le matin même.
- **ISO hors ligne et image disque** (lot P1) : pas encore écrites, donc rien à valider pour l'instant.
