# Jour J : la procédure pas à pas

Les écrans de l'installeur, la commande et le contrôle ont été déroulés à la main sur une VM de test, écran par écran, avec l'ISO de référence. Les libellés entre guillemets sont ceux que l'installeur affiche.

Deux choses manquent au lab, et n'ont donc pas pu être essayées :

- **VirtualBox.** Ce qui est marqué « Sous VirtualBox » vient de son manuel et de son code, pas d'un essai.
- **Un vrai proxy d'entreprise.** Sans objet si le poste passe par le partage de connexion d'un téléphone, comme prévu. Les commandes « proxy » du dépannage ont été essayées avec un petit proxy de lab seulement.

Durée à prévoir : environ 20 minutes. Les attentes mesurées sur le lab : une minute et demie pour démarrer sur l'ISO, 8 minutes d'installation avec du réseau (3 sans), une minute pour le bootstrap. Le reste, c'est toi : les écrans de l'installeur, la commande à taper, le contrôle. Sous VirtualBox, si une tortue verte s'affiche en bas de la fenêtre de la VM (section 2), tout sera plus long.

## 1. À préparer la veille

| À emporter | Détail |
|---|---|
| L'ISO du système | `xubuntu-26.04.1-desktop-amd64.iso`, 5,2 Go, sur une clé USB ou déjà sur le poste |
| L'installeur de l'hyperviseur | VirtualBox, VMware ou Hyper-V, si le poste n'en a pas déjà un. Pour VirtualBox, voir « Le poste Windows » ci-dessous |
| Le mémo imprimé | `docs/memo-commandes.html`, une page A4, à ouvrir dans un navigateur puis imprimer |
| Cette page et `docs/depannage.md` | imprimées ou sur ton téléphone : tant que le bootstrap n'est pas passé, la VM n'a ni ces pages ni navigateur |
| La commande du jour J | recopiée sur papier : elle se tape à la main dans la VM. Le copier-coller entre Windows et la VM ne marche pas sans les additions invité. Ne les installe pas, elles n'ont jamais été essayées ici |
| Un téléphone avec du forfait | pour le partage de connexion : environ 75 Mo, voir « Le réseau » ci-dessous |

Vérifie l'ISO après l'avoir copiée. L'empreinte doit être `0cd5160f72ae6b7a26be7a29248b60cbd579b9e6aa8fbd274e95264da0ade43d`.

```text
Windows :  certutil -hashfile xubuntu-26.04.1-desktop-amd64.iso SHA256
Linux   :  sha256sum xubuntu-26.04.1-desktop-amd64.iso
```

### Le poste Windows, à vérifier la veille

Pour VirtualBox sur un poste d'entreprise. Rien de cette liste ne se règle le vendredi matin. Les chemins dans Windows sont donnés de mémoire, les faits viennent de l'installeur et du manuel de VirtualBox.

- **VirtualBox est-il déjà installé, et en quelle version ?** Demande-le à l'informatique. La version compte : un libellé change entre 7.1 et 7.2 (section 2).
- **Sinon, il faut un compte administrateur.** L'installeur de VirtualBox s'arrête sans ces droits. Il exige aussi, posé avant lui, le paquet « Microsoft Visual C++ 2019 Redistributable » (d'habitude `VC_redist.x64.exe`, à emporter aussi). Pendant l'installation, le réseau du poste se coupe quelques secondes.
- **N'installe pas l'« Extension Pack »** : il ne sert à rien ici et sa licence est à part.
- **Processeur x64, pas ARM** : Paramètres, Système, Informations système. Sur un poste ARM, l'ISO ne démarre pas.
- **Virtualisation activée** : Gestionnaire des tâches, onglet Performance, Processeur, ligne « Virtualisation : Activé ». Si elle est coupée, le réglage est dans le BIOS du poste : il faut un administrateur.
- **8 Go de mémoire, 20 Go de disque libres, poste branché sur le secteur.** À batterie faible, VirtualBox enregistre l'état des VM et les ferme.
- **Si tu as accès au poste la veille**, vérifie que VirtualBox y démarre une VM.

### Le réseau : le partage de connexion du téléphone

Le poste sera relié à Internet par le partage de connexion d'un téléphone. La VM passe par le poste (carte en NAT) : il n'y a rien à régler dans la VM.

- **N'active le partage qu'après l'installation du système.** Sans réseau, l'installation dure 3 minutes et ne télécharge rien. Avec du réseau, l'installeur applique de lui-même toutes les mises à jour (256 paquets le jour de l'essai) : c'est long, et lourd pour un forfait mobile. Ce volume n'a pas été mesuré.
- **Le bootstrap télécharge environ 75 Mo** : 72 Mo mesurés sur une installation minimale faite sans réseau. Sur une installation complète, 25 Mo mesurés avant l'ajout du serveur web, qui en pèse moins d'un de plus. Active le partage juste avant de taper la commande.
- **Sur une connexion lente, compte six à sept minutes** au lieu d'une. Mesuré sur le lab avec un réseau bridé à 2 Mbit/s, 200 ms de délai et 1 % de pertes : 5 min 52 s, bilan vert, avant l'ajout du serveur web (5 Mo de plus à télécharger).
- **Ensuite, plus besoin de réseau** : ni GameShell, ni la chasse aux codes, ni le serveur web de l'après-midi n'en ont besoin. Le site du stagiaire ne se voit que depuis la VM. Tu peux couper le partage après le bilan vert.
- **Windows consomme aussi.** Déclare ce réseau comme « connexion limitée » dans Windows (Paramètres, Réseau et Internet, propriétés du réseau : chemin donné de mémoire), sinon ses propres mises à jour peuvent partir sur ton forfait.

Si tu devais finalement passer par le réseau de l'entreprise, il y aura sûrement un proxy : les questions à poser avant vendredi et les commandes sont dans `docs/depannage.md`, section 3.

## 2. Créer la VM

Les valeurs sont celles du lab. Ce que cette section dit de VirtualBox vient de son code et de son manuel, pas d'un essai : le lab n'a pas VirtualBox.

- **L'ISO** dans le lecteur de CD virtuel.
- **Sous VirtualBox, refuse l'installation sans surveillance**, sur l'écran où tu choisis l'ISO. La case est en anglais, même si VirtualBox est en français, et son nom contient « Unattended Installation ».
  - VirtualBox 7.0 ou 7.1 : coche « Skip Unattended Installation ».
  - VirtualBox 7.2 : décoche « Proceed with Unattended Installation ».
  - Repère, en mode guidé : si l'écran suivant te demande un nom d'utilisateur et un mot de passe, la case est mal réglée, reviens en arrière.
  - Si l'installation part toute seule, sans te demander la langue : éteins la VM, supprime-la avec ses fichiers et recrée-la. Cette installation automatique met le clavier en QWERTY et crée un compte que tu n'as pas choisi.
- **Type** : Linux, Ubuntu 64 bits. Sous VirtualBox, laisse ce que l'assistant propose après le choix de l'ISO, une ligne « Ubuntu ... (64-bit) ». Il n'existe pas d'entrée « 26.04 », c'est normal. À choisir à la main : Linux, Ubuntu, « Ubuntu (64-bit) », pas « Xubuntu (64-bit) ».
- **2 processeurs, 4096 Mo de mémoire, disque de 25 Go.** Règle les trois valeurs toi-même : VirtualBox propose 1 processeur, et selon le type retenu 2048 Mo avec 25 Go (« Ubuntu ») ou 1024 Mo avec 10 Go (« Xubuntu »).
- **Pas d'EFI.** Laisse décochée la case « Use EFI » (VirtualBox 7.2) ou « Enable EFI (special OSes only) » (7.0 et 7.1) : les essais ont été faits en BIOS.
- **Une carte réseau en NAT.** Sous VirtualBox, laisse « NAT », le choix par défaut. Pas « Réseau NAT » ni « Accès par pont ».

### Installer sans réseau

Laisse le partage de connexion du téléphone coupé pendant toute l'installation du système (section 3) : le poste n'a alors pas Internet, la VM non plus, et l'installeur fait l'installation « sans réseau », la mieux connue du lab. Tu l'activeras à la section 4.

Si le poste a quand même Internet à ce moment-là, choisis à l'étape 5 « Je ne souhaite pas me connecter à internet pour l'instant ». Non essayé : il n'est pas sûr que ce choix empêche tout téléchargement quand le réseau est là.

### Si la VM refuse de démarrer, ou tourne au ralenti

Sous VirtualBox, d'après son manuel :

- **Un message qui parle de « VT-x » ou d'« AMD-V »** : la virtualisation est coupée dans le BIOS du poste. Il faut un administrateur, ou un autre poste.
- **Une tortue verte en bas à droite de la fenêtre de la VM** : Hyper-V est actif sur le poste. VirtualBox marche, mais au ralenti : tout sera plus long que les durées de cette page. Attends, ne coupe rien.
- **Un message qui parle de « Hyper-V » ou de « Windows Hypervisor Platform »** : il manque une fonction de Windows que seul un administrateur peut activer.

## 3. Installer le système

Démarre la VM sur l'ISO.

### Sous VirtualBox : à savoir avant de commencer

- **La touche hôte.** La touche Ctrl de droite est la « touche hôte » de VirtualBox : elle rend le clavier à Windows. Son nom est rappelé en bas à droite de la fenêtre de la VM. Un clic dans la fenêtre rend le clavier à la VM. La souris passe de l'un à l'autre sans rien faire.
- **L'écran coupé.** L'écran de la VM fait 1280 sur 800 points et ne suit pas la taille de la fenêtre. Si le bas est coupé ou si des barres de défilement apparaissent, passe en mode mise à l'échelle : menu « Écran », « Mode mise à l'échelle », ou touche Ctrl de droite et C. La même combinaison en sort.
- **Les menus cachés.** Dans ce mode, les menus de VirtualBox sont cachés : Ctrl de droite et la touche Début (« Home ») les affichent.
- Un bouton « Suivant » que tu ne vois pas n'est pas un installeur bloqué : c'est l'écran qui est coupé.
- **Des lignes d'erreur sur fond noir.** « vmwgfx seems to be running on an unsupported hypervisor » peut s'afficher à chaque démarrage de la VM. Ignore ces lignes, c'est sans conséquence. Ne change pas de carte graphique, même si le message le conseille.

### Les écrans de l'installeur

| Étape | Écran | Ce qu'il faut faire |
|---|---|---|
| 1 | Menu noir « Try or Install Xubuntu » | Appuie sur Entrée. Le bureau arrive au bout d'une minute et demie, en anglais |
| 2 | Bureau | **L'installeur ne se lance pas tout seul.** Double-clique sur l'icône « Install Xubuntu 26.04.1 LTS », à gauche de l'écran |
| 3 | « Choose your language » | Fais défiler la liste, clique sur « Français », puis « Suivant » |
| 4 | « Disposition du clavier » | « Français » est déjà choisi, variante « Français (variante) ». « Suivant » |
| 5 | « Connexion Internet » | « Je ne souhaite pas me connecter à internet pour l'instant », puis « Suivant ». Si tu veux quand même les mises à jour pendant l'installation : « Utiliser une connexion câblée » |
| 6 | « Mise à jour disponible » (seulement avec du réseau) | Clique sur **« Ignorer »**, en bas à droite. Ne mets pas l'installeur à jour |
| 7 | « Type d'installation » | « Installation interactive », puis « Suivant » |
| 8 | « Applications et mises à jour » | **Choisis « Xubuntu Minimal ».** Attention : c'est « Xubuntu Desktop » qui est coché par défaut. Si tu l'as laissé, ne recommence pas : l'installation complète est plus longue et plus lourde (11 Go), mais le bootstrap y a été testé aussi. Puis « Suivant » |
| 9 | « Optimisez votre ordinateur » | Laisse les deux cases décochées. « Suivant » |
| 10 | « Configuration du disque » | « Effacer le disque et installer Xubuntu », puis « Suivant » |
| 11 | « Chiffrement et système de fichiers » | « Pas de chiffrement », puis « Suivant » |
| 12 | « Créer votre compte » | Ton nom, ton nom d'utilisateur, ton mot de passe deux fois. Ce compte est le tien, pas celui du stagiaire. Laisse coché « Demander mon mot de passe pour ouvrir une session ». « Suivant » |
| 13 | « Sélectionnez votre fuseau horaire » | « Europe/Paris », puis « Suivant » |
| 14 | « Prêt à installer » | Vérifie la ligne « Applications : Xubuntu Minimal », puis clique sur « Installer » |
| 15 | Diaporama « Installation du système... » | Attends : 8 minutes mesurées avec du réseau, 3 minutes sans. Si l'écran devient noir, c'est la mise en veille de l'écran : bouge la souris |
| 16 | « Installation terminée » | « Redémarrer maintenant » |
| 17 | « Please remove the installation medium, then press ENTER » | Sous VirtualBox : appuie seulement sur Entrée, le disque est retiré tout seul (sinon, voir « Au redémarrage »). Autre hyperviseur : retire d'abord l'ISO du lecteur virtuel |
| 18 | Écran de connexion | Ouvre ta session |

Avec du réseau, l'installeur applique de lui-même les mises à jour et installe les paquets de langue. Sans réseau, le bureau reste en partie en anglais jusqu'au bootstrap. Les deux cas ont été testés.

### Au redémarrage

- **Sous VirtualBox, le menu noir « Try or Install Xubuntu » revient** à la place de l'écran de connexion : le disque est resté dans le lecteur. Menu « Périphériques », « Lecteurs optiques », « Remove Disk From Virtual Drive » (libellé resté en anglais ; accepte « Éjection forcée » si elle est proposée). Puis menu « Machine », « Redémarrage ». L'installation n'est pas perdue.
- **Après une installation sans réseau** : l'étape 6 n'est pas apparue, l'installation a duré 3 minutes, le bureau est en partie en anglais jusqu'au bootstrap. C'est normal.

### Sous VirtualBox : un instantané avant la commande

Non essayé : le lab n'a pas VirtualBox.

1. Ta session ouverte, avant de taper la commande : menu « Machine » de la fenêtre de la VM, « Prendre un instantané... », nom « systeme-installe », puis OK.
2. Si la suite tourne mal et que relancer la commande ne suffit pas : ferme la fenêtre de la VM, choisis « Éteindre la machine » et coche « Restaurer l'instantané actuel ».
3. Démarre la VM : elle reprend à l'instant de l'instantané, avec l'heure de cet instant.
4. Éteins-la alors normalement (dans un terminal : `sudo poweroff`), puis démarre-la de nouveau. C'est au démarrage à froid qu'elle relit l'heure du poste : un simple redémarrage ne le garantit pas.
5. Retape ensuite la commande.

## 4. Lancer la commande

Sous VirtualBox, si le poste s'est mis en veille ou si la VM a été mise en pause depuis son démarrage : son horloge a pris du retard, et quelques minutes suffisent à faire échouer le bootstrap à son étape 3 (« Index des paquets »). Avant de taper la commande, éteins complètement la VM (dans un terminal : `sudo poweroff`), puis démarre-la de nouveau. Un simple redémarrage ne garantit pas qu'elle relise l'heure du poste.

Active maintenant le partage de connexion du téléphone et relie le poste à ce réseau : la commande télécharge environ 75 Mo. Vérifie d'abord que le poste a Internet, en ouvrant un site dans son navigateur.

Ouvre un terminal avec Ctrl+Alt+T (ou par le menu en haut à gauche, « Émulateur de terminal ») et tape la commande, en remplaçant le prénom :

```sh
wget -qO- https://raw.githubusercontent.com/Yaxton/Linux_Discovery4students/v4/bootstrap.sh | sudo bash -s -- --prenom Alex
```

- Le tube `|` se tape avec AltGr et le 6 du haut du clavier, pas celui du pavé numérique. Essaie-le d'abord seul.
- `sudo` demande ton mot de passe.
- Si les lettres A et Q sont inversées, le clavier est en QWERTY : voir `docs/depannage.md`, section 6.
- Un prénom composé se met entre guillemets : `--prenom "Jean-Pierre"`.

Si le tube ne passe pas, tape ces deux commandes, sans tube (variante non essayée telle quelle dans le lab) :

```sh
wget -O b.sh https://raw.githubusercontent.com/Yaxton/Linux_Discovery4students/v4/bootstrap.sh
sudo bash b.sh --prenom Alex
```

### Derrière un proxy

Sans objet avec le partage de connexion. Sur le réseau d'une entreprise, la commande change, et un mot de passe de proxy ne s'écrit jamais après `--proxy` : tout est dans `docs/depannage.md`, section 3.

### Ce que tu dois voir

Le script affiche huit étapes numérotées, puis un bilan. Sur le lab, il met une minute.

- `BILAN : OK` : la machine est prête.
- Une ligne `KO` suivie d'une ligne `->` : la ligne `->` donne la correction. Corrige, puis relance la même commande. Une ligne `Cause probable :` peut suivre : voir `docs/depannage.md`, section 3.
- `BILAN : KO` à la fin : les lignes `KO` du bilan nomment ce qui manque. Relance la même commande, elle remet en place ce qui manque. Voir `docs/depannage.md`, section 9.
- Rien ne s'affiche après ton mot de passe, pas même la ligne « Journée découverte Linux ». Si l'invite revient : `wget` n'a rien téléchargé, relance sans le `q` de `-qO-` pour lire son erreur. Si l'invite ne revient pas au bout de 30 secondes : Ctrl+C. Le réseau ne répond pas à `wget` : vérifie que le poste a Internet (partage de connexion actif, un site s'ouvre dans son navigateur). Sur un réseau d'entreprise, c'est souvent un proxy : `docs/depannage.md`, section 3.

## 5. Contrôle visuel de deux minutes

D'abord dans ta session, sans la fermer :

1. `sudo decouverte-admin verifier | tail -n 1` doit finir par `0 KO`.
2. Tape `gameshell` : le jeu démarre en français. Appuie sur Entrée. Quand le texte s'arrête en bas de la fenêtre, appuie une fois sur la barre d'espace, puis de nouveau sur Entrée. À l'invite `[mission 1] $`, tape `gsh exit`. Cet essai reste dans ton compte : celui du stagiaire n'est pas touché, son jeu commencera au début.

Puis dans la session du stagiaire :

3. Ferme ta session. Sur l'écran de connexion, clique sur le nom affiché, choisis le prénom du stagiaire dans la liste, puis tape le mot de passe `linux`.
4. Ouvre un terminal avec Ctrl+Alt+T : le message « Bonjour Prénom ! » s'affiche, suivi de cinq lignes.
5. Tape `mission` : l'entraînement s'affiche, avec le code `premier-pas-linux`. Ne le valide pas.
6. Tape un tube `|` (AltGr et 6) pour vérifier que le clavier est bien en AZERTY, puis efface-le.
7. Clique sur le menu, tout en haut à gauche de l'écran, puis sur « Navigateur Web » : une fenêtre de navigateur s'ouvre. Sur une installation minimale, elle annonce « Impossible d'afficher ce site web » pour l'adresse `http://localhost` : c'est normal, ce navigateur s'ouvre sur le site du stagiaire, et son serveur web n'est pas encore démarré. Ferme la fenêtre. Si rien ne s'ouvre du tout, ou si une fenêtre te demande de choisir un navigateur (la machine n'en a pas : ferme-la sans rien choisir), la journée se fait quand même : la fiche du stagiaire donne la commande `curl` à la place.

Ne lance pas `gameshell` dans la session du stagiaire : quitter le jeu enregistre une partie, et il ne verrait plus la page de bienvenue. Si tu as validé un code par mégarde, `sudo decouverte-admin reset` remet la chasse à zéro (voir l'encadré ci-dessous pour le taper depuis sa session).

## 6. Déroulé conseillé de la journée

| Moment | Activité | Ton rôle |
|---|---|---|
| Accueil, 10 minutes | Ouvrir un terminal, taper une commande, Entrée, Tab, flèche haut | Montrer `aide` et le mémo imprimé |
| Matin | `gameshell`, en autonomie. Viser les 20 premières missions | Passer de temps en temps. Lui dire dès le début : `gsh goal` affiche la mission, `gsh check` la valide, et quand un texte s'arrête en bas de l'écran, la barre d'espace affiche la suite et `q` rend la main |
| Après-midi | `mission` : la chasse aux 8 codes, en autonomie | Lui faire d'abord quitter GameShell (`gsh exit`) : la chasse ne se joue pas depuis le jeu, et `mission` le lui rappelle s'il oublie. Suivre avec `sudo decouverte-admin etat`. Les indices sont faits pour qu'il n'ait pas à t'appeler |
| Fin de la chasse | Le diplôme s'affiche et lui demande de t'appeler | `sudo decouverte-admin promouvoir` lui donne le grade d'administrateur pour la suite |
| Ensuite | « Ton premier serveur web » : il suit une fiche en six étapes | Lui faire taper `less /srv/site/LISEZ-MOI.txt`. Voir « La deuxième partie » ci-dessous |
| Quand il t'appelle, à la fin de sa fiche | Deux pannes à réparer, chacune annoncée par le ticket d'un faux client | `sudo decouverte-admin incident 1`, puis `incident 2` quand la première est réparée |

Il peut quitter GameShell et y revenir : sa partie est enregistrée, `gameshell` la reprend.

**Où taper tes commandes pendant la journée.** Les commandes `sudo decouverte-admin ...` se tapent sous ton compte : tant qu'il n'est pas promu, celui du stagiaire n'en a pas le droit, `sudo` lui répond par un refus en anglais. Après `promouvoir`, son compte en a le droit lui aussi : continue quand même sous le tien. Sans fermer sa session, dans son terminal :

```sh
su - TON_COMPTE                # ton mot de passe
sudo decouverte-admin etat     # ton mot de passe, encore
exit                           # tu rends le terminal au stagiaire
```

Si ce terminal est dans GameShell (invite `[mission N] $`), ouvre-en un autre avec Ctrl+Alt+T et ferme-le ensuite : dans le jeu, `su` et `sudo` répondent « command not found », et `exit` fermerait sa partie.

### La deuxième partie : le serveur web et ses pannes

Elle commence quand tu as tapé `sudo decouverte-admin promouvoir`. Le grade vaut tout de suite, dans sa session déjà ouverte : il n'a pas à se reconnecter. Pour lui, `sudo` demande son mot de passe à lui (`linux`, sauf si tu en as choisi un autre).

**Ce que la machine a d'origine.** Le serveur web nginx est installé, mais arrêté, et il ne se lance pas au démarrage : le démarrer est son premier geste. Une page de départ à son prénom l'attend dans `/srv/site`, avec un raccourci `site` dans son dossier personnel. Le site ne répond qu'à l'adresse `http://localhost` : il ne se voit que depuis la VM.

**La fiche.** `less /srv/site/LISEZ-MOI.txt` : il la garde ouverte dans un terminal et tape les commandes dans un second (Ctrl+Alt+T). Six étapes : démarrer nginx, le faire démarrer tout seul, voir sa page dans le navigateur, la modifier avec `nano`, regarder les visites arriver dans le journal avec `tail -f`, puis attendre son premier ticket.

**Le navigateur.** Il s'ouvre par le menu, entrée « Navigateur Web ». Sur une installation minimale, c'est un navigateur léger posé par le bootstrap : il s'ouvre de lui-même sur `http://localhost`, sans adresse à taper, et la touche F5 recharge la page. S'il tape quand même une adresse dans sa barre, qu'il le fasse sans se presser : ce navigateur complète ce qu'on tape, et mélange les lettres quand on va vite (vu sur l'écran de la VM de test). Sur une installation complète, c'est Firefox : il y tape `http://localhost`, et un second onglet s'ouvre au premier lancement. Sans navigateur, tout se fait aussi avec `curl http://localhost`.

**Les pannes.** Attends qu'il t'appelle : la dernière étape de sa fiche (étape 6, après le journal des visites) lui dit de te montrer son site et d'attendre son premier ticket. Lance alors la première panne, sous ton compte (voir « Où taper tes commandes » ci-dessus), dans un terminal à part que tu fermes aussitôt, puis dis-lui que son ticket est là :

```sh
sudo decouverte-admin incident 1    # le serveur web s'arrête, le site ne répond plus
sudo decouverte-admin incident 2    # la page perd ses droits : erreur 403
sudo decouverte-admin reparer       # remet le site en état, quel que soit l'état de départ
```

- Chaque incident dépose un ticket dans le dossier `tickets` de son dossier personnel : `ticket-1.txt`, puis `ticket-2.txt`. Il le lit avec `less tickets/ticket-1.txt`, depuis son dossier personnel.
- La commande n'affiche ni la panne ni sa solution : il lit ton écran. Les solutions sont dans la section 7, et à la fin de chaque ticket, loin sous une colonne de points, pour qu'il ne tombe pas dessus sans le vouloir. Une fois promu, il peut taper lui-même `sudo decouverte-admin reparer` s'il la voit passer : d'où le terminal à part.
- Un incident se lance sur un site qui marche. Sinon la commande refuse et te renvoie à `reparer`. Avant de la suivre : s'il n'a pas encore démarré son serveur (étapes 1 et 2 de sa fiche), ou s'il travaille encore sur le ticket d'avant, ce n'est pas une panne. Laisse-le finir, puis relance l'incident.
- `reparer` ne touche pas au texte de sa page. Elle dit ce qu'elle a remis en place. Elle laisse toujours le serveur démarré et lancé au démarrage : ne la tape pas avant qu'il ait fait les étapes 1 et 2 de sa fiche, elle les ferait à sa place.
- Pour revenir à l'état d'origine (après un essai de ta part, par exemple) : `sudo decouverte-admin retrograder` lui retire le grade, `sudo systemctl disable --now nginx` arrête le serveur et ne le lance plus au démarrage. Relancer le bootstrap ne le fait pas : une fois le serveur mis en place, son état appartient au stagiaire. Pour retrouver la page de départ : dans sa session, `rm /srv/site/index.html`, puis `sudo decouverte-admin reparer`, puis de nouveau `sudo systemctl disable --now nginx`. Si tu as lancé un incident pendant l'essai, ses tickets restent dans son dossier personnel, solution comprise : pour les retirer, toujours dans sa session, `rm -r /home/stagiaire/tickets`.
- `sudo decouverte-admin etat` finit par une ligne « Site web » : serveur démarré ou arrêté, lancé ou non au démarrage, et le code que répond `http://localhost` (200 quand tout va bien). Avant la deuxième partie, elle dit « serveur arrêté, pas lancé au démarrage, http://localhost répond 000 » : c'est l'état d'origine, pas une panne.

Cette partie n'a pas été chronométrée avec un élève.

## 7. Solutions des missions

Les codes sont tirés au hasard à l'installation : ils ne figurent nulle part dans ce dépôt. Les commandes ci-dessous sont celles du troisième indice de chaque mission.

| Mission | Notion | Commandes | Où est le code |
|---|---|---|---|
| Entraînement | Le principe | `valider premier-pas-linux` | Dans l'énoncé |
| 1. Cachette | Fichiers cachés | `cd` puis `cat missions/01-cachette/.tresor.txt` | Fichier caché, parmi des leurres |
| 2. Labyrinthe | Recherche | `cd`, puis `find missions/02-labyrinthe -name tresor.txt`, puis `cat $(find missions/02-labyrinthe -name tresor.txt)` | Un fichier dans 200 dossiers |
| 3. Journal | `grep` | `grep ALERTE /var/log/decouverte/serveur.log` | La seule ligne ALERTE d'un journal de 6000 lignes |
| 4. Comptage | Tube et `wc -l` | `grep ERREUR /var/log/decouverte/serveur.log \| wc -l` | Le code est le nombre affiché |
| 5. Coffre | Droits et `sudo` | `sudo cat /srv/coffre/code-secret.txt` | Fichier de root, lisible par une règle sudo |
| 6. Balise | Services | `sudo systemctl start balise` puis `cat /run/balise/code.txt` | Publié par le service tant qu'il tourne |
| 7. Espion | Processus | `ps aux \| grep espion` | Dans la ligne de commande du processus |
| 8. Vitrine | Web en local | `curl http://localhost:8080` | Dans la page servie |

Pour voir les codes eux-mêmes : `sudo cat /var/lib/decouverte/secrets/codes`. Ce sont trois mots courants tirés au hasard : si un assemblage te déplaît, `sudo decouverte-admin reset` en tire d'autres.

### Le serveur web

Les commandes de la fiche, dans l'ordre, puis celles qui réparent chaque panne. Ce sont celles que la boucle de test tape sous le compte du stagiaire.

| Étape | Commandes | Ce qu'il doit voir |
|---|---|---|
| 1. Démarrer | `systemctl status nginx`, `sudo systemctl start nginx` | La ligne « Active » passe de `inactive (dead)` à `active (running)` |
| 2. Au démarrage | `sudo systemctl enable nginx` | Quelques lignes en anglais |
| 3. Voir | `curl http://localhost`, puis le menu, « Navigateur Web » (adresse `http://localhost`) | Sa page, à son prénom |
| 4. Modifier | `cd`, `cd site`, `nano index.html` ; Ctrl+O puis Entrée enregistre, Ctrl+X quitte | Le navigateur montre le nouveau texte après F5 |
| 5. Journal | `tail -f /var/log/nginx/access.log`, Ctrl+C pour arrêter | Une ligne par visite, avec le code 200 |
| Ticket 1 | `systemctl status nginx`, puis `sudo systemctl start nginx` | Le site répond de nouveau |
| Ticket 2 | `ls -l /srv/site`, puis `chmod 644 /srv/site/index.html` (sans `sudo` : la page est à lui) | L'erreur 403 disparaît |

## 8. En cas de problème

Voir `docs/depannage.md`. Une fois le bootstrap passé, le document est aussi sur la machine : `sudo less /opt/decouverte/docs/depannage.md`. Les trois commandes à retenir :

```sh
sudo decouverte-admin verifier      # ce qui est en place, ce qui manque
sudo decouverte-admin etat          # où en est le stagiaire
sudo less /var/log/decouverte-bootstrap.log
```

## 9. Plan B : apporter la VM déjà prête

Pour le cas où il n'y aurait pas de réseau du tout le jour J. Ce plan vient du manuel de VirtualBox : **il n'a pas été essayé dans le lab.**

1. Sur un autre PC, qui a VirtualBox et un accès direct à Internet, fais toute la procédure la veille (sections 2 à 5). Le prénom est celui que tu donnes à la commande ce jour-là.
2. Éteins la VM. Menu « Fichier », « Exporter un appareil virtuel... » : tu obtiens un seul fichier `.ova` de plusieurs gigaoctets.
3. Le jour J, sur le poste de l'entreprise : menu « Fichier », « Importer un appareil virtuel... ». Démarre la VM et refais le contrôle de la section 5.

Plus besoin d'ISO, de réseau ni de proxy. Les limites :

- Les instantanés ne suivent pas : seul l'état courant de la VM est exporté.
- Le fichier `.ova` peut dépasser 4 Go : la clé USB doit accepter un fichier de cette taille, comme pour l'ISO.
- Sur le poste du jour J, il faut la même version de VirtualBox ou une plus récente (précaution, non vérifiée).
- Ce plan ne dispense pas de vérifier que VirtualBox démarre une VM sur ce poste (section 1).

Le plus simple : pendant la répétition sous VirtualBox (`tests/reste-a-valider.md`), exporter la VM juste après le contrôle de la section 5, avant tout essai de la chasse ou du serveur web.
