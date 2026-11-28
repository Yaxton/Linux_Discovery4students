Ce que la boucle de test ne peut pas vérifier, et qui reste à valider par l'encadrant :

- **Lisibilité pour un élève de 3e** : les énoncés et les indices (`ctf/niveaux/*/mission.txt` et `indices.txt`), le message d'accueil, le fichier LISEZ-MOI, le mémo. Ils ont été relus par des relecteurs automatiques, pas par un élève.
- **Impression du mémo** : `docs/memo-commandes.html` doit tenir sur une page A4. Le lab n'a pas d'imprimante.
- **L'hyperviseur du jour J** : les tests tournent sur Proxmox. VirtualBox, VMware et Hyper-V ne sont pas essayés, en particulier l'« installation sans surveillance » que VirtualBox propose et qu'il faut refuser.
- **L'ISO sur le poste du jour J** : téléchargement et contrôle de l'empreinte SHA256.
- **Un vrai clavier AZERTY dans la VM** : les touches du mémo sont lues dans la définition de la disposition, et le tube a été tapé à l'écran par le moniteur de la VM, pas sur un clavier physique.
- **Proxy** : la section 3 de `docs/depannage.md` n'est pas essayée, le lab n'a pas de proxy (test T11, lot P2).
- **Import de l'image disque** (lot P1).
