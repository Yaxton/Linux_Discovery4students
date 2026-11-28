# Jour J : la procédure pas à pas

Tout ce qui suit a été déroulé à la main sur une VM de test, écran par écran, avec l'ISO de référence. Les libellés entre guillemets sont ceux que l'installeur affiche.

Durée à prévoir : 15 minutes en tout (10 pour installer le système, moins d'une pour la commande, le reste pour le contrôle).

## 1. À préparer la veille

| À emporter | Détail |
|---|---|
| L'ISO du système | `xubuntu-26.04.1-desktop-amd64.iso`, 5,2 Go, sur une clé USB ou déjà sur le poste |
| L'installeur de l'hyperviseur | VirtualBox, VMware ou Hyper-V, si le poste n'en a pas déjà un |
| Le mémo imprimé | `docs/memo-commandes.html`, une page A4, à ouvrir dans un navigateur puis imprimer |
| Cette page | imprimée ou sur ton téléphone : dans la VM, tu n'auras pas de navigateur pour la relire |
| La commande du jour J | recopiée sur papier : elle se tape à la main dans la VM |

Vérifie l'ISO après l'avoir copiée. L'empreinte doit être `0cd5160f72ae6b7a26be7a29248b60cbd579b9e6aa8fbd274e95264da0ade43d`.

```text
Windows :  certutil -hashfile xubuntu-26.04.1-desktop-amd64.iso SHA256
Linux   :  sha256sum xubuntu-26.04.1-desktop-amd64.iso
```

## 2. Créer la VM

- Type : Linux, Ubuntu 64 bits.
- 2 processeurs, 4096 Mo de mémoire, disque de 25 Go.
- Une carte réseau en NAT.
- L'ISO dans le lecteur de CD virtuel.
- Si l'hyperviseur propose une « installation sans surveillance » (VirtualBox 7 le fait), refuse-la : l'installation se fait à la main, pour avoir les choix ci-dessous. Ce point n'a pas pu être essayé dans le lab, qui n'a pas VirtualBox.

## 3. Installer le système

Démarre la VM sur l'ISO.

| Étape | Écran | Ce qu'il faut faire |
|---|---|---|
| 1 | Menu noir « Try or Install Xubuntu » | Appuie sur Entrée. Le bureau arrive au bout d'une minute et demie, en anglais |
| 2 | Bureau | **L'installeur ne se lance pas tout seul.** Double-clique sur l'icône « Install Xubuntu 26.04.1 LTS », à gauche de l'écran |
| 3 | « Choose your language » | Fais défiler la liste, clique sur « Français », puis « Suivant » |
| 4 | « Disposition du clavier » | « Français » est déjà choisi, variante « Français (variante) ». « Suivant » |
| 5 | « Connexion Internet » | « Utiliser une connexion câblée », puis « Suivant ». Sans réseau : « Je ne souhaite pas me connecter à internet pour l'instant » |
| 6 | « Mise à jour disponible » (seulement avec du réseau) | Clique sur **« Ignorer »**, en bas à droite. Ne mets pas l'installeur à jour |
| 7 | « Type d'installation » | « Installation interactive », puis « Suivant » |
| 8 | « Applications et mises à jour » | **Choisis « Xubuntu Minimal ».** Attention : c'est « Xubuntu Desktop » qui est coché par défaut. Puis « Suivant » |
| 9 | « Optimisez votre ordinateur » | Laisse les deux cases décochées. « Suivant » |
| 10 | « Configuration du disque » | « Effacer le disque et installer Xubuntu », puis « Suivant » |
| 11 | « Chiffrement et système de fichiers » | « Pas de chiffrement », puis « Suivant » |
| 12 | « Créer votre compte » | Ton nom, ton nom d'utilisateur, ton mot de passe deux fois. Ce compte est le tien, pas celui du stagiaire. Laisse coché « Demander mon mot de passe pour ouvrir une session ». « Suivant » |
| 13 | « Sélectionnez votre fuseau horaire » | « Europe/Paris », puis « Suivant » |
| 14 | « Prêt à installer » | Vérifie la ligne « Applications : Xubuntu Minimal », puis clique sur « Installer » |
| 15 | Diaporama « Installation du système... » | Attends : 8 minutes mesurées avec du réseau, 3 minutes sans. Si l'écran devient noir, c'est la mise en veille de l'écran : bouge la souris |
| 16 | « Installation terminée » | « Redémarrer maintenant » |
| 17 | « Please remove the installation medium, then press ENTER » | Retire l'ISO du lecteur virtuel dans l'hyperviseur, puis appuie sur Entrée |
| 18 | Écran de connexion | Ouvre ta session |

Avec du réseau, l'installeur applique de lui-même les mises à jour et installe les paquets de langue. Sans réseau, le bureau reste en partie en anglais jusqu'au bootstrap. Les deux cas ont été testés.

## 4. Lancer la commande

Ouvre un terminal avec Ctrl+Alt+T (ou par le menu en haut à gauche, « Émulateur de terminal ») et tape la commande, en remplaçant le prénom :

```sh
wget -qO- https://raw.githubusercontent.com/Yaxton/Linux_Discovery4students/main/bootstrap.sh | sudo bash -s -- --prenom Alex
```

- Le tube `|` se tape avec AltGr et 6.
- `sudo` demande ton mot de passe.
- Si les lettres A et Q sont inversées, le clavier est en QWERTY : voir `docs/depannage.md`, section 6.
- Un prénom composé se met entre guillemets : `--prenom "Jean-Pierre"`.
- Derrière un proxy, il faut le donner deux fois, voir `docs/depannage.md`.

Le script affiche huit étapes numérotées, puis un bilan. Sur le lab, il met moins d'une minute.

- `BILAN : OK` : la machine est prête.
- `BILAN : KO` : chaque ligne `KO` est suivie de sa correction. Corrige, puis relance la même commande. Voir `docs/depannage.md`.
- Rien ne s'affiche après ton mot de passe : `wget` n'a rien téléchargé. Relance sans le `q` de `-qO-` pour lire son erreur.

## 5. Contrôle visuel de deux minutes

1. Dans ta session : `sudo decouverte-admin verifier | tail -n 1` doit finir par `0 KO`.
2. Ferme ta session. Sur l'écran de connexion, clique sur le nom affiché, choisis le prénom du stagiaire dans la liste, puis tape le mot de passe `linux`.
3. Ouvre un terminal avec Ctrl+Alt+T : le message « Bonjour Prénom ! » s'affiche, suivi de cinq lignes.
4. Tape `mission` : l'entraînement s'affiche, avec le code `premier-pas-linux`.
5. Tape `gameshell` : le jeu démarre en français. Appuie sur Entrée trois fois, puis tape `gsh exit` pour sortir.
6. Tape un tube `|` (AltGr et 6) pour vérifier que le clavier est bien en AZERTY.

Avant de laisser la main, remets le jeu à zéro si tu as validé quelque chose pendant ce contrôle : `sudo decouverte-admin reset` dans ta session, et `gameshell --recommencer` dans celle du stagiaire.

## 6. Déroulé conseillé de la journée

| Moment | Activité | Ton rôle |
|---|---|---|
| Accueil, 10 minutes | Ouvrir un terminal, taper une commande, Entrée, Tab, flèche haut | Montrer `aide` et le mémo imprimé |
| Matin | `gameshell`, en autonomie. Viser les 20 premières missions | Passer de temps en temps. Lui dire dès le début : `gsh goal` affiche la mission, `gsh check` la valide, et quand un texte s'arrête en bas de l'écran, la barre d'espace affiche la suite et `q` rend la main |
| Après-midi | `mission` : la chasse aux 8 codes, en autonomie | Lui faire d'abord quitter GameShell (`gsh exit`) : la chasse ne se joue pas depuis le jeu, et `mission` le lui rappelle s'il oublie. Suivre avec `sudo decouverte-admin etat`. Les indices sont faits pour qu'il n'ait pas à t'appeler |
| Fin de la chasse | Le diplôme s'affiche et lui demande de t'appeler | `sudo decouverte-admin promouvoir` lui donne le grade d'administrateur pour la suite |

Il peut quitter GameShell et y revenir : sa partie est enregistrée, `gameshell` la reprend.

## 7. Solutions des missions

Les codes sont tirés au hasard à l'installation : ils ne figurent nulle part dans ce dépôt. Les commandes ci-dessous sont celles du troisième indice de chaque mission.

| Mission | Notion | Commandes | Où est le code |
|---|---|---|---|
| Entraînement | Le principe | `valider premier-pas-linux` | Dans l'énoncé |
| 1. Cachette | Fichiers cachés | `cd` puis `cat missions/01-cachette/.tresor.txt` | Fichier caché, parmi des leurres |
| 2. Labyrinthe | Recherche | `find missions/02-labyrinthe -name tresor.txt` puis `cat` sur le chemin affiché | Un fichier dans 200 dossiers |
| 3. Journal | `grep` | `grep ALERTE /var/log/decouverte/serveur.log` | La seule ligne ALERTE d'un journal de 6000 lignes |
| 4. Comptage | Tube et `wc -l` | `grep ERREUR /var/log/decouverte/serveur.log \| wc -l` | Le code est le nombre affiché |
| 5. Coffre | Droits et `sudo` | `sudo cat /srv/coffre/code-secret.txt` | Fichier de root, lisible par une règle sudo |
| 6. Balise | Services | `sudo systemctl start balise` puis `cat /run/balise/code.txt` | Publié par le service tant qu'il tourne |
| 7. Espion | Processus | `ps aux \| grep espion` | Dans la ligne de commande du processus |
| 8. Vitrine | Web en local | `curl http://localhost:8080` | Dans la page servie |

Pour voir les codes eux-mêmes : `sudo cat /var/lib/decouverte/secrets/codes`. Ce sont trois mots courants tirés au hasard : si un assemblage te déplaît, `sudo decouverte-admin reset` en tire d'autres.

## 8. En cas de problème

Voir `docs/depannage.md`. Les trois commandes à retenir :

```sh
sudo decouverte-admin verifier      # ce qui est en place, ce qui manque
sudo decouverte-admin etat          # où en est le stagiaire
sudo less /var/log/decouverte-bootstrap.log
```
