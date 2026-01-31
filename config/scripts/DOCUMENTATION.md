# Documentation des Scripts TAAF

Ces scripts shell automatisent la configuration initiale du serveur TAAF, l'installation des outils de développement et les simulations d'incidents pour tester les règles Falco. Ils sont conçus pour un environnement Debian/Ubuntu avec fuseau Indian/Reunion (Réunion).

## Aperçu Général

- **setup_initial_server.sh** : Configuration root complète (utilisateur, SSH, hardening, timezone).
- **tools-install.sh** : Installation Git, Tree, Docker (Engine + Compose).
- **taaf_simulation.sh** : Simulation d'attaque TAAF-2025-001 sur conteneur Nextcloud pour valider Falco.

Tous les scripts vérifient les privilèges root et gèrent les erreurs. Exécutez avec `sudo bash nom_script.sh`.

## Script 1: setup_initial_server.sh

Configure le serveur de base pour déploiement TAAF (5799 caractères).

**Étapes Principales :**

1. **Vérification root** : Exit si non root.
2. **Utilisateur local** : Crée utilisateur (ex: `tech-taaf`), ajoute aux groupes `users/admin`, sudo NOPASSWD.
3. **Clés SSH** : Génère ed25519 sans passphrase, ajoute à `authorized_keys`.
4. **Mise à jour paquets** : `apt update && upgrade`.
5. **Timezone** : Indian/Reunion.
6. **Hardening SSH** :
   - `PermitRootLogin no`
   - `PasswordAuthentication no`
   - `KbdInteractiveAuthentication no`
   - `AllowTcpForwarding no`
   - `AllowUsers <username>`
7. **Redémarrage SSH** et instructions connexion.

**Sortie Exemple :**
INFORMATIONS IMPORTANTES - CONFIGURATION SSH
Cl privée : /home/tech-taaf/.ssh/id_ed25519
ssh hostname (User: tech-taaf)


**Prérequis :** Accès root initial. Sauvegardez la clé privée immédiatement !

## Script 2: tools-install.sh

Installe les outils essentiels pour développement/conteneurs (1751 caractères).

**Paquets Installés :**

| Outil | Version Vérifiée | Utilité |
|-------|------------------|---------|
| Git | `git --version` | Gestion code |
| Tree | `tree --version` | Visualisation arborescences |
| Docker CE | `docker --version` | Conteneurs TAAF (Nextcloud, Postgres) |
| Docker Compose | Inclus via plugin | Orchestration |

**Étapes :**
1. Mise à jour paquets.
2. Suppression anciennes versions Docker.
3. Ajout repo GPG/APT officiel Docker.
4. Installation `docker-ce`, `containerd.io`, `docker-compose-plugin`.
5. Vérifications finales.

**Commande :** `sudo bash tools-install.sh`

## Script 3: taaf_simulation.sh

Simule un incident TAAF-2025-001 pour tester règles Falco (2856 caractères).

**Phases de l'Attaque (20s) :**

| Tâche | Description | Falco Déclenché | Marqueur |
|-------|-------------|-----------------|----------|
| 1. Reconnaissance | `whoami` dans Nextcloud | Suspicious Command | TAPE 1 |
| 2. Reconnaissance Système | `cat /etc/passwd \| head -5` | Sensitive File Access | TAPE 2 |
| 3. Persistance Config | `touch /var/www/html/config/malicious.php` | Suspicious PHP Creation | TAPE 3 |
| 4. Webshell Data | Écriture `shell.php` avec `<?php system($_GET['cmd']); ?>` | Suspicious PHP Creation | TAPE 4 |
| 5. Nettoyage | Suppression fichiers | Folder/File Deletion | TAPE 5 |

**Déclenchement :**
docker exec taaf_nextcloud bash -c "echo 'SIMULATION TAAF-2025-001 DÉBUT' > /tmp/incident.log"
logger -p local0.crit "SIMULATION TAAF-2025-001"

**Rapport Final :**
ID: TAAF-2025-001 | Durée: 20s
Wazuh: rule.groups=taafincident (période STARTTIME à ENDTIME)

**Intégration Falco :** Les marqueurs et actions déclenchent règles CRITICAL (shell, PHP suspect, accès sensibles).
