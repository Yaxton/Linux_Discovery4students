# CLAUDE.md

## Projet

Dépôt qui prépare en une commande une VM Linux pour la journée découverte d'un stagiaire de 3e. La spécification complète est dans `SPEC.md` : c'est la source de vérité, à lire en entier au début de chaque session. Ce fichier-ci ne contient que les règles de travail.

## Règle principale

Le jour J, personne ne pourra déboguer. Une fonctionnalité n'existe que si elle est verte sur la VM cible, depuis le snapshot propre, par la boucle de test automatique. Ne jamais écrire qu'un test passe sans l'avoir exécuté dans la session en cours, et reporter les sorties réelles dans `docs/rapport-tests.md`.

## Lab

- Tu tournes sur une VM de dev. La VM cible est une machine jetable installée depuis l'ISO de référence. Ses paramètres (adresse, compte, mode de remise à zéro) sont dans `CLAUDE.local.md`, non versionné.
- Les secrets du lab (token d'API Proxmox) sont dans `.env.lab`, non versionné. Seul `tools/lab-reset.sh` le lit. Ne jamais afficher son contenu, le copier sur la cible, ni le commiter.
- Périmètre autorisé : cette VM de dev et la VM cible. Sur Proxmox, uniquement le rollback et le démarrage de la VM cible via l'API. Aucune autre machine, aucun autre appel d'API.
- Si la remise à zéro est en mode manuel, demander à Mathieu de faire le rollback et attendre sa confirmation.
- N'installer sur la VM de dev que les outils nécessaires au projet (par exemple shellcheck, ansible-core, ansible-lint, xorriso) et les noter dans `docs/journal.md`.

## Boucle de travail

1. Lire `docs/journal.md` et `docs/rapport-tests.md` pour reprendre où le projet en est.
2. Travailler par lots, dans l'ordre des priorités de `SPEC.md` (P0, puis P1, puis P2).
3. Pour chaque lot : écrire, lancer `tests/run-all.sh` (cycle complet depuis le snapshot propre), corriger jusqu'au vert, commiter.
4. Ne pas commencer une priorité tant que la précédente n'est pas verte.
5. À la fin de P0 puis de P1 : s'arrêter et faire le point avec Mathieu.

## Conventions

- Bash : `set -Eeuo pipefail`, propre sous `shellcheck`, messages utilisateur en français.
- Ansible : `ansible-core` seul, modules `ansible.builtin` en nom complet, tâches idempotentes, délai d'attente sur le verrou apt, fichiers sudoers validés par `visudo`.
- Textes destinés au stagiaire : français simple, tutoiement, phrases courtes, pas de jargon non expliqué.
- Typographie de tous les textes et de la documentation : pas de tiret cadratin, pas de flèche Unicode (écrire `->`).
- Aucun secret, aucune adresse IP ni nom de machine du lab, aucune information d'entreprise dans le dépôt : il est public.
- Code tiers : dans `third_party/`, non modifié, avec licence et attribution.

## Git

- Commits petits et fréquents, message qui dit ce que le commit change.
- Ne jamais pousser vers le remote sans accord explicite de Mathieu.
- `.gitignore` contient au minimum `CLAUDE.local.md`, `.env.lab` et `dist/`.

## Quand s'arrêter et demander

- La spec est ambiguë, contradictoire ou irréalisable sur un point : expliquer le problème et proposer une solution, ne pas contourner en silence.
- Un test ne peut pas être automatisé de façon fiable : le dire et documenter le test manuel.
- Toute action hors du périmètre du lab.
- Trois échecs consécutifs sur le même problème : résumer ce qui a été tenté avant de continuer.
