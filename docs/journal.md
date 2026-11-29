# Journal du projet

Décisions prises, écarts par rapport à `SPEC.md` et leur raison. Les plus récentes en bas.

## 27 novembre 2026 : lab et plan

### Outils installés sur la machine de dev

shellcheck 0.11.0, ansible-core 2.20.1 (la même version que sur la cible), ansible-lint 26.1.1, xorriso 1.5.6.

### Cible de test

- VM jetable : 2 vCPU, 4 Go, 25 Go, une carte réseau, BIOS, affichage sans accélération.
- Installée automatiquement depuis l'ISO de référence (voir `iso-reference.env`), avec les choix du jour J : français, clavier français, « Xubuntu Minimal », sans réseau pendant l'installation. Durée de l'installation : 3 minutes.
- Snapshot `clean` pris VM éteinte, après le premier démarrage.
- Écarts avec une machine du jour J, tous voulus par la boucle de test :
  1. serveur SSH installé, avec la clé de la machine de dev (au passage `openssh-client` est monté d'une version) ;
  2. sudo sans mot de passe pour le compte admin ;
  3. index apt rafraîchis le jour de la création du snapshot (une installation fraîche porte les index du jour de fabrication de l'ISO).

### Écarts par rapport à la spécification (validés par Mathieu le 27 novembre)

| N° | Point de la spec | Décision | Raison |
|---|---|---|---|
| 1 | Section 2 : Ubuntu 24.04 (noble) | Xubuntu 26.04.1 LTS (resolute) | Mathieu a demandé la dernière version. Conséquence : les coreutils sont la réécriture en Rust (uutils) et `sudo` est sudo-rs ; GameShell et les règles sudoers sont à éprouver sur cette base. Repli prévu sur 24.04.5 en cas de blocage. |
| 2 | Section 3 : installation minimale ; section 7.4 : navigateur de la VM | Installation minimale gardée, navigateur `epiphany-browser` installé par apt en P1 | « Xubuntu Minimal » n'a aucun navigateur et Firefox est un snap, interdit par B8. |
| 3 | Section 7.1 : tout en français | Le bootstrap installe `language-pack-fr` | Une installation faite sans réseau n'a aucun paquet de langue : l'écran de connexion est en anglais. |
| 4 | Section 6 : étanchéité | Les codes ne passent jamais par les arguments d'une tâche Ansible ; `no_target_syslog` activé | `stagiaire` est dans `adm`, donc lit le journal système, où Ansible écrit les arguments de ses modules. |
| 5 | Section 7.3 : empreintes salées | Triche théorique acceptée | Les empreintes sont lisibles par `stagiaire` et la réponse du niveau 4 est un nombre : un élève qui sait écrire une boucle peut les forcer. Sans objet pour un élève de 3e. |
| 6 | B13 : dépôt servi depuis la machine de dev | Tunnel SSH inverse | La cible ne peut pas joindre la machine de dev. Elle voit le dépôt sur sa boucle locale (`git daemon` et un petit serveur HTTP côté dev). |
| 7 | Section 9.1 et `CLAUDE.md` : remise à zéro par l'API Proxmox | `tools/lab-reset.sh` en modes `ssh` (commande `qm` par SSH sur l'hyperviseur) et `manuel` | Pas de jeton d'API à créer. Le mode `api` n'est pas livré : il n'aurait pas pu être testé. `.env.lab` ne contient aucun secret. |
| 8 | Section 3 : commande en ligne tapée à la main | Chemin principal conseillé : l'ISO du bundle (commande courte). Commande en ligne en secours, épinglée sur une étiquette testée plutôt que sur `main` | La commande en ligne dépasse 90 caractères, sans copier-coller possible dans une VM sans additions invité. |
| 9 | T8 : hors ligne sans couper le SSH | Règle de pare-feu dans la cible, plus un essai carte réseau réellement débranchée côté hyperviseur | La règle seule ne prouve pas que rien ne dépend du lien réseau. |

### Autres décisions de conception

- **Mises à jour automatiques d'apt** : coupées de façon durable par le rôle `base` dès P0 (la spec place le « confort de session » en P2). Raison : B4, le verrou dpkg ne doit pas être repris pendant la journée. Les notifications et la proposition de montée de version restent en P2.
- **`curl`** : paquet requis et non optionnel, puisque le niveau 8 du CTF en dépend.
- **Vérification en dernière étape** (B10) : le nettoyage passe donc avant elle, et `verifier` contrôle aussi qu'aucun fichier temporaire d'Ansible ne reste.
- **Mot de passe de `stagiaire`** : posé par `chpasswd`, et reposé seulement si la valeur demandée change (une empreinte de la valeur est gardée chez root). Ainsi un second passage ne modifie rien.
- **Variables réservées aux tests** : `DECOUVERTE_TEST_OS_RELEASE` et `DECOUVERTE_TEST_ESPACE_LIBRE_MO` (simulation d'un mauvais OS et d'un disque plein, lues seulement par les contrôles préalables), `DECOUVERTE_ANSIBLE_VARS` (variables Ansible en plus).
- **Le journal du bootstrap** est créé dès le début, avant les contrôles préalables : c'est la seule écriture faite quand un contrôle préalable refuse la machine.

## 28 novembre 2026 : incident sur la machine de dev

- **Symptôme** : le contrôle de qualité (T10) saturait la mémoire de la machine de dev.
- **Cause** : `ansible.cfg` contenait `inventory = localhost,`. Dans un fichier de configuration, cette valeur est une liste de chemins relatifs au fichier : Ansible la résolvait en deux chemins, dont le dépôt lui-même. Il lisait alors tout le dépôt comme un inventaire et exécutait chaque fichier exécutable (greffon d'inventaire `script`), dont `tests/run-all.sh`, qui relançait Ansible. La récursion n'avait pas de fin.
- **Portée** : aucune exécution sur la cible, le cycle n'a jamais dépassé T10. Sur la cible, le même défaut aurait fait exécuter par root, à chaque bootstrap, les scripts du dépôt avec l'argument `--list`.
- **Correctif** : plus de ligne `inventory` dans `ansible.cfg`, l'inventaire est passé par `-i localhost,` (bootstrap et tests).
- **Garde-fous ajoutés** : `tests/run-all.sh` refuse tout argument inconnu, refuse de se relancer lui-même et ne tourne qu'en un exemplaire ; chaque outil de T10 a un délai maximal ; T10 contrôle que `ansible.cfg` ne fixe aucun inventaire avant de lancer Ansible.

## 28 novembre 2026 : lots 1 à 5 de P0

### GameShell (lot 2)

- **Version** : v0.6.0, la dernière version étiquetée (18 novembre 2024), plutôt que l'archive « latest » qui change sans prévenir. Fichier copié tel quel dans `third_party/gameshell/`, empreinte contrôlée par `decouverte-admin verifier`.
- **Langue** : l'option `-L fr` n'est pas utilisable. L'archive lance toujours son script interne avec l'option de reprise, et celui-ci répond alors à `-L` par un avertissement et une attente de la touche Entrée. La commande `gameshell` règle donc la langue par l'environnement (`LANGUAGE=fr`), ce que GameShell prévoit.
- **Sauvegarde** : à la sortie (`gsh exit`, fermeture de la fenêtre) et après chaque mission validée, GameShell écrit `gameshell-save.sh` à côté de l'archive. Relancer l'archive d'origine quand une sauvegarde existe pose une question en anglais : la commande `gameshell` lance donc directement la sauvegarde. Après une coupure brutale, GameShell laisse son dossier de travail et en créerait un de plus à chaque lancement : la commande retire ce reste s'il n'appartient à aucun jeu en cours.
- **Écart avec la section 7.2 (liste des dépendances du README amont)** : `gcc` et `libc6-dev` sont installés en plus. Sans compilateur C, les missions sur les processus (29 à 31) utilisent un script de secours qui ne fonctionne pas sur la cible : la suite de vérification amont s'arrête à la mission 30 (« Vous n'avez pas testé le signal TERM »). Avec `gcc`, les 44 missions passent. Coût : 19 paquets, 48 Mo.
- **Test étendu** : en plus du test demandé (français, mission 1, sortie, reprise), le cycle rejoue sur la cible la vérification du projet amont, qui résout chaque mission avec sa solution automatique. Elle a besoin des sources de GameShell (la solution automatique n'est pas dans l'archive publiée) et d'un affichage virtuel pour la mission qui ouvre une fenêtre : le test les récupère et installe `xvfb` sur la cible, juste avant une remise à zéro.
- **Affichage page par page** : un énoncé plus long que la fenêtre s'arrête en bas d'écran (« Appuyer sur la barre d'espace pour continuer, 'q' pour quitter »). Dans la fenêtre par défaut du terminal (24 lignes), c'est le cas de presque tous les énoncés. À dire au stagiaire en début de matinée.

### Chasse aux codes (lots 3 et 4)

- **Un niveau est un dossier** `ctf/niveaux/NN-nom/` : `niveau.conf` (nom), `mission.txt`, `indices.txt` (trois indices séparés par `---`), `secret.conf` (type de réponse, emplacements où le code a le droit d'apparaître), `installer.sh`, `verifier.sh`, et au besoin `sudoers`. Le moteur (`decouverte-ctf`, réservé à root) ne connaît aucun niveau en particulier.
- **Les codes ne passent jamais par un argument de commande** : ils sont tirés et posés par le moteur, transmis aux scripts de niveau par l'environnement, et les services (balise, espion) les lisent chez root au démarrage. Ni Ansible, ni une unité systemd, ni un script ne les contient.
- **Étape du solveur** : ce sont les commandes de l'indice 3 elles-mêmes (les lignes en retrait de quatre espaces). `tests/solve.sh` les extrait du fichier d'indices installé sur la cible et les exécute telles quelles : un indice et le solveur ne peuvent pas diverger.
- **Chemins relatifs au dossier personnel** dans les énoncés (`cd`, puis `missions/01-cachette`), pour ne pas demander le tilde, qui se tape avec AltGr. Le tube est introduit à la mission 4 avec sa combinaison de touches.
- **Mission 2** : l'indice 3 donne `cat $(find missions/02-labyrinthe -name tresor.txt)`. L'emplacement du fichier est tiré au hasard, une commande exacte ne peut donc pas contenir son chemin.
- **Missions 3 et 4** : un seul journal, posé par le niveau 3, qui dépend du code du niveau 4 (le nombre de lignes `ERREUR`).
- **Mission 6** : le code est écrit par `ExecStartPre`, pour qu'il soit lisible dès que `systemctl start` rend la main.
- **Mission 7** : le lanceur, réservé à root, lit le code puis abandonne ses droits (`setpriv`) au profit d'un compte `espion` ; le code n'existe que dans la ligne de commande du processus.
- **`valider`** : accepte des espaces à la place des tirets, marque une pause d'une seconde après un mauvais code.
- **Remise en place** : `decouverte-ctf installer` (appelé par chaque bootstrap) repose un niveau dont le contrôle échoue, sans changer les codes. `decouverte-admin reset` tire de nouveaux codes et efface la progression.
- **sudo-rs** : une règle `NOPASSWD` sur `/usr/bin/cat` avec son argument exact fonctionne, bien que `cat` soit un lien vers la réécriture en Rust. Un refus s'affiche en anglais (« I'm sorry stagiaire. I'm afraid I can't do that »).

### Mémo, accueil, gadgets (lot 5)

- **Source unique du mémo** : `roles/memo/memo.source`. `tools/build-memo.py` en tire le texte installé chez le stagiaire, le Markdown et la page HTML imprimable. Le contrôle de qualité refuse un fichier généré qui ne correspond plus à la source.
- **Touches AZERTY du mémo** : relevées dans la définition de la disposition `fr` de la cible, pas de mémoire.
- **Rôle `gadgets`** : il porte les paquets optionnels (la spec les rangeait avec le mémo). `manpages-fr` s'y ajoute, pour que `man` réponde en français.

### Banc de test

- **Session du stagiaire** : les tests prennent son identité par `su -`, qui donne le même environnement qu'une vraie ouverture de session. `sudo -i` retire `/usr/games` du `PATH` et cachait donc quatre gadgets.
- **Faux pas corrigés en route** : le solveur exportait `COLUMNS=80`, ce qui faisait couper la sortie de `ps` même derrière un tube, alors qu'un vrai terminal n'exporte pas cette variable (un test rejoue désormais la mission 7 dans un vrai pseudo-terminal de 80 colonnes) ; les scripts déposés dans `/tmp` disparaissent au redémarrage ; `fileglob` d'Ansible n'accepte pas de joker dans un nom de dossier, d'où un fichier sudoers vide au premier essai (détecté par `verifier`).

### Première relecture par des agents indépendants (lot 1)

Quatre relecteurs (bootstrap, Ansible, banc de test, conformité à la spec), puis un vérificateur par angle chargé de réfuter chaque constat : 25 constats confirmés, 3 rejetés. Tous les constats confirmés sont corrigés.

- **Prénom composé refusé par Ansible (bloquant)** : le contrôle du prénom côté Ansible refusait l'espace, le tiret et l'apostrophe que `bootstrap.sh` accepte. « Jean-Pierre » aurait fait échouer l'étape 6 le jour J. Corrigé, et le cycle passe désormais un bootstrap avec le prénom « Zoé-Lou d'Arc ». Le message d'accueil ne contient plus le prénom dans son code : il le lit dans les paramètres de la journée.
- **Verdict de la vérification** : un arrêt anormal de `decouverte-admin verifier` sans ligne `KO` aurait donné un bilan vert. Tout code de retour non nul, ou l'absence de la ligne finale, compte maintenant comme un KO.
- **Téléchargement tronqué (B2)** : la dernière ligne du bootstrap est un groupe entre accolades. Une coupure juste après le mot `principal` lançait le script sans ses options. Le test coupe maintenant à six endroits, dont cinq dans la dernière ligne.
- **Mot de passe** : refusé s'il contient `{{`, `{%` ou `{#`, qu'Ansible lirait comme des instructions de gabarit. Il est reposé aussi quand le compte n'a plus de mot de passe utilisable.
- **Proxy** : `--proxy` exclut désormais la machine elle-même (`no_proxy`). `sudo` ne transmettant pas `http_proxy`, la documentation dit de toujours passer par `--proxy`.
- **Divers** : message d'échec qui nomme la vraie commande, liste des paquets optionnels absents triée (second passage stable), dernier essai d'`apt-get update` sans attente inutile.
- **Banc de test** : nom de test inconnu refusé, test demandé sans résultat compté comme KO, preuve que les serveurs locaux servent bien l'arbre figé, commit installé comparé au commit servi, rapport débarrassé du nom de la cible et de toutes les adresses privées.

## 28 novembre 2026 : installation à la main, dépannage, seconde relecture

### Installation à la main et seconde base de test

- **Installeur graphique déroulé écran par écran** sur la cible, avec du réseau, comme le jour J. Les écrans sont décrits dans `docs/jour-J.md`. Trois pièges relevés : l'installeur ne se lance pas tout seul (double clic sur l'icône du bureau), il propose de se mettre à jour (« Ignorer »), et **« Xubuntu Desktop » est coché par défaut** à la place de « Xubuntu Minimal ».
- **Avec du réseau, l'installeur applique les mises à jour** (256 paquets ce jour-là) et installe les paquets de langue : la machine obtenue n'est pas celle de l'installation sans réseau (autre noyau, autre variante de clavier `latin9`, autre nom de machine).
- **Seconde base de test** : cette installation à la main est gardée dans un second snapshot. `tools/lab-reset.sh` lit un autre fichier de paramètres par la variable `LAB_ENV`. Le cycle complet passe sur les deux bases ; le rapport de la seconde est `docs/rapport-tests-installation-en-ligne.md`.
- **Vrai terminal graphique** : session du stagiaire ouverte à l'écran, terminal ouvert par Ctrl+Alt+T, bannière au prénom, `mission`, puis `ps aux | grep espion` tapé avec le tube en AltGr + 6. Dans la fenêtre de 80 colonnes, la ligne de l'espion passe à la ligne et le code est lisible en entier.

### Dépannage : deux corrections annoncées ne marchaient pas

Chaque correction de `docs/depannage.md` a été essayée sur la cible, panne provoquée exprès. Deux étaient fausses, dans le document comme dans les messages du bootstrap.

- **Clavier** : `localectl set-x11-keymap fr` écrit dans `/etc/vconsole.conf`, alors que l'écran tient sa disposition de `/etc/default/keyboard`, par udev. Essai : après cette commande, l'écran reste en QWERTY. La correction est maintenant `sudo decouverte-admin clavier` (commande ajoutée, absente de la spec) : elle corrige le fichier et relance udev, l'effet est immédiat même dans une session ouverte. Tant que le clavier est faux, `setxkbmap fr` dépanne la session du tuteur.
- **Horloge** : `timedatectl set-ntp true` ne fait rien quand le service de temps (chrony) tourne déjà, et celui-ci ne rattrape pas un grand écart en cours de route. Essai : horloge reculée de six mois, toujours fausse 40 secondes après. La correction est `sudo systemctl restart chrony` (à l'heure en moins de 15 secondes).
- **Tests ajoutés** : T9 recule l'horloge de six mois, vérifie le refus, applique la correction annoncée, puis relance le bootstrap ; TA passe le clavier en `us`, vérifie l'avertissement, applique la correction annoncée et contrôle la disposition de l'écran de connexion.
- **Avertissements rappelés dans le bilan** : un avertissement des contrôles préalables (clavier, mémoire) défilait hors de l'écran. Il est répété juste avant la ligne `BILAN`, avec sa correction.
- **Proxy** : la correction de la section 3 n'a pas pu être essayée, le lab n'a pas de proxy. Elle le sera avec T11 (lot P2).

### Seconde relecture par des agents indépendants (chasse aux codes)

Cinq relecteurs (étanchéité, moteur, niveaux, lisibilité pour un élève de 3e, tests), puis un vérificateur par angle chargé de réfuter chaque constat : 37 constats, 32 confirmés, 5 rejetés. Tous les constats confirmés sont corrigés.

- **Liens posés par le stagiaire (le plus grave)** : root écrivait, changeait des droits et lisait dans deux endroits qui appartiennent au stagiaire, son dossier `missions` et le dossier de sa progression. En y posant un lien vers un fichier de root, le stagiaire pouvait s'en faire donner la propriété à la relance suivante du bootstrap (jusqu'à `/etc/shadow`), ou faire afficher les codes par `decouverte-admin etat`. Désormais tout ce qui touche à ces deux endroits est fait sous l'identité du stagiaire, et seuls des fichiers ordinaires sont lus. T5 pose trois liens piégés et vérifie que rien de ce qui est à root ne change.
- **Codes visibles un instant** : un code neuf passait par la ligne de commande d'`awk`, et le code des niveaux 5 et 8 par l'environnement d'un `cat` lancé au nom du stagiaire. Corrigé. Reste accepté : les installeurs des niveaux 1 et 2, lancés au nom du stagiaire, portent dans leur environnement le code qu'ils écrivent dans ses propres fichiers.
- **`valider` et les accents** : en français, `a-z` d'une expression régulière contient les lettres accentuées. Un nombre tapé sans Maj (« éèé » pour 272) donnait « Ce n'est pas le bon code » au lieu du message sur les caractères. Corrigé et testé.
- **Énoncés coupés par le bord de la fenêtre** : 31 lignes d'énoncé ou d'indice dépassaient 80 colonnes ; deux coupaient en deux une commande ou un chemin à recopier, et le code de la mission 2 s'affichait toujours sur deux lignes. Tous les textes tiennent maintenant en 79 colonnes, et T10 le contrôle.
- **Énoncés précisés** : la mission 2 fait d'abord revenir chez soi (la mission 1 laisse l'élève dans un sous-dossier), la mission 4 redonne le chemin du journal, la mission 5 dit que `sudo` n'accepte que le chemin écrit en entier. Les phrases affichées par les missions ont retrouvé leurs accents.
- **Chasse lancée depuis GameShell** : dans le terminal du jeu, le dossier personnel, `sudo` et `ps` sont modifiés, et cinq missions échouaient sans explication. `mission`, `indice` et `valider` demandent maintenant de quitter le jeu (`gsh exit`). Testé dans le jeu.
- **Proxy déjà présent dans l'environnement** : les adresses de la machine elle-même n'y passent plus, avec ou sans l'option `--proxy`.
- **Divers** : la touche Tab est située (« à gauche du A »), les tournures accordées au masculin sont devenues neutres, « mission 0 » ne s'affiche plus pendant l'entraînement, `decouverte-admin verifier` signale un moteur qui ne liste plus ses niveaux.
- **Tests renforcés** : le contrôle du mot « aide » dans l'accueil ne pouvait pas échouer ; un bon code tapé avec des espaces n'était jamais essayé ; l'étanchéité ne fouillait pas `/dev/shm`.
- **Constats rejetés** : indices 2 et 3 de la mission 7 trop proches (l'élève ne bute pas) ; mots en majuscules à expliquer (GameShell l'a fait le matin, la phrase est tout de même dans la mission 2) ; définir « serveur » à la mission 3 (une notion de plus) ; expliquer `.` et `..` à la mission 1 ; retirer des noms d'animaux de la liste de mots (affaire de goût). Par prudence, le seul mot « singe » a été retiré de la liste.

### Troisième base de test : l'installation complète

« Xubuntu Desktop » est le choix coché par défaut dans l'installeur : c'est l'erreur la plus probable le jour J. Une troisième base a donc été installée avec ce choix (même recette automatique que la première, sans réseau) : 1819 paquets au lieu de 1250, Firefox, Thunderbird et LibreOffice, 11 Go occupés. Le cycle complet y passe sans rien changer au dépôt. La consigne reste « Xubuntu Minimal » (plus rapide, plus léger), mais se tromper n'oblige pas à réinstaller.

Les trois bases : installation automatique minimale sans réseau (`docs/rapport-tests.md`), installation minimale à la main avec réseau (`docs/rapport-tests-installation-en-ligne.md`), installation automatique complète sans réseau (`docs/rapport-tests-installation-complete.md`). `tests/run-all.sh --publier` écrit le rapport de la base choisie par `LAB_ENV`.

### Troisième relecture par des agents indépendants (le commit des corrections)

Trois relecteurs (code lancé en root, documents du jour J, nouveaux tests), puis un vérificateur par angle : 21 constats, 20 confirmés, 1 rejeté. Tous les constats confirmés sont corrigés.

- **Le rôle `memo` écrivait encore chez le stagiaire** : mémo, LISEZ-MOI et `.bashrc` étaient posés par root dans son dossier personnel, en suivant ses liens. Un lien `.bashrc` vers le fichier des règles sudo le faisait compléter par le bloc d'accueil, et un simple `rm .bashrc` faisait échouer tous les bootstraps suivants. Désormais le mémo et le LISEZ-MOI sont copiés sous l'identité du stagiaire, et l'accueil est appelé depuis `/etc/bash.bashrc`, qui est à root, pour le seul compte du stagiaire. Le bootstrap ne touche plus à son `.bashrc`.
- **Droits retirés par le stagiaire** : `chmod 000 missions` (la commande `chmod` est enseignée par GameShell) faisait échouer `decouverte-admin reset` puis tous les bootstraps. Les installeurs des niveaux 1 et 2 et la remise à zéro de la progression se rendent maintenant les droits avant d'effacer (le stagiaire est propriétaire, il le peut toujours), et les contrôles de ces deux niveaux vérifient que le stagiaire lui-même peut lire son fichier.
- **Lectures bornées** : `decouverte-admin etat` ne lit plus que la fin des fichiers de progression et ne reste plus bloqué sur un tube nommé ; `indice` et `valider` refusent d'être lancés par un autre compte que celui du stagiaire, root compris (`sudo indice` aurait écrit à travers un lien).
- **T5 éprouve tout cela** : liens vers des fichiers de root à six endroits du domaine du stagiaire, puis un bootstrap complet ; ensuite droits retirés, dossier à la place du journal, tube à la place du niveau, puis `reset`. L'état de root est comparé avant et après par empreinte du contenu, pas seulement par les droits.
- **Mot de passe et clavier** (dépannage, section 6) : un mot de passe choisi avec un clavier en QWERTY ne se tape plus avec les mêmes touches une fois le clavier corrigé. La section fait donc choisir de nouveau le mot de passe, entre deux commandes `sudo`. Les deux gestes ont été essayés sur la cible avec un compte jetable.
- **Contrôle visuel du tuteur** : « Appuie trois fois sur Entrée » était faux dans une fenêtre ordinaire, où GameShell s'arrête page par page (le test jouait dans une fenêtre de 200 lignes). Et quitter le jeu enregistre une partie, même sans avoir joué : le stagiaire n'aurait plus vu la page de bienvenue. Le tuteur essaie donc le jeu sous son propre compte, avec la vraie suite de touches, que T6 rejoue dans une fenêtre de 24 lignes.
- **Documents** : où taper les commandes de l'encadrant pendant que la session du stagiaire est ouverte (`su - TON_COMPTE`, essayé), le dépannage à emporter lui aussi, les lignes `KO` du bilan qui n'ont pas de ligne `->`, la solution de la mission 2, la durée totale.
- **Banc de test** : une correction annoncée qui échoue donne un KO au lieu d'arrêter le cycle ; un rapport publié par base de test.
- **Constat rejeté** : une attente de 20 à 40 minutes derrière le verrou dpkg (l'arrêt des services de mise à jour rend la main aussitôt, vérifié sur les unités de cette version).

### Quatrième relecture (les corrections de la troisième)

Mêmes trois angles : 15 constats, 14 confirmés, 1 rejeté, presque tous mineurs. Tous les constats confirmés sont corrigés.

- **Clavier et mot de passe, suite** : le bootstrap et `decouverte-admin clavier` renvoyaient à la commande seule, sans parler du mot de passe. Un tuteur qui tapait la commande sans lire le dépannage se retrouvait avec un mot de passe qui ne se tape plus. La commande fait maintenant choisir de nouveau le mot de passe, sur place, dès qu'elle change la disposition. Le dépannage conseille pour l'intervalle un mot de passe provisoire qui se tape de la même façon avec les deux claviers (ni a, q, z, w, m, ni chiffre) : il reste bon sur l'écran de connexion même après un redémarrage. TA joue la commande dans un vrai terminal, saisie du mot de passe comprise.
- **Dossier de mission rendu illisible** (`chmod -r`) : les contrôles des niveaux 1 et 2 font maintenant, sous l'identité du stagiaire, ce que la mission lui demande (lister le dossier, trouver le fichier avec `find`). T5 l'ajoute aux missions abîmées.
- **`su` dans GameShell** : dans le terminal du jeu, `su` et `sudo` sont remplacés par le jeu. Les trois documents disent d'ouvrir un autre terminal.
- **Rapport et publication** : le rapport cite le commit figé au début du cycle (un commit fait pendant le cycle ne peut plus s'y glisser), `--publier` refuse un cycle partiel, `tools/publier.sh verifier` contrôle les trois rapports, refuse un dépôt distant qui ne répond pas, et le push est fait en une seule opération, étiquette retirée s'il échoue.
- **Test de la remise à zéro** : il ne prouvait plus rien, la partie étant déjà à zéro. Il entame maintenant une partie avant de la remettre à zéro.
- **Constat rejeté** : le lien piégé vers `/etc/shadow` ne prouvait rien de plus que les autres. Il pointe désormais vers un dossier de root, et l'empreinte de l'état de root couvre aussi le fichier du coffre.

### Cinquième relecture, courte (les corrections de la quatrième)

Deux angles : 3 constats distincts, tous confirmés et corrigés. Un contrôle ajouté à TA échouait à tort (retour à la ligne manquant dans sa sortie : la série de cycles s'est arrêtée dessus, la commande testée, elle, marchait). `tools/publier.sh verifier` exige maintenant tous les rapports que le README cite, un par base de test. Et `decouverte-admin clavier`, lancée depuis un shell de root, donne la seule commande qui marche alors (`passwd TON_COMPTE`), sans chercher à deviner le compte du tuteur.

Les relectures successives ont rendu 28, 37, 21, 15 puis 3 constats, de moins en moins graves : les deux dernières ne touchent plus le parcours du stagiaire.

### Publication par étiquette

`tools/publier.sh` prépare, vérifie et pousse une version étiquetée : la référence que `bootstrap.sh` clone par défaut et celle des commandes de la documentation sont réécrites ensemble, T10 refuse qu'elles diffèrent, et la publication est refusée si le rapport de tests versionné ne décrit pas exactement l'arbre à publier. La récupération par étiquette annotée a été essayée sur un dépôt local. Tant que l'étiquette n'est pas posée, tout pointe sur `main`.

## 29 novembre 2026 : publication, et une version v1 à ne pas utiliser

- **v1 publiée** (branche `main` et étiquette) après un cycle complet vert sur chacune des trois bases.
- **L'épreuve finale a échoué** : la commande du README, tapée telle quelle sur une cible propre, s'arrête au premier contrôle sur « Dépôt git injoignable ». La sonde du dépôt utilisait `wget --spider`, qui envoie une requête HEAD, et GitHub refuse HEAD sur cette adresse (405). Rien n'est modifié sur la machine, mais **v1 ne peut pas servir en ligne**.
- **Pourquoi les cycles ne l'avaient pas vu** : le banc sert le dépôt à la cible par `git://`, à travers son tunnel. La sonde et le clone par `https` n'étaient donc jamais joués. La spec demandait cette épreuve après publication (section 9.3) : elle a fait son travail.
- **Correctif** : la sonde lit vraiment l'adresse (GET). Une étiquette publiée ne se modifie pas : la correction est dans v2.
- **Tests ajoutés** : TP, dans chaque cycle, lance le bootstrap de l'arbre de travail contre le dépôt public en `https` (dernière étiquette publiée), pour ne plus dépendre du seul tunnel. TE, à lancer après chaque publication (`TESTS=TE tests/run-all.sh`), joue la commande exacte du README sur cible propre et compare le commit installé à celui de l'étiquette.
- **Leçon** : tout chemin que le banc remplace par un raccourci doit aussi avoir une épreuve sur le vrai chemin.

## 29 novembre 2026 : proxy et VirtualBox (version 3)

L'encadrant a annoncé un proxy d'entreprise probable et VirtualBox comme hyperviseur. Ni l'un ni l'autre n'existe au lab.

### Étude

Deux analystes, chacun suivi d'un vérificateur chargé de réfuter ses points : tous les accès réseau du jour J derrière un proxy (20 points, tous confirmés), et ce qui diffère sous VirtualBox (21 points, 19 confirmés). Un troisième a conçu le test du proxy. Ce qui en ressort :

- **Proxy simple ou à mot de passe simple** : le chemin en ligne passe, avec `--proxy` ou par un shell root.
- **Proxy qui n'accepte que la session Windows, proxy qui déchiffre le HTTPS, adresse interdite** : pas de remède en une commande. Le chemin en ligne ne peut pas être garanti tant que ces réponses ne sont pas connues : d'où la rubrique « Le réseau du poste, à demander la veille » de `docs/jour-J.md`, et le plan d'une VM préparée ailleurs (section 9, non essayé).
- **VirtualBox** : l'installation sans surveillance, cochée par défaut, crée un compte et un clavier non voulus ; les valeurs proposées (1 processeur, 2048 Mo) sont à changer. Tout cela vient du manuel et du code de VirtualBox, pas d'un essai : `tests/reste-a-valider.md` demande une répétition.

### Un proxy de lab, et le test T11

- **Montage** : `tests/proxy-lab.py`, un petit proxy HTTP (relais et méthode CONNECT, variantes à identifiant, à refus et à déchiffrement), tourne sur la machine de dev. La cible le voit sur sa boucle locale par un tunnel SSH inverse de plus, et sa sortie directe vers Internet est coupée. La coupure est prouvée avant chaque cas : la sonde directe échoue, la même par le proxy réussit.
- **T11, dans chaque cycle** : bootstrap complet avec `--proxy` ; proxy pris dans l'environnement de root ; proxy à identifiant par un shell root, depuis une cible propre, dépôt public en `https` ; les refus et leur cause ; rien du proxy ne reste sur la machine ; la mission 8 marche toujours.
- **T11P, après publication** : les deux lignes de la section 3 du dépannage, depuis l'adresse publique, derrière le proxy. Sa mécanique a été jouée avec la version 2 publiée : bilan vert en 50 secondes.

### Ce que les essais ont montré, et ce qui a changé dans le bootstrap

- **Un mot de passe écrit après `--proxy` est lisible par le stagiaire** : sudo recopie la commande dans le journal du système, et son compte est dans le groupe `adm`. Vérifié sur la cible. La marche à suivre est donc un shell root, où le proxy est exporté ; le bootstrap reprend le proxy de l'environnement, ne l'affiche et ne le journalise jamais avec son identifiant, et ne le passe plus à ce qui ne sort pas de la machine.
- **Six minutes d'écran muet** : sans proxy, sur un réseau où les noms se résolvent et où les connexions restent sans réponse, la sonde du miroir essayait une à une ses dix-huit adresses (383 secondes mesurées). Chaque sonde est maintenant bornée à 30 secondes : le refus arrive en moins d'une minute.
- **Le verrou des mises à jour automatiques** : sur ce même réseau, la mise à jour automatique d'Ubuntu attend indéfiniment en tenant le verrou de dpkg, et ne s'arrête pas quand on le lui demande (reproduit sur la cible). Le bootstrap attendait dix minutes puis échouait. Il arrête maintenant lui-même ce qui tient le verrou quand aucun paquet n'est en cours d'installation ; si `dpkg` tourne, il attend comme avant. Deux tests : T9 (un processus qui tient le verrou sans rien installer et ignore l'arrêt demandé) et T11 (la vraie mise à jour automatique, sur le réseau muet, derrière le proxy).
- **Cause probable** : quand une sonde du réseau échoue, le bootstrap nomme la cause s'il la reconnaît (identifiant refusé, adresse interdite, HTTPS déchiffré, proxy injoignable).
- **git** : jamais de question sur le terminal, et authentification simple forcée devant un proxy qui annonce aussi la session Windows (sans cela git échoue là où wget et apt passent).
- **`--proxy`** n'accepte que `http://`, et refuse un mot de passe qui contient un « @ » non encodé.
- **Les remèdes ne renvoient plus à une ISO hors ligne**, qui n'existe pas encore.

### Ce que T11 ne prouve pas

Le proxy du lab ne déchiffre que pour provoquer un refus, ne parle ni NTLM ni Kerberos, et ne filtre pas par catégorie. Un bilan vert ici ne dit rien du vrai proxy de l'entreprise. Le chemin qui ne dépend pas du réseau (mode hors ligne, image de VM) reste à écrire : lot P1.

## 29 novembre 2026 : publication de la version 3, puis partage de connexion

- **Version 3 publiée**, après trois cycles verts (93 contrôles) et les deux épreuves depuis l'adresse publique : la commande du README en accès direct (TE), et les deux lignes du dépannage derrière le proxy de lab (T11P). Une première série s'était arrêtée sur un faux positif de T11 : le rapport de tests publié par le cycle précédent, cloné sur la cible avec le dépôt, citait l'adresse du proxy de lab, et le test y voyait un réglage de proxy resté sur la machine.
- **Le réseau du jour J sera le partage de connexion d'un téléphone**, pas celui de l'entreprise : le proxy devient un cas de secours. `docs/jour-J.md` est recentré : installer le système sans réseau (ni mises à jour, ni volume), n'activer le partage que pour la commande. Les questions sur le proxy sont rangées dans `docs/depannage.md`, section 3.
- **Volume** : d'après le journal du proxy de lab, un bootstrap complet télécharge 67 Mo sur une installation minimale faite sans réseau, 61 Mo sur une installation minimale faite avec réseau, 25 Mo sur une installation complète.
- **Réseau lent** : nouveau test TL, hors cycle (`TESTS=TL tests/run-all.sh`). La cible est bridée à 2 Mbit/s en réception, avec 200 ms de délai et 1 % de pertes ; le bootstrap, dépôt public en `https`, finit par un bilan vert en 5 min 52 s.

## 29 novembre 2026 : deuxième partie, « ton premier serveur web » (version 4)

Sections 7.4 et 7.5 de la spec, incidents 1 et 2, et le test T7. Écrit par un agent, relu par trois relecteurs, puis corrigé.

### Écarts par rapport à la spec

- **Pas d'ISO hors ligne, pas de test T8, pas de `docs/image-disque.md`.** Le réseau du jour J est le partage de connexion d'un téléphone : le bootstrap y passe (75 Mo, essai sur réseau bridé). Le secours sans réseau est la VM exportée pendant la répétition sous VirtualBox, juste après le contrôle et avant tout essai (`docs/jour-J.md`, section 9), non essayé au lab.
- **Pas d'incident 3** (disque plein) : optionnel dans la spec, non écrit.
- **Confort de la session** (section 7.7) : non traité. Sur une installation complète, la session affiche une notification de mises à jour avec un bouton d'installation.
- **Le navigateur.** La spec parle du « navigateur de la VM » : l'installation minimale n'en a pas. Le bootstrap en installe un léger (`epiphany-browser`, 4 Mo avec ses dépendances, son moteur d'affichage est déjà sur l'ISO), comme paquet optionnel : son échec n'arrête rien, le bilan le nomme, et la fiche se suit avec `curl`. Si la machine a déjà un navigateur (Firefox de l'installation complète), rien n'est installé ni réglé.
- **La fiche** est `/srv/site/LISEZ-MOI.txt`, le même fichier que `~/site/LISEZ-MOI.txt` de la spec par le raccourci. Le diplôme et l'encadrant donnent le chemin entier : `less /srv/site/LISEZ-MOI.txt`.
- **Un incident est refusé quand le site ne marche pas** : chaque panne donne ainsi le symptôme que son ticket annonce. Le message renvoie à `reparer`.
- **`reparer` ne remet pas en place la configuration de nginx** (spec 7.5 : « quel que soit l'état de départ »). Si elle a été modifiée et que le site ne revient pas, la commande répond `KO` et renvoie à la relance du bootstrap. Le bootstrap remet la configuration sans démarrer le serveur : il faut ensuite retaper `reparer`. TA joue la remise de la configuration, aucun test ne joue la suite complète.

### Décisions

- **nginx n'est jamais démarré par le bootstrap.** Le paquet est installé sans lancer le service (son site par défaut, qui écoute sur toutes les adresses, ne sert donc jamais). Il est arrêté et désactivé une seule fois, à la première mise en place, notée par une marque chez root. Ensuite son état appartient au stagiaire : relancer le bootstrap ne l'arrête pas et ne le démarre pas.
- **Le site ne se voit que depuis la machine** : nginx n'écoute que sur `127.0.0.1`. T7 vérifie que rien ne répond par l'adresse du réseau.
- **Root n'écrit rien dans `/srv/site`, `~/site` ni `~/tickets`** : tout y est fait sous l'identité du stagiaire, par un script à part qui refuse de tourner en root. Rien n'y est effacé, sauf des liens et ce que le bootstrap pose lui-même (fiche, tickets) ; ce qui gêne est renommé.
- **`verifier` ne dépend pas de ce que le stagiaire a le droit de changer** : ni l'état de nginx, ni la page, ni le raccourci, ni les tickets. Il reste à `0 KO` pendant une panne.
- **Le navigateur s'ouvre par le menu**, entrée « Navigateur Web », et non par une commande : lancé depuis le terminal, le navigateur y écrit une soixantaine d'avertissements en anglais. Pour que cette entrée ouvre le navigateur installé, le bootstrap règle le navigateur par défaut du bureau, pour tous les comptes, et seulement quand ce navigateur est le seul. Il règle aussi sa page d'accueil (voir « Sur le vrai écran de la cible »).
- **La page n'est jamais mise en cache** : chaque visite laisse une ligne `200` au journal d'accès, celle que la fiche annonce.
- **Incident 2** : les droits sont retirés sous l'identité du stagiaire. Il répare donc avec `chmod 644`, sans `sudo`.

### Ce que les essais ont montré

- `test -r` (coreutils en Rust de la cible) répond faux pour un fichier lisible par un groupe secondaire : le contrôle du journal d'accès ouvre vraiment le fichier sous l'identité du stagiaire.
- La promotion vaut dans une session déjà ouverte, sans se reconnecter.
- Volume : 72 Mo par le proxy de lab pour un bootstrap complet sur l'installation minimale, 5 Mo de plus qu'avant ce lot. Durée : 53 à 59 secondes, contre 39 à 45.

### Relecture

Trois relecteurs (droits et robustesse, lisibilité pour un élève de 3e, tests) ont rendu 15 constats. Tous sont appliqués, sauf l'ajout de `chmod` au mémo, qui doit tenir sur une page A4 : le ticket 2 explique la commande. Un contre-vérificateur a ensuite relu chaque correction : un seul défaut, corrigé (l'aide de `decouverte-admin` nommait encore les pannes).

- **L'écran de l'encadrant est lu par le stagiaire.** `incident N` affichait la panne et sa solution. Il n'affiche plus que la commande pour lire le ticket ; les solutions sont dans `docs/jour-J.md`, section 7.
- **La solution au bas du ticket** suivait la consigne de quelques lignes : elle est repoussée sous une colonne de soixante points, pour qu'aucun écran de `less` ne montre à la fois la consigne et la solution.
- **Fin de la fiche** : elle demandait de lire un ticket qui n'existait pas encore. Elle fait maintenant appeler le tuteur et attendre.
- **Un nginx lancé à la main** (`sudo nginx`, hors de son service) laissait le site répondre alors que le service était arrêté : l'incident 1 n'aurait rien cassé, et `reparer` aurait répondu « rien à réparer ». `reparer` arrête ce serveur et relance le service ; son verdict exige le code 200, le service démarré et activé.
- **La page de départ suit un changement de prénom** tant que le stagiaire ne l'a pas modifiée. Dès qu'il l'a modifiée, elle n'est plus jamais touchée.
- **Plus d'écoute sur `::1`** : une machine sans IPv6 locale aurait empêché nginx de démarrer, sans que le bootstrap le dise.
- **`/favicon.ico`** : le navigateur le demande de lui-même, ce qui ajoutait des lignes `404` au journal que le stagiaire regarde. La configuration répond sans rien noter.
- **Le rapport de tests** recopie les sorties de la cible : la flèche que `systemctl enable` affiche aurait fait échouer le contrôle de typographie du cycle suivant, et le journal du système portait le nom de la machine de test. Les deux sont remplacés à l'écriture, et un cycle échoue si son rapport garde un caractère interdit.
- **Ajout après relecture** : `reparer` renvoie à la relance du bootstrap quand la configuration de nginx a été modifiée. TA abîme maintenant cette configuration avant une relance, et contrôle qu'elle est remise.

### Sur le vrai écran de la cible

La session du stagiaire a été ouverte à l'écran de la VM de test, clavier et souris pilotés par le moniteur de la machine virtuelle (installation minimale).

- Le menu montre « Navigateur Web » en premier ; le navigateur léger s'ouvre, en français, et affiche la page avec ses accents ; F5 recharge ; une seule ligne `200` par visite au journal d'accès.
- **La barre d'adresse du navigateur léger déforme ce qu'on tape vite** : elle complète d'elle-même (`htt` devient `https://`, `loc` devient `localhost` après une première visite), et le complément arrive en retard sur la frappe. `http://localhost` tapé à huit lettres par seconde est devenu `http://localhostps//` ; `localhost` est devenu `localhostalhost`, parti en recherche sur le web. Tapé lentement, tout passe. Aucun réglage ne coupe ce complément.
- **Décision** : le navigateur léger s'ouvre de lui-même sur `http://localhost` (page d'accueil réglée pour tous les comptes), et la fiche ne fait plus taper l'adresse que si la page ne s'affiche pas. Vu à l'écran : serveur arrêté, la fenêtre annonce « Impossible d'afficher ce site web » ; serveur démarré, F5 puis une réouverture montrent la page. T7 lance maintenant l'entrée du menu sans adresse, et exige la visite.
- Ce navigateur envoyait aussi chaque lettre tapée à un moteur de recherche, pour proposer des adresses : coupé par le même réglage.

### Ce qui n'est pas essayé

VirtualBox (affichage du navigateur sans accélération 3D), un vrai élève devant la fiche et les tickets, Firefox sur le vrai écran. La boucle ne joue ni le clic dans le menu ni la touche F5 : elle lance ce que lance l'entrée du menu. Voir `tests/reste-a-valider.md`.
