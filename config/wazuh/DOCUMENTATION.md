# Documentation Configuration Wazuh TAAF

Ces fichiers XML étendent Wazuh pour monitorer Falco, pfSense, Proxmox et règles locales TAAF. Ils intègrent les alertes Falco (ID 1006xx), détectent les incidents Nextcloud et corrèlent les événements multi-sources.

## Aperçu Général

- **falco-rules.xml** : Parser des priorités Falco vers niveaux Wazuh.
- **pfsense-rules.xml** : Détection blocks firewall et brute-force.
- **local_rules.xml** : Règles custom TAAF (simulations, shells Nextcloud, webshells).
- **proxmox-rules.xml** : Authentification et brute-force Proxmox VE.

Déployez via `/var/ossec/etc/rules/` et redémarrez Wazuh. Groupes `taafincident` pour filtrage dashboard.

## Règles Falco (falco-rules.xml)

Parse les logs JSON Falco (`decodedas=json`) et mappe priorités vers niveaux Wazuh (1765 caractères).

| Priorité Falco | Niveau Wazuh | ID Règle | Description |
|----------------|--------------|----------|-------------|
| Info | 4 | 100601 | Falco Alert - INFO |
| Notice | 6 | 100602 | Falco Alert - NOTICE |
| Warning | 8 | 100603 | Falco Alert - WARNING |
| Error | 10 | 100604 | Falco Alert - ERROR |
| Critical | 12 | 100605 | Falco Alert - CRITICAL (TAAF principal) |
| Alert | 14 | 100606 | Falco Alert - ALERT |
| Emergency | 16 | 100607 | Falco Alert - EMERGENCY |

**Champ clé :** `outputfields.wazuhintegrationfalco` pour décodage.

## Règles Locales TAAF (local_rules.xml)

Règles custom pour incidents TAAF/Nextcloud sur base Falco CRITICAL (3316 caractères).

| ID | Niveau | Déclencheur Falco | Description | Groupes |
|----|--------|-------------------|-------------|---------|
| 100650 | 15 | `output=SIMULATION TAAF` | Marqueur simulation incident | taafsimulation |
| 100651 | 13 | `Shell...Suspicious Command in Nextcloud` | Commande suspecte Nextcloud | taafincident,nextcloud,shell |
| 100652 | 13 | `Nextcloud Config Modification` | Modification config.php suspecte | taafincident,nextcloud,config |
| 100653 | 15 | `Nextcloud Suspicious PHP File Creation` | Création PHP webshell | taafincident,nextcloud,webshell |
| 100655 | 13 | `Nextcloud Sensitive File Access` | Accès /etc/passwd etc. | taafincident,nextcloud,reconnaissance |
| 100660 | 15 | Fréq. 3/300s (651+652+653) | Chaîne attaque multi-étapes | taafincident,multistageattack |

**Règles INFO légitimes :** 100658 (Healthcheck), 100659 (Processus légitimes), 100661 (Wazuh monitoring).

## Règles pfSense (pfsense-rules.xml)

Surveille firewall pfSense (`decodedas=pf`, `programname=filterlog`).

- **87701 (Lvl 5)** : Block individuel firewall.
- **87702 (Lvl 10)** : Brute-force (18 blocks/45s, ignore 240s), MITRE T1110.

Groupes : `firewallblock`, `multipleblocks` (PCI-DSS, NIST).

## Règles Proxmox (proxmox-rules.xml)

Authentification Proxmox VE (`decodedas=pvedaemon`).

| ID | Niveau | Condition | Description | MITRE |
|----|--------|-----------|-------------|-------|
| 87201 | 6 | `authentication failure` | Auth échouée | - |
| 87202 | 10 | 8 échecs/120s | Brute-force login | T1110 |
| 87203 | 3 | `successful auth for user` | Auth réussie | T1078 |

Groupes : `proxmox-ve`, `authenticationfailures/success` (GDPR, HIPAA).
## Déploiement Wazuh

1. Copiez XML dans `/var/ossec/etc/rules/` (propriétaire `root`, 0640).
2. Éditez `ossec.conf` : `<include>rules/local_rules.xml</include>`.
3. `/var/ossec/bin/ossec-logtest` pour tester.
4. Redémarrage : `systemctl restart wazuh-manager`.
5. Dashboard : Filtre `rule.groups:taafincident` pour TAAF.

**Intégration TAAF :** Lie avec Falco (taaf-*.yaml) et simulation.sh pour tests end-to-end.
