# Dépannage du jour J

Les pannes probables, de la plus courante à la plus rare, avec une correction en une commande. Après chaque correction, **relance la même commande de bootstrap** : elle reprend là où il faut et ne casse rien.

Le bootstrap dit lui-même ce qui ne va pas : aux contrôles du début et quand une étape échoue, la ligne `KO` est suivie d'une ligne `->` qui donne la correction. Dans le bilan final, une ligne `KO` nomme seulement ce qui manque : voir la section 9. Ce document reprend ces corrections et ajoute les cas où rien ne s'affiche.

Les corrections des sections 1, 2 et 4 à 6 ont été essayées sur la VM de test, panne provoquée exprès. Celle de la section 3 (proxy) ne l'a pas encore été : le lab n'a pas de proxy.

## Avant tout

| Besoin | Commande |
|---|---|
| Relire le détail du dernier bootstrap | `sudo less /var/log/decouverte-bootstrap.log` |
| Savoir ce qui est en place et ce qui manque | `sudo decouverte-admin verifier` |
| Savoir où en est le stagiaire | `sudo decouverte-admin etat` |

## 1. La commande ne répond rien du tout

**Symptôme** : tu lances la commande, `sudo` demande ton mot de passe, puis l'invite revient sans aucun message.

**Cause** : `wget` n'a rien pu télécharger (pas de réseau, proxy, faute de frappe dans l'adresse), et l'option `-q` cache son message d'erreur.

**Correction** : relance sans le `q` pour lire l'erreur de `wget`.

```sh
wget -O- https://raw.githubusercontent.com/Yaxton/Linux_Discovery4students/main/bootstrap.sh | sudo bash -s -- --prenom Alex
```

## 2. Verrou dpkg : une mise à jour automatique tourne

**Symptôme** : à l'étape 2, le message « Verrou dpkg occupé, j'attends qu'il se libère ».

**Ce qui se passe** : au premier démarrage d'une Ubuntu fraîche, les mises à jour automatiques démarrent souvent toutes seules. Le bootstrap leur demande de s'arrêter proprement et attend jusqu'à 10 minutes. **Il n'y a rien à faire.**

**Si l'attente échoue** (bilan `KO` après 10 minutes) : arrête les services à la main, remets dpkg en état, puis relance le bootstrap.

```sh
sudo systemctl stop apt-daily.service apt-daily-upgrade.service packagekit.service; sudo dpkg --configure -a
```

En dernier recours, redémarre la VM et relance le bootstrap.

## 3. Proxy

**Symptôme** : « Miroir apt injoignable » ou « Dépôt git injoignable », alors que le réseau de l'entreprise passe par un proxy.

**Correction** : donne le proxy à `wget` et au bootstrap. `sudo` ne transmet pas les variables de proxy : l'option `--proxy` est nécessaire.

```sh
https_proxy=http://PROXY:PORT wget -qO- https://raw.githubusercontent.com/Yaxton/Linux_Discovery4students/main/bootstrap.sh | sudo bash -s -- --proxy http://PROXY:PORT --prenom Alex
```

Le proxy ne sert que pendant le bootstrap : rien n'est écrit dans la configuration de la machine.

## 4. Pas de réseau, ou pas de DNS

**Symptôme** : « Miroir apt injoignable ».

**Diagnostic** : la première commande teste le réseau sans DNS, la seconde teste le DNS.

```sh
ping -c 2 1.1.1.1
getent hosts archive.ubuntu.com
```

- Le `ping` échoue : la VM n'a pas de réseau. Vérifie dans l'hyperviseur que la carte est en NAT et que son câble virtuel est branché, puis `sudo systemctl restart NetworkManager`.
- Le `ping` passe mais pas `getent` : le DNS ne répond pas. Impose un DNS public le temps de la journée :

```sh
sudo resolvectl dns "$(ip -o route get 1.1.1.1 | sed -n 's/.* dev \([^ ]*\).*/\1/p')" 9.9.9.9 1.1.1.1
```

## 5. Horloge fausse

**Symptôme** : « Horloge système fausse » ou « Horloge décalée de N h par rapport au miroir apt ». Une VM restaurée ou mise en pause garde souvent une heure ancienne, et apt refuse alors les index des paquets.

**Correction** : relance le service de temps. Il remet la machine à l'heure en moins de 30 secondes.

```sh
sudo systemctl restart chrony
```

`sudo timedatectl set-ntp true` ne suffit pas : le service tourne déjà et ne rattrape pas un grand écart tout seul.

Sans accès à un serveur de temps, règle l'heure à la main : `sudo date -s '2026-12-04 09:00'`.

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
| Une mission ne marche plus (fichier effacé, service arrêté) | relancer le bootstrap, puis `sudo decouverte-admin verifier` |
| La session graphique rame | dans sa session : `xfconf-query -c xfwm4 -p /general/use_compositing -s false` |
