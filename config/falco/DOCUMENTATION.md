# Documentation des Règles Falco TAAF

Ces fichiers YAML définissent des règles et macros Falco personnalisées pour surveiller l'environnement TAAF, incluant Nextcloud, le système hôte et PostgreSQL. Elles détectent des activités suspectes comme les shells interactifs, modifications de fichiers sensibles et escalades de privilèges, tout en filtrant les actions légitimes.

## Aperçu Général

Les règles ciblent trois domaines principaux : le conteneur Nextcloud (`taaf-nextcloud`), le système hôte et le conteneur PostgreSQL (`taaf-postgres`). Des macros réutilisables dans `taaf-system-rules.yaml` simplifient les conditions communes, comme les processus de confiance ou les accès à fichiers sensibles.

Elles utilisent des priorités (CRITICAL, WARNING, INFO) et tags pour catégoriser les alertes, avec des outputs formatés pour une analyse rapide.

## Macros Système

Les macros dans `taaf-system-rules.yaml` sont réutilisées pour définir des patterns standards.

- `spawnedprocess` : Détecte les exécutions de processus (`evt.type in execve, execveat`)
- `openread` : Ouvertures en lecture de fichiers (`evt.type in open, openat, openat2` et `fd.typechar=f`)
- `trustedsystemprocesses` : Processus légitimes comme `systemd`, `cron`, `sshd`, `postgres`, `wazuh-agents`
- `interactiveshell` : Shells interactifs (`sh`, `bash`, `dash`, `zsh`)
- `containeraccess` : Accès depuis un conteneur (`container.id != host`)
- `highlysensitivefiles` : Fichiers critiques (`/etc/shadow`, `/etc/sudoers`)
- `noisysensitivefiles` : Fichiers sensibles bruyants (`/etc/passwd`)

## Règles Nextcloud

Le fichier `taaf-nextcloud-rules.yaml` monitore les opérations de fichiers, exécutions et configurations dans le conteneur `taafnextcloud`.

| Règle | Description | Priorité | Tags Principaux | Condition Clé |
|-------|-------------|----------|-----------------|---------------|
| Nextcloud Folder Creation | Création de dossiers dans `/var/www/html/data/admin.cloud.afi/files` | WARNING | nextcloud, folder, creation | mkdir/mkdirat sur chemin spécifique |
| Nextcloud Folder Deletion | Suppression de dossiers | WARNING | nextcloud, folder, deletion | rmdir/unlinkat sur chemin spécifique |
| Nextcloud Web Folder Deletion | Suppression via interface web (trashbin) | INFO | nextcloud, folder, web | rename vers trashbin |
| Nextcloud Config Modification | Modification suspecte de `config.php` (non par php-fpm/occ/cron) | CRITICAL | nextcloud, config, security | open_write sur `/var/www/html/config/config.php` |
| Shell Interactive in Nextcloud | Shell interactif (`tty != 0`) | CRITICAL | nextcloud, shell, intrusion | execve sh/bash avec tty |
| Suspicious Command in Nextcloud | Commandes non légitimes (exclut php-fpm, cron, outils standards) | CRITICAL | nextcloud, commandexecution | execve hors liste blanche |
| Nextcloud Suspicious PHP File Creation | Création `.php` suspect dans data/config | CRITICAL | nextcloud, webshell, php | open_write `.php` hors appdata |
| Nextcloud Sensitive File Access | Accès `/etc/passwd`, `/etc/shadow`, etc. | CRITICAL | nextcloud, sensitivefile | open sur fichiers root/sensibles |

**Règles INFO légitimes** : healthchecks, Wazuh, modifications config par processus approuvés.

## Règles Système Hôte

`taaf-system-rules.yaml` protège l'hôte contre les accès conteneurisés et escalades.

| Règle | Description | Priorité | Tags Principaux | Condition Clé |
|-------|-------------|----------|-----------------|---------------|
| Privilege Escalation Attempt | `sudo`/`su` ou shell root | CRITICAL | privilegeescalation | spawnedprocess avec sudo/su/root |
| Container Sensitive File Access | Accès shadow/sudoers depuis conteneur | CRITICAL | container, sensitive | openread + containeraccess + highlysensitivefiles |
| Host Sensitive File Access Untrusted | Accès sensibles par processus non trusted | WARNING | host, sensitive | openread + highlysensitivefiles hors trusted |
| Noisy Sensitive File Access | Accès `/etc/passwd` (surveillance légère) | INFO | fileaccess, noisy | openread `/etc/passwd` |

## Règles PostgreSQL

`taaf-postgres-rules.yaml` surveille le conteneur `taafpostgres`.

- **Shell in PostgreSQL Container** : Shell interactif (`tty != 0`), priorité CRITICAL, tags `database, shell, intrusion`
- **PostgreSQL Config Access** : Lecture de `postgresql.conf`, priorité CRITICAL, tags `database, config`

## Déploiement et Utilisation

1. Chargez via `falco -r taaf-rules/` ou importez dans `falco.yaml`
2. Testez avec simulations (marqueurs `incident.log` dans Nextcloud)
3. Ajustez exclusions pour réduire le bruit selon votre environnement
4. Surveillez les outputs formatés TAAF-XXX pour corrélation SIEM

## Fichiers Inclus

- `taaf-nextcloud-rules.yaml` (19 règles)
- `taaf-system-rules.yaml` (7 macros + 4 règles) 
- `taaf-postgres-rules.yaml` (2 règles)

**Total : 28 règles + 7 macros pour couverture complète TAAF**
