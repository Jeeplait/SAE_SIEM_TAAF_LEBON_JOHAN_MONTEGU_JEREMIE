# SAE SIEM - TAAF - LEBON JOHAN - MONTEGU JEREMIE

## 📋 Présentation du projet

Ce dossier constitue le livrable final de la **Situation d'Apprentissage et d'Évaluation (SAE)** portant sur l'implémentation et la gestion d'un **SIEM (Security Information and Event Management)** pour les **Terres Australes et Antarctiques Françaises (TAAF)**.

Le projet couvre la mise en place d'une solution de supervision de sécurité complète, incluant la détection d'intrusions avec Falco, l'agrégation de logs avec Wazuh, la visualisation de données avec Grafana, et la gestion d'incidents de sécurité.

---

## 🎯 Objectifs du projet

- Déployer et configurer un système SIEM complet (Wazuh + Falco)
- Mettre en place une stack d'observabilité (Prometheus, Loki, Grafana Alloy)
- Créer des règles de détection personnalisées pour différents systèmes
- Développer des tableaux de bord de supervision de sécurité
- Analyser et documenter un incident de sécurité simulé
- Automatiser le déploiement et la simulation de menaces

---

## 📁 Structure du dossier

```
SAE-SIEM-TAAF-LEBON-JOHAN-MONTEGU-JEREMIE/
│
├── README.md                              # Ce fichier - Guide du projet
│
├── config/                                # ⚙️ Configuration complète de l'infrastructure
│   │
│   ├── Caddy/                             # 🌐 Reverse proxy et HTTPS
│   │   └── Caddyfile                      # Configuration Caddy
│   │
│   ├── falco/                             # 🛡️ Détection d'intrusions runtime
│   │   ├── DOCUMENTATION.md               # Documentation des règles Falco
│   │   ├── taaf-nextcloud-rules.yaml     # Règles Nextcloud
│   │   ├── taaf-postgres-rules.yaml      # Règles PostgreSQL
│   │   └── taaf-system-rules.yaml        # Règles système générales
│   │
│   ├── Monitoring/                        # 📊 Stack d'observabilité
│   │   ├── config.alloy                   # Configuration Grafana Alloy
│   │   ├── docker-compose.yaml            # Orchestration des services
│   │   ├── loki-config.yaml               # Configuration Loki (logs)
│   │   ├── prometheus.yml                 # Configuration Prometheus (métriques)
│   │   │
│   │   └── scripts/                       # 🔧 Scripts d'automatisation
│   │       ├── DOCUMENTATION.md           # Documentation des scripts
│   │       ├── setup_initial_server.sh    # Installation initiale du serveur
│   │       ├── taaf_simulation.sh         # Simulation d'attaques/incidents
│   │       └── tools-install.sh           # Installation des outils de sécurité
│   │
│   └── wazuh/                             # 🔍 SIEM et HIDS
│       ├── integrations/                  # Intégrations externes
│       ├── DOCUMENTATION.md               # Documentation des règles Wazuh
│       ├── falco-rules.xml                # Règles pour événements Falco
│       ├── local_rules.xml                # Règles personnalisées locales
│       ├── pfsense-rules.xml              # Règles firewall pfSense
│       └── proxmox-rules.xml              # Règles hyperviseur Proxmox
│
├── dashboards/                            # 📈 Tableaux de bord de supervision
│   ├── grafana-falco-security.json        # Dashboard sécurité Falco
│   ├── pfSense System Dashboard.json      # Dashboard firewall pfSense
│   ├── Proxmox.json                       # Dashboard hyperviseur Proxmox
│   └── wazuh-taaf-security.json           # Dashboard sécurité Wazuh
│
├── dossier-architecture/                  # 📐 Documentation technique
│   ├── img/                               # Images et schémas
│   ├── template/                          # Template Typst
│   ├── main.pdf                           # Dossier technique (PDF)
│   └── main.typ                           # Source Typst du dossier
│
└── rapport-incident/                      # 🚨 Analyse d'incident
    ├── incident-analysis.pdf              # Rapport d'incident (PDF)
    └── incident-analysis.typ              # Source Typst du rapport
```

---

## 🔧 Technologies utilisées

### Outils de sécurité
- **Wazuh** : HIDS (Host-based Intrusion Detection System) et plateforme SIEM
- **Falco** : Détection d'intrusions au niveau kernel/runtime
- **pfSense** : Firewall et routeur avec analyse de logs
- **Proxmox** : Hyperviseur avec supervision de sécurité

### Stack d'observabilité
- **Grafana** : Visualisation et dashboards
- **Prometheus** : Collecte et stockage de métriques
- **Loki** : Agrégation et requêtage de logs
- **Grafana Alloy** : Agent de collecte unifié

### Infrastructure
- **Caddy** : Reverse proxy avec HTTPS automatique
- **Docker & Docker Compose** : Conteneurisation et orchestration

### Documentation
- **Typst** : Système de composition de documents (alternative moderne à LaTeX)
- **Markdown** : Documentation technique

---

## 📖 Description détaillée des composants

### 1. Configuration (`config/`)

#### Caddy
Configuration du reverse proxy pour sécuriser l'accès aux services :
- Gestion automatique des certificats SSL/TLS
- Routage vers les services internes
- Protection des interfaces web

#### Falco
Règles de détection d'anomalies comportementales :
- **taaf-nextcloud-rules.yaml** : Surveillance Nextcloud (accès fichiers, uploads suspects)
- **taaf-postgres-rules.yaml** : Surveillance base de données (requêtes dangereuses, dumps)
- **taaf-system-rules.yaml** : Détection système (shells suspects, escalade de privilèges)

#### Monitoring
Stack complète d'observabilité :
- **Grafana Alloy** : Collecte unifiée de logs et métriques
- **Prometheus** : Métriques système et applicatives
- **Loki** : Agrégation et indexation de logs
- **Docker Compose** : Déploiement orchestré de la stack

**Scripts d'automatisation** :
- `setup_initial_server.sh` : Configuration initiale du serveur
- `taaf_simulation.sh` : Simulation d'incidents de sécurité
- `tools-install.sh` : Installation automatisée des outils

#### Wazuh
Règles personnalisées pour le contexte TAAF :
- **falco-rules.xml** : Corrélation avec événements Falco
- **local_rules.xml** : Règles spécifiques au projet
- **pfsense-rules.xml** : Analyse des logs firewall
- **proxmox-rules.xml** : Surveillance de l'hyperviseur

### 2. Dashboards (`dashboards/`)

Tableaux de bord pour la supervision en temps réel :
- **grafana-falco-security.json** : Alertes et événements Falco
- **pfSense System Dashboard.json** : Trafic réseau et menaces firewall
- **Proxmox.json** : État des VMs et ressources hyperviseur
- **wazuh-taaf-security.json** : Vue consolidée des événements de sécurité

### 3. Dossier Architecture (`dossier-architecture/`)

Documentation technique complète du projet :
- Architecture globale du système SIEM
- Schémas d'infrastructure (dans `img/`)
- Choix techniques et justifications
- Procédures de déploiement
- Documentation des flux de données
- Template Typst personnalisé

**Formats disponibles** :
- `main.typ` : Source éditable
- `main.pdf` : Version finale pour le rendu

### 4. Rapport d'incident (`rapport-incident/`)

Analyse complète d'un incident de sécurité simulé :
- Chronologie détaillée de l'incident
- Vecteurs d'attaque identifiés
- Analyse forensique des traces
- Actions de remédiation
- Recommandations post-incident
- Leçons apprises

**Formats disponibles** :
- `incident-analysis.typ` : Source éditable
- `incident-analysis.pdf` : Version finale pour le rendu

---

## 👥 Auteurs

**Groupe**
- [LEBON Johan]
- [MONTEGU Jeremie]

---

## 📝 Licence

Ce projet est réalisé dans le cadre d'une formation et est destiné à des fins pédagogiques uniquement.

---

## 🔗 Ressources et références

### Consignes du projet
- [SAE SIEM - Consignes](https://formation.kodetis.com/formation/observabilite/siem/consignes-sae-siem/)

### Documentation technique
- [Documentation Falco](https://falco.org/docs/)
- [Documentation Wazuh](https://documentation.wazuh.com/)
- [Documentation Grafana](https://grafana.com/docs/)
- [Documentation Prometheus](https://prometheus.io/docs/)
- [Documentation Loki](https://grafana.com/docs/loki/)
- [Documentation Caddy](https://caddyserver.com/docs/)
- [Documentation pfSense](https://docs.netgate.com/pfsense/)
- [Documentation Proxmox](https://pve.proxmox.com/pve-docs/)

---

## 🏆 Points clés du projet

### Architecture
- Stack SIEM complète et opérationnelle
- Intégration multi-systèmes (Nextcloud, PostgreSQL, pfSense, Proxmox)
- Automatisation du déploiement

### Détection
- Règles personnalisées par service
- Corrélation d'événements
- Simulation d'incidents

### Visualisation
- 4 dashboards professionnels
- Métriques temps réel
- Alerting configuré

### Documentation
- Dossier technique complet
- Rapport d'incident détaillé
- Guides d'utilisation