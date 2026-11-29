# Dépannage du jour J

Les pannes probables, de la plus courante à la plus rare, avec une correction en une commande. Après chaque correction, **relance la même commande de bootstrap** : elle reprend là où il faut et ne casse rien. Derrière un proxy, la commande à relancer est celle de la section 3.

Le bootstrap dit lui-même ce qui ne va pas : aux contrôles du début et quand une étape échoue, la ligne `KO` est suivie d'une ligne `->` qui donne la correction. Derrière un proxy, une ligne `Cause probable :` peut s'y ajouter : voir la section 3. Dans le bilan final, une ligne `KO` nomme seulement ce qui manque : voir la section 9. Ce document reprend ces corrections et ajoute les cas où rien ne s'affiche.

Les corrections des sections 1, 2 et 4 à 6 ont été essayées sur la VM de test, panne provoquée exprès. Celles de la section 3 (proxy) l'ont été avec un proxy de lab, simple ou à mot de passe, la sortie directe de la VM étant coupée : pas avec un vrai proxy d'entreprise. Ce qui n'a pas été essayé est marqué « non essayé » à sa place. C'est le cas de tout ce qui est propre à VirtualBox : le lab n'en a pas.

## Avant tout

| Besoin | Commande |
|---|---|
| Relire le détail du dernier bootstrap | `sudo less /var/log/decouverte-bootstrap.log` |
| Savoir ce qui est en place et ce qui manque | `sudo decouverte-admin verifier` |
| Savoir où en est le stagiaire | `sudo decouverte-admin etat` |

## 1. La commande ne répond rien du tout

**Symptôme** : tu lances la commande, `sudo` demande ton mot de passe, puis plus rien. Pas même la première ligne du bootstrap, « Journée découverte Linux : préparation de la machine ».

**L'invite revient, sans aucun message.** `wget` n'a rien pu télécharger (pas de réseau, proxy, faute de frappe dans l'adresse), et l'option `-q` cache son message d'erreur. Relance sans le `q` pour lire l'erreur de `wget` :

```sh
wget -O- https://raw.githubusercontent.com/Yaxton/Linux_Discovery4students/v4/bootstrap.sh | sudo bash -s -- --prenom Alex
```

- « unable to resolve host address » ou « Connection timed out » : la VM ne sort pas. S'il y a un proxy sur ce réseau, section 3. Sinon, section 4.
- Un message qui parle de « Proxy » ou de « certificate » : section 3.

**L'invite ne revient pas.** Au bout de 30 secondes sans rien à l'écran : Ctrl+C. Le réseau ne répond pas à `wget`, souvent à cause d'un proxy : voir la section 3. N'attends pas davantage : `wget` n'a pas de délai de connexion et fait vingt essais avant d'abandonner.

## 2. Verrou dpkg : une mise à jour automatique tourne

**Symptôme** : à l'étape 2, le message « Verrou dpkg occupé, j'attends qu'il se libère ».

**Ce qui se passe** : au premier démarrage d'une Ubuntu fraîche, les mises à jour automatiques démarrent souvent toutes seules. Le bootstrap leur demande de s'arrêter proprement. **Il n'y a rien à faire.**

- Si elles n'installent rien (elles téléchargent, ou attendent un réseau qui ne répond pas, ce qui arrive derrière un proxy), le bootstrap les arrête lui-même en moins d'une minute. Il l'écrit : « La mise à jour automatique n'installe rien (elle télécharge, ou attend le réseau) : je l'arrête. »
- Si un paquet est en cours d'installation, il attend qu'il finisse, jusqu'à 10 minutes.

Les deux cas ont été provoqués sur la VM de test, le premier avec la vraie mise à jour automatique sur un réseau coupé.

**Si l'attente échoue** (bilan `KO` après 10 minutes) : arrête les services à la main, remets dpkg en état, puis relance le bootstrap.

```sh
sudo systemctl stop apt-daily.service apt-daily-upgrade.service packagekit.service; sudo dpkg --configure -a
```

En dernier recours, redémarre la VM et relance le bootstrap.

## 3. Proxy

Sans objet si le poste passe par le partage de connexion d'un téléphone. Sur un réseau d'entreprise, la VM ne sort souvent que par un proxy, et elle ne reprend pas celui de Windows : il faut le lui donner. Avec un proxy sans mot de passe, la commande du jour J devient ces deux lignes, tapées dans le même terminal :

```sh
export https_proxy=http://PROXY:PORT
wget -qO- https://raw.githubusercontent.com/Yaxton/Linux_Discovery4students/v4/bootstrap.sh | sudo bash -s -- --proxy http://PROXY:PORT --prenom Alex
```

- La première ligne donne le proxy à `wget`. La seconde le donne au bootstrap : `sudo` ne transmet pas les variables de proxy, l'option `--proxy` est nécessaire.
- `PROXY` est le nom du proxy ou son adresse IP. Toujours `http://`, jamais `https://`, même pour joindre un site en HTTPS. Sinon le bootstrap répond « Proxy refusé : attendu http://hote:port (http://, même pour du HTTPS). »
- Pour relancer le bootstrap, la seconde ligne suffit dans le même terminal. Dans un nouveau terminal, retape les deux.
- Jamais de mot de passe dans ces deux lignes : voir « Proxy avec mot de passe », plus bas.
- Le proxy ne sert que pendant le bootstrap : rien n'est écrit dans la configuration de la machine.

Essayé avec un proxy de lab, la sortie directe étant coupée : bilan vert, les paquets passent par le proxy.

### Reconnaître ce cas

- **Rien ne s'affiche après ton mot de passe.** L'invite revient vide, ou ne revient pas (Ctrl+C au bout de 30 secondes). Sur un réseau où seul le proxy sort, `wget` ne télécharge pas le script : le bootstrap ne démarre même pas.
- **« Miroir apt injoignable » ou « Dépôt git injoignable ».** Le script a été téléchargé, mais le bootstrap n'a pas reçu le proxy (donné à `wget` et pas à `--proxy`), ou le proxy refuse.

Sans le `q` de `-qO-`, `wget` dit pourquoi, en anglais :

| Message de `wget` | Ce que ça veut dire |
|---|---|
| « unable to resolve host address » ou « Connection timed out » | Rien ne sort en direct : donne le proxy. Si le nom cité est celui du proxy, la VM ne sait pas le résoudre : donne son adresse IP à la place du nom |
| « Proxy tunneling failed: Proxy Authentication Required » | Le proxy demande un identifiant : « Proxy avec mot de passe », plus bas. Même message alors que tu donnes le bon mot de passe dans le shell root : « Le proxy n'accepte que la session Windows », plus bas |
| « Proxy tunneling failed: Forbidden » | Le proxy interdit cette adresse |
| « The certificate of ... is not trusted » | Le proxy déchiffre le HTTPS : plus bas |

Ces messages ont été relevés avec un proxy d'essai. Un vrai proxy peut écrire une autre phrase.

Vérifie d'abord que le poste lui-même a Internet, en ouvrant un site dans son navigateur : sans cela, rien ne sort de la VM, proxy ou pas.

### Ce que le bootstrap affiche

Dès qu'il connaît un proxy, il l'écrit dans ses premières lignes, sans jamais montrer l'identifiant :

```text
Proxy : http://PROXY:PORT (option --proxy)
```

- Cette ligne manque : le bootstrap n'a pas reçu de proxy. Vérifie `--proxy` dans la seconde ligne.
- L'adresse affichée n'est pas la bonne : corrige-la et relance.
- Sans proxy sur un réseau qui ne répond pas, le bootstrap ne reste pas muet : sur le lab, son refus est arrivé en moins d'une minute.

### Les lignes « Cause probable »

Quand un contrôle du réseau échoue, une ligne `Cause probable :` peut suivre le `KO` et sa ligne `->`. Il y a quatre textes. Les quatre refus ont été provoqués exprès avec le proxy de lab.

**« le proxy demande un identifiant, ou refuse celui qui est donné. »**

- Tu n'as pas donné d'identifiant : le proxy en veut un. Voir « Proxy avec mot de passe ».
- Tu en as donné un : cherche la faute de frappe, ou un caractère spécial non encodé.
- L'identifiant est bon et le refus reste : voir « Le proxy n'accepte que la session Windows ».

**« le proxy interdit cette adresse. »**

Le proxy répond, mais il refuse le miroir d'Ubuntu ou GitHub. Aucune commande de la VM ne corrige cela : demande au service informatique d'ouvrir les quatre adresses de « Avant vendredi : les questions à poser », plus bas.

**« le proxy déchiffre le HTTPS et son certificat n'est pas connu de cette machine (docs/depannage.md, section 3). »**

Voir « Le proxy déchiffre le HTTPS », plus bas.

**« le proxy lui-même ne répond pas : vérifie son adresse et son port. »**

- Le plus souvent : une faute de frappe dans l'adresse ou dans le port.
- L'adresse est juste et le proxy est écrit par son nom : la VM ne sait peut-être pas résoudre ce nom. Donne son adresse IP.

**Pas de ligne « Cause probable »** : le bootstrap n'a pas reconnu la cause. La réponse de `wget` est à la fin du journal : `sudo tail -n 30 /var/log/decouverte-bootstrap.log`.

### Proxy avec mot de passe

**Ne mets jamais le mot de passe après `--proxy`.** `sudo` recopie la commande entière dans le journal du système, et le stagiaire peut lire ce journal (vérifié sur la VM de test). Passe par un shell root, cinq lignes. Si le mot de passe contient `@`, `#`, `/`, `?`, `%` ou une espace, lis d'abord « Caractères spéciaux », sous le bloc : il s'encode avant la ligne `export`.

```sh
sudo -i
unset HISTFILE
export https_proxy='http://UTILISATEUR:MOTDEPASSE@PROXY:PORT'
wget -qO- https://raw.githubusercontent.com/Yaxton/Linux_Discovery4students/v4/bootstrap.sh | bash -s -- --prenom Alex
exit
```

- `sudo -i` ouvre un shell root, avec ton mot de passe à toi.
- `unset HISTFILE` : ce shell n'enregistre pas ce que tu tapes (d'après le manuel de bash, non essayé).
- Un seul `export` suffit : sans `--proxy`, le bootstrap reprend le proxy de l'environnement de root, pour `wget`, `apt` et `git`.
- La commande `wget` se tape ici **sans `sudo` et sans `--proxy`** : tu es déjà root.
- Si rien ne s'affiche et que l'invite revient : `wget` n'a pas pu télécharger le script. Retape la ligne `wget` sans le `q` de `-qO-` et cherche son message dans le tableau de « Reconnaître ce cas ». « Error parsing proxy URL », ou un nom de machine qui contient un morceau du mot de passe : un caractère spécial n'est pas encodé. Devant une adresse mal écrite, `wget` la recopie à l'écran, mot de passe compris : fais-le sans personne derrière toi, et ferme la fenêtre ensuite.
- Le bootstrap refuse d'entrée un mot de passe qui contient un `@` non encodé : « un @ dans le mot de passe s'écrit %40 ».
- `exit` ferme le shell root : il emporte le mot de passe. Lis le bilan, puis ferme la fenêtre du terminal : la ligne `export` y est encore lisible.
- Pour relancer le bootstrap : refais les cinq lignes.

Le bootstrap affiche alors `Proxy : http://PROXY:PORT (variable https_proxy, identifiant non affiché)`.

**Caractères spéciaux.** `@`, `#`, `/`, `?`, `%` et l'espace cassent l'adresse. Encode d'abord le mot de passe, dans le shell root, avant la ligne `export` :

```sh
python3 -c "import urllib.parse; print(urllib.parse.quote(input(), safe=''))"
```

Tape le mot de passe, puis Entrée : la ligne affichée est le mot de passe encodé, à mettre dans l'adresse. Par exemple `@` devient `%40`, `#` devient `%23`, `/` devient `%2F`, `?` devient `%3F`, `%` devient `%25`, l'espace devient `%20`. Même règle pour le nom d'utilisateur (non essayé).

**Apostrophes.** Mets toujours l'adresse entre apostrophes, comme ci-dessus : sans elles, le terminal interprète `!`, `$`, `&` et `#`.

Essayé avec un proxy de lab à mot de passe simple (méthode « Basic ») : bilan vert, et le mot de passe n'est ni dans ce que le bootstrap affiche, ni dans son journal, ni dans ce que le stagiaire peut lire. Les commandes étaient envoyées au shell root par un script : la frappe au clavier et l'historique du shell ne sont pas essayés. L'encodage a été vérifié sur la machine de développement, avec `wget`, `apt` et `git`.

### Le proxy déchiffre le HTTPS

Signes : la ligne « Cause probable » qui parle du certificat, ou le message « The certificate of ... is not trusted » de `wget`. Les paquets d'Ubuntu, en HTTP, passent. GitHub, en HTTPS, est refusé.

Le remède est d'installer dans la VM le certificat de l'autorité de l'entreprise. **Non essayé sur la VM de test.** Et rien n'est prévu pour faire entrer ce fichier dans la VM : vois-le la veille avec le service informatique.

Une fois le fichier dans la VM, au format PEM et avec l'extension `.crt` :

```sh
sudo cp entreprise.crt /usr/local/share/ca-certificates/
sudo update-ca-certificates
```

Relance ensuite les commandes du proxy.

Piège : un certificat exporté depuis Windows est d'habitude au format DER. Renommé en `.crt`, il est accepté sans erreur et ne sert à rien. Convertis-le d'abord :

```sh
openssl x509 -inform der -in entreprise.cer -out entreprise.crt
```

Sans certificat, il n'y a pas de chemin en ligne. Il reste la VM préparée ailleurs : `docs/jour-J.md`, section 9.

### Le proxy n'accepte que la session Windows

Ce sont les méthodes NTLM et Kerberos. `wget` et `apt` ne savent donner au proxy qu'un nom et un mot de passe simples : ils sont refusés quel que soit le mot de passe. Le script lui-même ne se télécharge pas : rien ne s'affiche, le bootstrap ne démarre pas et n'écrit donc aucune ligne « Cause probable ». Signe : dans le shell root, avec le bon mot de passe, `wget` sans le `q` répond encore « Proxy tunneling failed: Proxy Authentication Required » (relevé sur la machine de développement, avec un proxy d'essai).

Il n'y a pas de chemin en ligne, et aucune commande de la VM n'y change rien. Il reste la VM préparée ailleurs : `docs/jour-J.md`, section 9. Non essayé avec un vrai proxy de ce type.

Un proxy qui propose à la fois la session Windows et le mot de passe simple n'est pas dans ce cas : le proxy de lab annonçait les deux, et les commandes de « Proxy avec mot de passe » sont passées.

### Le proxy de Windows est noté `localhost` ou `127.0.0.1`

C'est un relais installé sur le poste. Sous VirtualBox, la VM ne le joint pas sans un réglage. VM éteinte, dans une invite de commandes Windows :

```text
"C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" modifyvm "NOM_DE_LA_VM" --nat-localhostreachable1 on
```

Donne ensuite à la VM l'adresse `http://10.0.2.2:PORT`. Le dossier de VirtualBox peut être ailleurs sur le poste. Non essayé.

### Avant vendredi : les questions à poser

Ces questions ne servent que si le poste passe par le réseau de l'entreprise, et non par le partage de connexion d'un téléphone. La VM ne reprend pas le proxy de Windows : il faut le lui donner à la main, et la suite dépend de quatre réponses. Pose-les au service informatique avant vendredi.

**a. Y a-t-il un proxy ? Quelle adresse, quel port ?**

- Il te le faut sous la forme `http://nom:port`. À demander, ou à lire dans Windows : Paramètres, Réseau et Internet, Proxy.
- Note aussi son adresse IP (sous Windows : `nslookup NOM_DU_PROXY`) : la VM peut ne pas savoir résoudre son nom.
- Si Windows n'indique qu'un script de configuration, demande l'adresse réelle : la VM ne sait pas lire ce script.
- Si Windows indique `localhost` ou `127.0.0.1` : voir le dernier cas de cette section.

**b. Le proxy demande-t-il un identifiant, et de quel type ?**

- Aucun identifiant.
- Un nom et un mot de passe simples (méthode « Basic »).
- La session Windows seule (méthodes NTLM ou Kerberos).

**c. Le proxy déchiffre-t-il le HTTPS ?**

- Dans le navigateur du poste, ouvre `https://github.com` et lis qui a émis le certificat du site (en général par un clic sur le cadenas : geste donné de mémoire).
- Si l'émetteur est l'entreprise, la réponse est oui. Demande alors son certificat au format PEM, et un moyen de faire entrer ce fichier dans la VM.

**d. Ces quatre adresses s'ouvrent-elles dans le navigateur du poste ?**

```text
http://archive.ubuntu.com/ubuntu/dists/resolute/InRelease
http://security.ubuntu.com/ubuntu/dists/resolute-security/InRelease
https://github.com/Yaxton/Linux_Discovery4students
https://raw.githubusercontent.com/Yaxton/Linux_Discovery4students/v4/bootstrap.sh
```

- Une adresse refusée ferme le chemin en ligne.
- Quatre adresses ouvertes ne garantissent rien : le navigateur peut s'identifier avec la session Windows, ce que la VM ne sait pas faire.

**Ce que chaque réponse implique pour vendredi**

| Réponse | Vendredi |
|---|---|
| Pas de proxy | La commande de `docs/jour-J.md`, section 4, telle quelle |
| Proxy sans identifiant | Installation sans réseau, puis les deux lignes du début de cette section |
| Proxy avec mot de passe simple | Pareil, mais le mot de passe se donne dans un shell root : « Proxy avec mot de passe », plus haut. Jamais après `--proxy` |
| Proxy qui déchiffre le HTTPS | En plus, le certificat de l'entreprise à installer dans la VM : « Le proxy déchiffre le HTTPS », plus haut. Non essayé, et rien n'est prévu pour faire entrer ce fichier dans la VM : prépare aussi la VM de `docs/jour-J.md`, section 9 |
| Session Windows seule, ou une adresse refusée | Pas de chemin en ligne : `wget` et `apt` ne passent pas, et aucune commande de la VM n'y change rien. Il reste la VM préparée ailleurs (`docs/jour-J.md`, section 9), à préparer la veille |
| Pas de réponse avant vendredi | Passe par le partage de connexion d'un téléphone. À défaut, prépare la veille la VM de `docs/jour-J.md`, section 9 |

## 4. Pas de réseau, ou pas de DNS

**Symptôme** : « Miroir apt injoignable ».

**S'il y a un proxy sur ce réseau**, les deux tests du diagnostic peuvent échouer alors que tout va bien : va d'abord à la section 3. Derrière un proxy, n'impose pas de DNS public : le nom du proxy ne se résoudrait plus.

**Sous VirtualBox en NAT** (non essayé), tape d'abord :

```sh
ip -4 -brief addr
```

- Une adresse `10.0.2.15` prouve que la carte de la VM est branchée.
- Pas d'adresse `10.0.2.15` : la carte de la VM n'a pas de réseau. Dans VirtualBox, vérifie que la carte est en « NAT » et que son câble est branché (« Configuration », « Réseau », « Avancé » : libellés à vérifier sur place).
- Elle est là et `ping` ou `getent` échouent : vérifie que le poste Windows a lui-même Internet, en ouvrant un site dans son navigateur. S'il l'a, le réseau de l'entreprise bloque la sortie directe de la VM : passe par le proxy (section 3). Ne force pas un DNS public, il serait bloqué lui aussi.
- Avec un proxy, la VM n'a besoin de résoudre que le nom du proxy. S'il ne se résout pas, donne son adresse IP.
- Le poste Windows résout les noms et pas la VM : VM éteinte, dans une invite de commandes Windows, tape la ligne ci-dessous.

```text
"C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" modifyvm "NOM_DE_LA_VM" --natdnshostresolver1 on
```

**Diagnostic** : la première commande teste le réseau sans DNS, la seconde teste le DNS.

```sh
ping -c 2 1.1.1.1
getent hosts archive.ubuntu.com
```

- Le `ping` échoue : la VM n'a pas de réseau. Vérifie d'abord que le poste lui-même a Internet (partage de connexion actif, un site s'ouvre dans son navigateur), puis dans l'hyperviseur que la carte est en NAT et que son câble virtuel est branché, puis `sudo systemctl restart NetworkManager`.
- Le `ping` passe mais pas `getent` : le DNS ne répond pas. Impose un DNS public le temps de la journée, sauf derrière un proxy :

```sh
sudo resolvectl dns "$(ip -o route get 1.1.1.1 | sed -n 's/.* dev \([^ ]*\).*/\1/p')" 9.9.9.9 1.1.1.1
```

Pour annuler ce réglage : redémarre la VM (il n'est pas enregistré).

## 5. Horloge fausse

**Symptôme** : « Horloge système fausse » ou « Horloge décalée de N h par rapport au miroir apt ». Une VM restaurée ou mise en pause garde souvent une heure ancienne, et apt refuse alors les index des paquets.

Autre forme : un échec à l'étape 3 (« Index des paquets ») après une veille du poste, une pause ou un retour à un instantané. Les dernières lignes du journal contiennent alors « is not valid yet ».

**Correction** : relance le service de temps. Il remet la machine à l'heure en moins de 30 secondes.

```sh
sudo systemctl restart chrony
```

`sudo timedatectl set-ntp true` ne suffit pas : le service tourne déjà et ne rattrape pas un grand écart tout seul.

**Sans accès à un serveur de temps** (pas de réseau, ou un proxy : il ne relaie pas l'heure), cette commande ne corrige rien. Sur le réseau d'une entreprise, les serveurs de temps peuvent être injoignables. Règle alors l'heure à la main :

```sh
sudo date -s '2026-12-04 09:00'
```

**Sous VirtualBox** (non essayé), autre remède : éteins complètement la VM (`sudo poweroff`), puis démarre-la. C'est au démarrage à froid qu'elle relit l'heure du poste : un simple redémarrage ne le garantit pas.

## 6. Clavier en QWERTY

**Symptôme** : les lettres A et Q sont inversées, ou le bootstrap affiche « Clavier : disposition 'us' au lieu de 'fr' (AZERTY) ».

**Attention à ton mot de passe.** Tu l'as choisi pendant l'installation, avec ce clavier en QWERTY. Une fois le clavier corrigé, les mêmes touches ne donneront plus les mêmes caractères (chiffres, ponctuation, lettres A, Q, Z, W et M) : `sudo` et l'écran de connexion le refuseraient. Il faut donc le choisir de nouveau.

**Avant le bootstrap, dans ton terminal**, trois commandes, dans cet ordre :

```sh
sudo true
setxkbmap fr
sudo passwd TON_COMPTE
```

- `sudo true` demande ton mot de passe : tape-le comme à l'ouverture de session. `sudo` ne le redemandera plus pendant un quart d'heure.
- `setxkbmap fr` règle le clavier du terminal ouvert. Tant que le clavier est en QWERTY, elle se tape avec ces touches d'un clavier AZERTY : `setxkb,qp fr`.
- `sudo passwd TON_COMPTE` te fait choisir un nouveau mot de passe. Prends-en un provisoire, en lettres minuscules, sans a, q, z, w ni m : par exemple `bonjourlinux`. Il se tape de la même façon avec les deux claviers. Il marche donc aussi sur l'écran de connexion, qui reste en QWERTY jusqu'à la commande ci-dessous, même après un redémarrage.

Lance ensuite la commande de bootstrap.

**Après le bootstrap, pour toutes les sessions** (écran de connexion et session du stagiaire compris) :

```sh
sudo decouverte-admin clavier
```

L'effet est immédiat, sans redémarrer. La commande te fait ensuite choisir de nouveau ton mot de passe : redonne le même, ou celui que tu veux, le clavier est maintenant le bon partout. Ne laisse pas la main au stagiaire avant cette commande : sa session serait en QWERTY.

Si tu as lancé le bootstrap sans passer par les trois commandes du début, tape quand même `sudo decouverte-admin clavier` à la fin, et choisis bien ton nouveau mot de passe quand elle le demande : sans cela, l'ancien ne se taperait plus.

`sudo localectl set-x11-keymap fr` ne marche pas sur ce système : il n'agit pas sur l'écran.

## 7. Système non prévu

**Symptôme** : « Système non prévu : ... (attendu : ubuntu 26.04 amd64) ».

**Cause** : la VM n'a pas été installée depuis l'ISO de référence. Le dépôt n'est testé que pour elle.

**Correction** : réinstaller la VM depuis l'ISO de référence du README. Il n'y a pas de contournement.

## 8. Espace disque insuffisant

**Symptôme** : « Espace disque libre insuffisant ».

**Correction** : libère le cache des paquets, ou agrandis le disque de la VM (25 Go conseillés).

```sh
sudo apt-get clean
```

## 9. Bilan rouge sur un composant

**Symptôme** : `BILAN : KO`, avec une ou plusieurs lignes `KO` dans le bilan.

**Correction** : relance la même commande de bootstrap. Elle remet en place ce qui manque sans toucher aux codes ni à la progression. Si la même ligne reste `KO`, le détail est dans le journal :

```sh
sudo tail -n 60 /var/log/decouverte-bootstrap.log
```

## 10. Pendant la journée

Les commandes qui commencent par `sudo` se tapent sous ton compte. Depuis le terminal du stagiaire, sans fermer sa session : `su - TON_COMPTE`, la commande, puis `exit`. Si ce terminal est dans GameShell (invite `[mission N] $`), ouvre-en un autre avec Ctrl+Alt+T : dans le jeu, `su` et `sudo` répondent « command not found », et `exit` fermerait sa partie.

| Problème | Commande |
|---|---|
| Le stagiaire a perdu son mot de passe | `sudo passwd stagiaire` |
| Le stagiaire veut recommencer la chasse aux codes | `sudo decouverte-admin reset` |
| Le stagiaire veut recommencer GameShell | dans sa session : `gameshell --recommencer` |
| Une mission ne marche plus (fichier effacé, service arrêté) | relancer le bootstrap (derrière un proxy : avec les commandes de la section 3, il faut le réseau), puis `sudo decouverte-admin verifier` |
| La session graphique rame | dans sa session : `xfconf-query -c xfwm4 -p /general/use_compositing -s false` |

Pour la deuxième partie, le serveur web :

| Problème | Commande |
|---|---|
| Son site ne répond plus ou affiche une erreur, et il ne s'en sort pas | `sudo decouverte-admin reparer` : le site revient, le texte de sa page est gardé |
| `reparer` répond `KO  Le site n'est pas revenu à son état normal` | la configuration de nginx a peut-être été modifiée (une fois promu, il a `sudo`). Relance la commande du bootstrap (il faut le réseau) : elle remet en place la configuration du site, sans toucher à sa page. Elle ne démarre pas le serveur : tape ensuite de nouveau `sudo decouverte-admin reparer`. La remise de la configuration par le bootstrap est essayée, pas cette suite complète |
| `incident 1` ou `incident 2` répond `KO  Incident ... non lancé` | le site ne répond pas comme il faut. S'il n'a pas encore démarré son serveur (étapes 1 et 2 de sa fiche), ou s'il travaille encore sur le ticket d'avant : ce n'est pas une panne, laisse-le finir, puis relance l'incident. Sinon : `sudo decouverte-admin reparer`, puis relance l'incident |
| `sudo` lui répond en anglais « I'm sorry stagiaire. I'm afraid I can't do that » | il n'a pas, ou plus, le grade d'administrateur : `sudo decouverte-admin promouvoir` |
| Le navigateur ne s'ouvre pas, sa fenêtre reste vide, ou une fenêtre demande de choisir un navigateur (ferme-la sans rien choisir) | la fiche se suit sans lui : `curl http://localhost` affiche la même page |
| Dans le navigateur, l'adresse tapée se déforme (lettres en trop), ou une page de recherche s'ouvre | le navigateur léger complète ce qu'on tape et se mélange quand on tape vite. Effacer la barre d'adresse et retaper `http://localhost` lentement, lettre après lettre. À défaut, `curl http://localhost` dans le terminal affiche la même page |
| Le bilan du bootstrap dit « paquets optionnels non installés : epiphany-browser » | le navigateur n'a pas pu être installé. Sans gravité : `curl`, comme ci-dessus |
| Où en est son site ? | `sudo decouverte-admin etat`, dernière ligne : serveur démarré ou arrêté, et le code que répond `http://localhost` (200 quand tout va bien) |
