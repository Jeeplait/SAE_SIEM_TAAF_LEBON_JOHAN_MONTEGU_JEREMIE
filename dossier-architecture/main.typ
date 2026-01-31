// Rapport SAÉ5.Cyber.03 - Sécurisation et supervision avancées d'un SI

#import "./template/template-univ-reunion.typ": *

// =============================================================================
// PAGE DE COUVERTURE
// =============================================================================

#page-couverture(
  logo-univ: "../img/UR_LOGO_2025_BLEU.jpg",
  logo-composante: "../img/logo-IUT-departements_RT.png",
  titre: "Sécurisation et supervision avancées d'un système d'information",
  sous-titre: "Déploiement d'un SIEM avec Falco et Wazuh",
  type-document: "SAÉ5.Cyber.03",
  auteurs: (
    "Johan Lebon",
    "Jeremie Montegu",
  ),
  encadrants: (
    "M. Thibaut Fontaine (Encadrant Universitaire)",
  ),
  formation: "BUT 3 Réseaux & Télécoms - Parcours Cybersécurité",
  annee-universitaire: "2025-2026",
  date: "Décembre 2025",
  style: "moderne",
)

// =============================================================================
// CONFIGURATION DU DOCUMENT
// =============================================================================

#show: univ-report.with(
  titre: "SAÉ5.Cyber.03 - Sécurisation et supervision d'un SI",
  auteurs: ("Johan Lebon", "Jeremie Montegu"),
  date: datetime.today(),
  lang: "fr",
  resume: [
    Ce rapport présente le déploiement d’une infrastructure SIEM complète dans le cadre de la SAÉ5.Cyber.03. L’objectif est d’assurer la sécurisation et la supervision avancées d’un système d’information à travers la mise en place de deux stacks complémentaires : une stack d’observabilité (Falco, Loki, Grafana) dédiée à la détection runtime, et une stack SIEM (Wazuh) orientée vers la centralisation, la corrélation des événements et l’analyse forensique.  
    L’infrastructure supervisée repose sur une application collaborative Nextcloud associée à une base de données PostgreSQL. Les résultats obtenus mettent en évidence la complémentarité des outils déployés et leur capacité à détecter des comportements anormaux et des scénarios d’attaque réalistes.
  ],
  mots-cles: "Cybersécurité, SIEM, Wazuh, Falco, Loki, Grafana, Observabilité, Détection d'intrusion",
  abstract: [
    This report presents the deployment of a complete SIEM infrastructure as part of the SAÉ5.Cyber.03 project. The objective is to ensure advanced security and monitoring of an information system through the implementation of two complementary stacks: an observability stack (Falco, Loki, Grafana) dedicated to runtime threat detection, and a SIEM stack (Wazuh) focused on log centralization, event correlation, and forensic analysis.  
    The monitored infrastructure is based on a collaborative Nextcloud application coupled with a PostgreSQL database. The results highlight the effectiveness and complementarity of the deployed solutions in detecting abnormal behaviors and realistic attack scenarios.
  ],
  keywords: "Cybersecurity, SIEM, Wazuh, Falco, Loki, Grafana, Observability, Intrusion Detection",
  toc: true,
)


// =============================================================================
// REMERCIEMENTS
// =============================================================================

#page-remerciements[
  Nous tenons à remercier l'ensemble de l'équipe pédagogique du département Réseaux & Télécoms de l'IUT de La Réunion pour leur accompagnement tout au long de cette SAÉ.

  Nos remerciements vont particulièrement à Mr Thibaut Fontaine pour son encadrement, ses conseils techniques et sa disponibilité.

  Nous remercions également nos camarades de promotion pour les échanges constructifs et l'entraide durant ce projet.
]

// =============================================================================
// INTRODUCTION
// =============================================================================

= Introduction

== Contexte de la SAÉ

Dans un contexte marqué par une évolution rapide des cybermenaces, ciblant de plus en plus les infrastructures applicatives, la capacité à superviser efficacement les systèmes d’information est devenue un enjeu majeur. La détection précoce des comportements anormaux, combinée à l’analyse des événements de sécurité, constitue aujourd’hui un levier essentiel pour réduire l’impact des incidents et renforcer la résilience des systèmes.

La SAÉ5.Cyber.03 s’inscrit pleinement dans cette dynamique en proposant un scénario réaliste de déploiement d’un système de supervision de la sécurité de type SIEM. L’objectif de cette SAÉ est de mettre en œuvre des mécanismes de détection et de surveillance capables d’identifier des activités suspectes, d’analyser les événements collectés et d’améliorer la visibilité globale sur une infrastructure applicative.

Le projet repose sur la supervision d’une application collaborative de type Nextcloud, associée à une base de données PostgreSQL et déployée dans un environnement conteneurisé. Ce choix technologique permet de reproduire des conditions proches de celles rencontrées en milieu professionnel, où les architectures applicatives modernes reposent largement sur l’utilisation de conteneurs.

L’intégration d’outils de détection d’intrusion et de centralisation des événements de sécurité permet ainsi d’aborder de manière concrète les problématiques liées à la surveillance des environnements conteneurisés, à la détection d’actions anormales et à l’analyse d’incidents, en cohérence avec les objectifs pédagogiques de la SAÉ.



== Architecture cible

L’architecture mise en place repose sur une organisation structurée des différents composants de l’infrastructure afin de répondre aux exigences de sécurité, de supervision et de résilience définies dans le cadre de la SAÉ.

Elle combine des machines virtuelles hébergées sur un hyperviseur Proxmox et des machines physiques dédiées à des fonctions considérées comme critiques, telles que le pare-feu et le SIEM. Une fonction est qualifiée de critique lorsqu’une compromission impacte directement la confidentialité, l’intégrité ou la disponibilité du système d’information. Cette séparation permet de limiter les dépendances entre les services, de renforcer l’isolation des composants sensibles et de réduire la surface d’attaque globale.

#figure(
  table(
    columns: 3,
    [*Machine*], [*Adresse IP*], [*Services hébergés*],

    [VM1 - Monitoring], [192.168.5.3], [
      Grafana  
      Prometheus  
      Loki  
      Alloy  
      InfluxDB
    ],

    [VM2 - Applications], [192.168.5.4], [
      Nextcloud  
      PostgreSQL
    ],

    [VM3 - Reverse Proxy], [192.168.5.5], [
      Caddy
    ],

    [Mini-PC 1 - Pare-feu], [WAN = 192.168.50.74 | LAN = 192.168.5.1], [
      pfSense
    ],

    [Mini-PC 2 - SIEM], [192.168.5.6], [
      Wazuh (All-in-One)
    ],
  ),
  caption: [Architecture cible et répartition des services],
)

Les services applicatifs et de supervision sont déployés sous forme de conteneurs Docker afin de faciliter leur isolation, leur portabilité et leur maintenance. Les fonctions de filtrage réseau et de contrôle des accès sont quant à elles assurées par des systèmes dédiés, distincts des services applicatifs, afin de renforcer la sécurité de l’infrastructure.

Le reverse proxy Caddy assure une exposition maîtrisée des services en centralisant les accès et en limitant l’exposition directe des composants internes, tandis que le pare-feu pfSense contrôle strictement les flux réseau entrants et sortants.

La solution Wazuh, déployée sur un mini PC dédié, centralise les journaux de sécurité provenant des différentes machines de l’infrastructure et permet la classification et la corrélation des événements de sécurité. Cette architecture répond ainsi aux besoins de supervision, de détection d’intrusion et de traçabilité définis dans le cadre de la SAÉ, tout en restant alignée avec les pratiques couramment rencontrées en environnement professionnel.



== Infrastructure physique

#figure(
  image("./img/infra-physique.png", width: 80%),
  caption: [Vue de l’infrastructure physique utilisée pour le projet],
)

Cette infrastructure physique permet de reproduire un environnement proche des conditions réelles rencontrées en entreprise. Le déploiement de composants critiques sur des machines dédiées renforce l’isolation des services, améliore la sécurité globale et contribue à la fiabilité de la solution mise en place.



== Organisation du rapport

Ce rapport est structuré de manière à suivre les différentes étapes de la SAÉ5.Cyber.03,
en respectant la progression pédagogique proposée lors de la formation.

Dans un premier temps, la phase de découverte et de configuration de Falco est présentée.
Cette partie aborde la mise en place de l’outil ainsi que la création de règles de détection
permettant d’identifier des comportements suspects en temps réel au sein des conteneurs.

La seconde partie du rapport est consacrée à l’intégration d’un SIEM à l’aide de Wazuh.
Elle détaille le déploiement de la solution, la collecte centralisée des journaux et la
corrélation des événements de sécurité issus des différentes machines de l’infrastructure.

Le rapport se poursuit avec des mises en situation pratiques basées sur des scénarios
d’attaque représentatifs. Ces exercices permettent d’analyser les événements détectés,
d’évaluer l’efficacité des règles mises en place et de mettre en évidence la
complémentarité des outils déployés.

Enfin, une analyse d’incidents de sécurité est réalisée à partir des événements collectés.
Cette dernière partie se conclut par des recommandations visant à améliorer la sécurité
globale de l’infrastructure supervisée.



// =============================================================================
// ARCHITECTURE
// =============================================================================

= Architecture et conception

== Vue d’ensemble

L’architecture de la solution repose sur deux stacks distinctes mais complémentaires :
une stack d’observabilité dédiée à la collecte et à la visualisation des événements techniques,
et une stack SIEM orientée sécurité, corrélation et réponse aux incidents.

Cette séparation permet de distinguer les événements techniques liés au fonctionnement
des systèmes et des conteneurs des événements de sécurité nécessitant une analyse
approfondie et une réponse adaptée.

#figure(
  image("./img/schéma-global.png", width: 100%),
  caption: [Schéma global de l'architecture],
)

L’architecture est présentée à travers plusieurs vues fonctionnelles, chacune mettant en
évidence un aspect spécifique de la supervision, de la détection et de la sécurisation
de l’infrastructure. 

#figure(
  image("./img/schéma-SOC.png", width: 110%),
  caption: [Schéma de flux de collecte et corrélation des événements
avec Wazuh],
)

== Flux de collecte et corrélation des événements avec Wazuh

Le schéma ci-dessus illustre le fonctionnement de la collecte et de la corrélation des
événements de sécurité au sein de l’infrastructure. L’ensemble des machines critiques est
supervisé par des agents Wazuh, assurant une remontée centralisée et continue des journaux
système et des alertes de sécurité.

Chaque machine équipée d’un agent Wazuh (hyperviseur Proxmox, pare-feu pfSense, machines
virtuelles applicatives, monitoring et reverse proxy) transmet ses journaux et alertes au
Wazuh Manager via le port 1514 en UDP ou TCP (principalement en TCP). Ce mécanisme permet
une surveillance continue de l’état des systèmes et la détection d’activités suspectes.


Le Wazuh Manager analyse les événements reçus à l’aide de règles prédéfinies et
personnalisées, puis génère des alertes en cas de détection de comportements anormaux.
Les données sont ensuite indexées par le Wazuh Indexer afin d’être stockées et rendues
exploitables. Enfin, le Wazuh Dashboard permet la visualisation des alertes, l’analyse
forensique et le suivi global de la sécurité de l’infrastructure.


#figure(
  image("./img/schéma-falco.png", width: 110%),
  caption: [Schéma de flux de détection et de visualisation avec Falco],
)

== Flux de détection et de visualisation avec Falco

Le schéma ci-dessus présente le flux de détection des événements de sécurité générés par
Falco. Falco est déployé sur deux machines virtuelles distinctes : la VM Docker hébergeant
les applications conteneurisées et la VM Monitoring.

Falco assure une détection en temps réel des comportements suspects au niveau du runtime
des conteneurs. Les événements générés sont transmis via le protocole Syslog (UDP/TCP)
vers un récepteur Syslog Loki, déployé sur la VM Monitoring. Loki joue alors le rôle de
centralisateur des journaux Falco.

Les journaux collectés sont ensuite exploités par Grafana, qui permet la visualisation des
événements sous forme de tableaux de bord. Cette approche facilite l’analyse des alertes,
la détection de tendances anormales et le suivi de l’activité des conteneurs en temps réel.

La séparation entre la détection, la collecte et la visualisation permet de maintenir une
architecture modulaire, facilement extensible et adaptée aux besoins d’observabilité de
l’infrastructure.


#info-box(title: "Choix d’architecture Falco", type: "info")[
Falco n’est pas directement connecté au SIEM Wazuh. Les événements Falco sont volontairement envoyés vers Loki afin de s’intégrer à la stack d’observabilité existante. Cette séparation permet de distinguer les événements techniques liés au runtime des
conteneurs des alertes de sécurité corrélées par le SIEM, tout en conservant une visibilité
complète via Grafana.

]

#figure(
  image("./img/schéma-caddy.png", width: 110%),
  caption: [Schéma d'accès aux services et reverse proxy avec Caddy],
)

== Accès aux services et reverse proxy avec Caddy

Le schéma ci-dessus illustre le fonctionnement de l’accès aux interfaces web des différents services de l’infrastructure via un reverse proxy Caddy. L’ensemble des services applicatifs et de supervision est accessible à l’aide de noms de domaine internes du type *.taaf.internal*.

Le pare-feu pfSense joue le rôle de résolveur DNS interne. Chaque nom de domaine est associé à un enregistrement de type A pointant vers l’adresse IP du reverse proxy Caddy. Cette approche permet de centraliser les accès et de simplifier la gestion des services exposés.

Le reverse proxy Caddy assure la terminaison TLS et le routage des requêtes HTTPS vers les services internes correspondants, tels que Nextcloud, Grafana, Prometheus, InfluxDB ou encore le tableau de bord Wazuh. Chaque service reste isolé sur sa machine respective, tout en étant accessible via une URL unique et sécurisée, limitant ainsi les risques d’exposition directe.

#info-box(title: "Gestion des certificats TLS avec Caddy", type: "info")[
Le reverse proxy Caddy est utilisé pour assurer la terminaison TLS des services accessibles via les domaines internes *.taaf.internal*. Dans ce contexte, les certificats TLS sont générés à l’aide d’une autorité de certification interne (Root CA).

Afin d’éviter les avertissements de sécurité dans les navigateurs, il est nécessaire d’installer le certificat racine (Root CA) sur les postes clients. Une fois ce certificat importé et approuvé, les interfaces web des services, telles que le tableau de bord Wazuh, sont accessibles en HTTPS avec un certificat reconnu comme fiable par le navigateur.

Cette approche permet de bénéficier d’un chiffrement des communications tout en conservant une infrastructure entièrement privée, sans dépendre d’une autorité de certification publique.

#figure(
  image("./img/interface-https.png", width: 80%),
  caption: [Accès à l’URL wazuh.taaf.internal en HTTPS],
)
]

#info-box(title: "Gestion des certificats TLS avec Caddy", type: "warning")[
L’utilisation d’une autorité de certification interne nécessite une gestion rigoureuse des certificats clients, ce qui peut représenter une contrainte opérationnelle à grande échelle.
]

=== Configuration du reverse proxy Caddy

La configuration de Caddy repose sur un fichier *Caddyfile* structuré par sous-domaines, chacun correspondant à un service exposé au sein de l’infrastructure. Les certificats TLS sont stockés dans un répertoire dédié `/etc/caddy/certs`, permettant une séparation claire entre les fichiers de configuration et les éléments sensibles.

Les services accessibles via des domaines internes `.taaf.internal` utilisent la directive `tls internal`, s’appuyant sur une autorité de certification interne. Le certificat racine correspondant est installé sur les postes clients afin d’assurer une connexion HTTPS sans avertissement de sécurité.

Chaque bloc de configuration définit explicitement la cible du reverse proxy, le protocole utilisé ainsi que les options associées. Les en-têtes HTTP `X-Real-IP`, `X-Forwarded-For` et `X-Forwarded-Proto` sont systématiquement transmis aux services applicatifs afin de conserver l’adresse IP d’origine du client et le contexte de la requête.

Dans le cas du tableau de bord Wazuh, la directive `tls_insecure_skip_verify` est utilisée au niveau du transport afin d’autoriser la communication avec un service utilisant un certificat auto-signé. Cette configuration est limitée à un environnement contrôlé.

Enfin, un mécanisme de journalisation par service est mis en place. Chaque sous-domaine dispose de son propre fichier de logs, facilitant l’analyse des accès et l’exploitation des journaux par les outils de supervision et de sécurité.

=== Présentation de la configuration Caddy

Afin de préserver la lisibilité du rapport, seuls des extraits représentatifs du fichier *Caddyfile* sont présentés ci-dessous. Ces extraits illustrent les principaux choix de configuration retenus pour l’exposition sécurisée des services, sans détailler l’intégralité du fichier.

L’extrait suivant présente la configuration appliquée pour l’accès au tableau de bord Wazuh. Il met en évidence l’utilisation de certificats internes, le routage vers une cible utilisant un certificat auto-signé ainsi que la mise en place d’une journalisation dédiée.

```caddy
wazuh.taaf.internal {
    tls internal

    reverse_proxy https://192.168.5.6:443 {
        transport http {
            tls_insecure_skip_verify
        }
    }

    encode gzip zstd

    log {
        output file /var/log/caddy/wazuh-access.log
    }
}
```

Cette configuration illustre la gestion fine du chiffrement TLS, du routage HTTPS et de la journalisation des accès pour un service critique de l’infrastructure. L’intégralité du fichier Caddyfile est fournie dans les livrables du projet et la documentation associée.

== Accès distant à l’infrastructure via VPN WireGuard

Afin de permettre un accès sécurisé à l’infrastructure depuis l’extérieur, une solution VPN basée sur WireGuard a été mise en place. Les utilisateurs autorisés se connectent au réseau interne via le tunnel VPN avant d’accéder aux interfaces web des différents services.

Une fois connectés au VPN, les utilisateurs utilisent directement les noms de domaine internes définis dans le résolveur DNS de pfSense, sans nécessiter d’exposition des services sur Internet. Cette approche garantit que les interfaces d’administration et de supervision restent accessibles uniquement depuis le réseau privé.

L’utilisation de WireGuard permet de renforcer la sécurité des accès distants, d’assurer la
confidentialité des échanges et de conserver une architecture cohérente entre les accès
internes et externes, sans exposer directement les services sur Internet.


#info-box(
  title: "Réduction de la surface d’attaque",
  type: "warning"
)[
L’association d’un accès VPN obligatoire et d’un reverse proxy unique permet de limiter
fortement l’exposition des services sensibles. Aucun service n’est directement accessible
depuis Internet, réduisant ainsi les risques liés aux scans automatisés, aux attaques
opportunistes et aux erreurs de configuration.

Cette approche s’inscrit dans une logique de défense en profondeur et correspond aux
bonnes pratiques de sécurisation des infrastructures d’administration et de supervision.
]

Les paramètres sensibles liés au VPN ne sont pas détaillés afin d’éviter toute divulgation d’informations exploitables, conformément aux bonnes pratiques de sécurité.


= Contraintes techniques et prérequis

Cette section présente les principales contraintes techniques et les prérequis nécessaires à la mise en œuvre de l’architecture décrite précédemment. Ces éléments permettent de comprendre les choix de configuration réalisés et les ajustements nécessaires au bon fonctionnement des services déployés.

== Dimensionnement des ressources

Le dimensionnement des ressources a été réalisé en tenant compte de l’infrastructure physique réellement disponible pour le projet. L’objectif était d’assurer le bon fonctionnement des services, en particulier ceux liés à l’observabilité et au SIEM, tout en respectant les limites matérielles existantes.

=== Ressources allouées aux machines virtuelles

#figure(
  table(
    columns: 5,
    [*Machine virtuelle*], [*RAM*], [*CPU*], [*Stockage*], [*Rôle principal*],

    [VM Monitoring], [4 Go], [1 cœurs], [70 Go], [Grafana, Loki, Prometheus, Alloy, InfluxDB],
    [VM Applications], [4 Go], [1 cœurs], [70 Go], [Nextcloud, PostgreSQL],
    [VM Reverse Proxy], [2 Go], [1 cœurs], [50 Go], [Caddy],
  ),
  caption: [Ressources allouées aux machines virtuelles],
)

Les ressources indiquées correspondent à la configuration réellement utilisée lors du
projet, adaptée aux contraintes matérielles de l’infrastructure physique disponible. Elles
permettent de garantir la stabilité des services applicatifs, de supervision et de collecte
des logs, tout en restant compatibles avec les capacités de l’hyperviseur.


=== Ressources des machines physiques

#figure(
  table(
    columns: 3,
    [*Machine physique*], [*Ressources principales*], [*Rôle*],
    [Mini-PC 1], [2 coeurs, 8 Go], [Pare-feu pfSense],
    [Mini-PC 2], [2 coeurs, 8 Go], [Wazuh All-in-One (SIEM)],
    [Serveur Proxmox], [4 coeurs, 16 Go], [Hébergement des VMs],
  ),
  caption: [Machines physiques composant l’infrastructure],
)

#info-box(title: "Limites du dimensionnement des ressources", type: "info")[
Le dimensionnement des ressources présenté dans cette section dépend fortement des
capacités de l’infrastructure physique disponible. Dans un contexte de laboratoire et de
matériel limité, il n’est pas toujours possible de respecter strictement les
recommandations théoriques des solutions déployées.

Malgré ces contraintes, l’infrastructure mise en place a démontré une stabilité satisfaisante
et un fonctionnement conforme aux objectifs de la SAÉ.
]


== Durcissement initial des systèmes et automatisation

Avant le déploiement des différents services de supervision et de sécurité, une phase de configuration initiale et de durcissement des systèmes a été réalisée sur l’ensemble des machines. Cette étape vise à renforcer la sécurité de base des serveurs et à homogénéiser leur configuration.

Afin de garantir la reproductibilité et de limiter les erreurs de configuration manuelle, ces opérations ont été automatisées à l’aide de scripts Bash.

=== Configuration initiale et sécurisation des accès

Un premier script de configuration initiale a été appliqué sur l’ensemble des machines de l’infrastructure. Ce script permet notamment :
- la création d’un utilisateur dédié à l’administration du système ;
- la génération et la mise en place d’une clé SSH pour une authentification sans mot de passe ;
- la désactivation de l’authentification SSH par mot de passe et de l’accès direct au compte *root* ;
- la modification sécurisée du mot de passe *root*, stocké dans un gestionnaire de mots de passe ;
- la configuration du fuseau horaire du système ;
- l’application de règles de durcissement du service SSH.

Ces mesures permettent de réduire significativement les risques liés aux accès non autorisés et constituent une base de sécurité indispensable avant l’installation des services applicatifs et de supervision.

Le script utilisé pour cette configuration est disponible dans le dossier `config/scripts` sous le nom `setup_initial_server.sh`.


=== Installation des outils de base

Un second script a été utilisé afin d’installer et de configurer les outils nécessaires au déploiement de l’infrastructure. Ce script automatise notamment :
- l’installation de Git pour la gestion des dépôts et des configurations ;
- l’installation de Docker et de ses composants (Docker Engine, Docker Compose) ;
- l’installation d’outils utilitaires tels que *tree* ;
- la mise à jour complète des paquets du système.

L’automatisation de cette étape permet de garantir un environnement cohérent sur l’ensemble des machines et de simplifier le déploiement des services conteneurisés.

Le script correspondant à l’installation des outils est disponible dans le dossier `config/scripts` sous le nom `tools-install.sh`.

== Installation et configuration de la stack monitoring

La machine virtuelle [TAAF-MONITORING-001] (192.168.5.3) héberge la stack de supervision utilisée pour la collecte, la centralisation et la visualisation des événements techniques et de sécurité. Dans le cadre de ce projet, l’objectif principal de cette stack est d’exploiter les alertes runtime produites par Falco (logs), en les centralisant puis en les rendant consultables dans Grafana.

=== Arborescence et fichiers

La stack monitoring est regroupée dans le répertoire [/srv/taaf-monitoring/] et s’appuie sur les fichiers suivants : [prometheus.yml, config.alloy, loki-config.yaml, docker-compose.yml]

Ces fichiers sont disponibles dans le dossier du livrable dans /config/monitoring

=== Déploiement de Docker Compose 

Les services de monitoring sont déployés sous forme de conteneurs Docker, orchestrés via Docker Compose. Les ports exposés par la stack (Grafana 3000, Loki 3100, Prometheus 9090, InfluxDB 8086, Alloy 12345) correspondent aux flux décrits dans la section "Ports réseau et flux nécessaires".

Le fichier [docker-compose.yml] déclare notamment :

- [grafana-monitoring] (port 3000) pour la visualisation.
- [loki-monitoring] (port 3100) pour la centralisation des logs.
- [alloy-monitoring] (port 12345) pour la collecte et l’envoi des logs vers Loki.
- [prometheus-monitoring] (port 9090) pour des métriques techniques de la stack (Loki/Alloy), usage secondaire dans le cadre d’un projet principalement orienté logs.
- [influxdb-pfsense] (port 8086) pour la collecte des métriques Proxmox. (Optionnel)

#info-box(title: "Utilisation d'InfluxDB", type: "warning")[
InfluxDB a été initialement envisagé pour collecter des métriques pfSense. Une évolution de l’infrastructure a conduit à réutiliser InfluxDB pour Proxmox ; le nom du conteneur (influxdb_pfsense) n’a pas été renommé. La collecte pfSense reste possible mais nécessite des prérequis de version et une mise à jour du pare-feu ; par précaution, cette évolution n’a pas été retenue afin d’éviter un risque de régression de configuration.
]


Pour lancer les conteneurs on utilise la commande : 

```bash 
docker-compose up -d 
```

#figure(
  image("./img/docker-ps.png", width: 110%),
  caption: [Etat des conteneurs de la stack monitoring],
)

=== Centralisation des logs avec rsyslog

Les logs Falco générés sur TAAF-DOCKER-001 sont transmis en Syslog TCP vers TAAF-MONITORING-001 via rsyslog. Sur la VM Monitoring, ils sont stockés dans /var/log/remote/<HOST>/<PROGRAM>.log, puis ingérés par Grafana Alloy et envoyés vers Loki pour la visualisation dans Grafana.

=== Réception des logs sur TAAF-MONITORING-001

Sur la VM Monitoring, la réception TCP syslog est activée dans [/etc/rsyslog.conf] via le module [imtcp] et l’ouverture du port [1514].

```conf
# provides TCP syslog reception
module(load="imtcp")
input(type="imtcp" port="1514")
```

Les logs distants sont ensuite rangés par machine et par programme grâce à un template rsyslog (fichier [/etc/rsyslog.d/remote.conf]) qui écrit dans [/var/log/remote/%HOSTNAME%/%PROGRAMNAME%.log]. 

```conf
$template RemoteLogs,"/var/log/remote/%HOSTNAME%/%PROGRAMNAME%.log"
*.* ?RemoteLogs
& stop
```

=== Transfert depuis TAAF-DOCKER-001

Sur la machine applicative [TAAF-DOCKER-001], un fichier de configuration rsyslog dédié [/etc/rsyslog.d/forward.conf] permet de transférer les logs vers la VM Monitoring (192.168.5.3) en TCP sur le port 1514.

```conf
*.* @@192.168.5.3:1514
```

Cette configuration garantit que les logs produits sur la VM applicative sont centralisés dans [/var/log/remote/TAAF-DOCKER-001/]

#figure(
  image("./img/LOG-REMOTE-DOCKER.png", width: 110%),
  caption: [Logs falco de docker dans le répertoire /var/log/remote/TAAF-DOCKER-001/falco.log ],
)

=== Grafana : datasources et dashboards 

Dans Grafana, les datasources suivantes ont été configurées pour l'exploitation des logs et des métriques.  

#figure(
  image("./img/grafana-datasources.png", width: 80%),
  caption: [Ajouts des datasources dans Grafana],
)

L’ingestion des logs Falco dans Loki est vérifiée via Grafana Explore en interrogeant la datasource Loki avec une requête de type [{job="log_falco"}] et un filtre sur la machine TAAF-DOCKER-001.

#figure(
  image("./img/grafana-search.png", width: 80%),
  caption: [Vérification de l’ingestion des logs Falco dans Loki via Grafana Explore],
)

Un tableau de bord global nommé [Falco - Security Overview (Enhanced)] a été mis en place afin de visualiser et analyser les alertes Falco centralisées dans Loki. 

#figure(
  image("./img/grafana-dashboard.png", width: 100%),
  caption: [Extrait du dashboard Falco - Security Overview (Enhanced)],
)

Le fichier du dashboard est disponible dans le livrable du projet, dans le dossier ["dashboards"]. Des dashboards orientés métriques (ex. Proxmox, Pfsense) sont également fournis dans le livrable, mais ne constituent pas l’axe principal présenté ici, centré sur l’exploitation des logs Falco.

#figure(
  image("./img/grafana-dashboard-proxmox.png", width: 100%),
  caption: [Extrait du dashboard Proxmox],
)




== Contraintes système et configuration du noyau

Le Wazuh Indexer, basé sur OpenSearch, impose certaines contraintes au niveau du noyau Linux. Lors du déploiement, une configuration spécifique du paramètre *vm.max_map_count* a été nécessaire afin de garantir la stabilité du service.

Ce paramètre définit le nombre maximal de zones de mémoire mappées par processus. Une valeur insuffisante peut entraîner des erreurs ou des interruptions du service d’indexation.

Sans cette configuration, le Wazuh Indexer peut subir des arrêts intempestifs ou une perte de performance significative.

```bash
# Configuration permanente du paramètre kernel
echo "vm.max_map_count=262144" | sudo tee -a /etc/sysctl.conf
sudo sysctl -p

# Vérification de la configuration
sysctl vm.max_map_count
# Valeur attendue : vm.max_map_count = 262144
```
La modification de ce paramètre a permis d’assurer le fonctionnement correct du Wazuh Indexer et la persistance des données collectées.

== Ports réseau et flux nécessaires

Le fonctionnement des différents services repose sur l’ouverture de ports réseau spécifiques. Ces ports ont été explicitement autorisés au niveau du pare-feu afin de permettre la communication entre les composants tout en limitant la surface d’attaque.

#figure(
table(
columns: 3,
[Port], [Service associé], [Protocole],
[1514], [Wazuh Manager (communication agents)], [TCP / UDP],
[1515], [Wazuh Manager (enrôlement des agents)], [TCP],
[5601], [Wazuh Dashboard], [TCP],
[9200], [Wazuh Indexer], [TCP],
[3000], [Grafana], [TCP],
[3100], [Loki], [TCP],
[9090], [Prometheus], [TCP],
[8086], [InfluxDB], [TCP],
),
caption: [Ports réseau utilisés par les services],
)

La définition précise de ces flux permet de garantir le bon fonctionnement de l’infrastructure tout en respectant les principes de sécurité réseau.

// =============================================================================
// PHASE 1 : FALCO
// =============================================================================

= Phase 1 : Découverte de Falco

== Présentation de Falco

Falco est un outil open source de détection des menaces runtime, initialement développé
par Sysdig et désormais intégré à la Cloud Native Computing Foundation (CNCF). Il permet
de surveiller le comportement des systèmes et des conteneurs en analysant les appels
système (syscalls) effectués par les processus, afin d’identifier des comportements
anormaux ou potentiellement malveillants.


En se basant sur un ensemble de règles, Falco est capable de détecter des actions suspectes telles que l’exécution de commandes inattendues, des accès non autorisés au système de fichiers ou des élévations de privilèges. Son fonctionnement en temps réel en fait un outil particulièrement adapté à la supervision de charges de travail conteneurisées.

#info-box(title: "Capacités de Falco", type: "info")[
  - Détection en temps réel des comportements anormaux
  - Surveillance des conteneurs et des hôtes Linux
  - Règles de détection personnalisables au format YAML
  - Intégration avec des stacks d’observabilité (Loki, Grafana)
  - Faible impact sur les performances du système
]


== Installation de Falco

Falco a été installé de manière native sur les machines virtuelles hébergeant les
conteneurs applicatifs (VM Docker) ainsi que les services de monitoring (VM Monitoring). Ce choix a été fait afin de permettre à Falco d’accéder directement aux appels système du noyau Linux, ce qui n’est pas possible dans certaines configurations lorsqu’il est exécuté sous forme de conteneur.

L’installation a été réalisée à partir du dépôt officiel Falco, garantissant l’utilisation d’une version stable et maintenue de l’outil.

Les principales étapes de l’installation de Falco sont présentées ci-dessous à titre
illustratif, sans entrer dans des détails de configuration spécifiques.

```bash
# Ajout de la clé GPG du dépôt Falco
curl -fsSL https://falco.org/repo/falcosecurity-packages.asc | \
  sudo gpg --dearmor -o /usr/share/keyrings/falco-archive-keyring.gpg

# Ajout du dépôt Falco
echo "deb [signed-by=/usr/share/keyrings/falco-archive-keyring.gpg] \
https://download.falco.org/packages/deb stable main" | \
sudo tee /etc/apt/sources.list.d/falcosecurity.list

# Installation de Falco
sudo apt update
sudo apt install -y falco

# Activation et démarrage du service
sudo systemctl enable falco
sudo systemctl start falco
```

Une fois le service démarré, Falco s’exécute en arrière-plan et analyse en continu les appels système afin de détecter d’éventuels comportements anormaux sur l’hôte et les conteneurs supervisés.

== Configuration de Falco

=== Configuration principale

La configuration principale de Falco repose sur le fichier `/etc/falco/falco.yaml`. Ce fichier permet de définir le format des alertes, les méthodes de sortie ainsi que les règles à charger lors du démarrage du service.

```yaml
# /etc/falco/falco.yaml

# Activation du format de sortie JSON
json_output: true
json_include_output_property: true

# Envoi des alertes vers Syslog
syslog_output:
  enabled: true

# Écriture des événements dans un fichier local pour le débogage
file_output:
  enabled: true
  keep_alive: false
  filename: /var/log/falco.log

# Fichiers de règles chargés par Falco
rules_file:
#  - /etc/falco/falco_rules.yaml
#  - /etc/falco/falco_rules.local.yaml
  - /etc/falco/rules.d

# Niveau minimal de priorité des événements générés
priority: WARNING 

```

Le format de sortie JSON a été activé afin de faciliter l’exploitation et la visualisation des événements par les outils de la stack d’observabilité, notamment Loki et Grafana. L’option json_include_output_property permet d’inclure des informations supplémentaires dans les alertes, améliorant leur lisibilité et leur exploitation.

Les alertes sont envoyées vers le service Syslog afin d’être collectées et centralisées. En parallèle, une sortie vers un fichier local est conservée à des fins de débogage et de vérification du bon fonctionnement de Falco.

Concernant la gestion des règles, le choix a été fait de ne conserver que le répertoire `/etc/falco/rules.d/` pour le chargement des règles personnalisées. Les fichiers de règles par défaut fournis par Falco n’ont pas été utilisés afin d’éviter la surcharge d’alertes et les conflits potentiels avec des règles locales.

Des fichiers de règles spécifiques ont ainsi été créés dans le répertoire `rules.d`, permettant d’adapter précisément la détection au contexte de l’infrastructure. Cette approche facilite la maintenance des règles, améliore la lisibilité de la configuration et permet un contrôle plus fin des alertes générées par Falco.

#info-box(
  title: "Justification du choix des règles Falco",
  type: "info"
)[
Les règles par défaut de Falco, bien que complètes, génèrent un volume important d’alertes
souvent peu pertinentes dans un contexte applicatif maîtrisé. Leur utilisation brute peut
entraîner un nombre élevé de faux positifs, nuisant à la lisibilité et à l’efficacité de la
supervision.

Le choix de règles personnalisées permet d’adapter précisément la détection aux usages
réels de l’infrastructure, d’améliorer la pertinence des alertes et de faciliter leur
exploitation lors des analyses d’incidents.
]


== Création de règles Falco personnalisées

Afin d’adapter la détection aux usages réels de l’infrastructure, plusieurs règles Falco
personnalisées ont été développées pour couvrir des comportements spécifiques liés aux
applications déployées (Nextcloud, PostgreSQL) ainsi qu’au système hôte.

Les règles sont organisées par service et regroupées dans des fichiers dédiés stockés dans
le répertoire `config/falco` du projet. Dans le cadre de cette SAÉ, seuls des extraits
représentatifs des règles développées sont présentés afin d’illustrer la logique de
détection mise en œuvre. Les fichiers complets de règles Falco sont fournis avec le rendu
du projet.



=== Détection des actions sur Nextcloud

Des règles spécifiques ont été mises en place pour surveiller les opérations sensibles effectuées sur les fichiers de l’application Nextcloud, notamment la création et la suppression de dossiers. Ces actions peuvent être légitimes, mais également indiquer une suppression massive ou une activité suspecte.

Un exemple de règle Falco mise en place permet de détecter la suppression de dossiers
liés à l’application Nextcloud :


```yaml
# ------------------------------------------------------------
# RÈGLE : Suppression de dossier Nextcloud
# ------------------------------------------------------------
- rule: Nextcloud Folder Deletion
  desc: Détection de suppression de dossier dans Nextcloud
  condition: >
    evt.type in (rmdir, unlinkat) and
    container.name = "taaf_nextcloud" and
    fs.path.name startswith /var/www/html/data/admin.cloud.af/files/ and
    not fs.path.name contains ".ocdata"
  output: >
    [TAAF-NEXTCLOUD] Suppression de dossier Nextcloud détectée
    (user=%user.name folder=%fs.path.name
    container=%container.name proc=%proc.name cmd=%proc.cmdline)
  priority: WARNING
  tags: [nextcloud, folder, deletion, file_operation]
```
Cette détection permet d’identifier rapidement des suppressions anormales de données,
qu’elles soient accidentelles ou malveillantes, et constitue un indicateur pertinent
dans le cadre de la supervision de l’application Nextcloud.


=== Surveillance de la base de données PostgreSQL

La base de données PostgreSQL constitue un composant critique de l’infrastructure, car elle héberge les données applicatives de Nextcloud. Une compromission de ce service pourrait entraîner une fuite ou une altération des données stockées. Pour cette raison, des règles Falco spécifiques ont été développées afin de surveiller les comportements anormaux liés au service PostgreSQL.

Ces règles permettent de détecter :
- l’accès interactif à un conteneur en dehors des procédures normales d’administration ;
- l’exécution de commandes système potentiellement dangereuses ;
- des tentatives d’élévation de privilèges.

Un exemple de règle mise en place permet de détecter l’ouverture d’un shell Bash au sein du conteneur PostgreSQL, un comportement généralement non attendu en fonctionnement normal :

```yaml
- rule: Shell in PostgreSQL Container
  desc: Détection d'accès shell dans le conteneur PostgreSQL
  condition: >
    evt.type in (execve, execveat) and
    evt.dir = "<" and
    proc.tty != 0 and
    proc.name in (sh, bash, zsh, csh, fish) and
    container.name = "taaf_postgres"
  output: >
    [TAAF-POSTGRES] SHELL détecté dans PostgreSQL
    (user=%user.name proc=%proc.name container=%container.name cmd=%proc.cmdline)
  priority: CRITICAL
  tags: [database, shell, intrusion]
```

Ce type de détection permet d’identifier rapidement une utilisation anormale du conteneur
PostgreSQL et constitue un indicateur fort d’une compromission potentielle du service.


=== Détection d’actions système et accès shell non autorisés

Des règles orientées système ont également été mises en place afin de détecter des comportements suspects au niveau de l’hôte, tels que l’ouverture de sessions shell non autorisées dans les conteneurs ou l’exécution de commandes sensibles.

Ces règles permettent de détecter :
- l’accès interactif à un conteneur en dehors des procédures normales d’administration ;
- l’exécution de commandes système potentiellement dangereuses ;
- des tentatives d’élévation de privilèges.


Ce type de détection est particulièrement utile pour identifier une compromission précoce ou une mauvaise utilisation des conteneurs.

L’ensemble de ces règles permet de couvrir des scénarios d’attaque réalistes et de renforcer
la visibilité sur les comportements anormaux au sein des conteneurs et du système hôte.


== Tests et validation des règles Falco

Afin de vérifier le bon fonctionnement des règles Falco personnalisées, plusieurs tests
ont été réalisés sur l’infrastructure. Ces tests consistent à provoquer volontairement des
actions correspondant aux scénarios de détection définis, afin de s’assurer que les
événements sont correctement détectés, remontés et exploitables via la stack
d’observabilité.

Les tests ont été réalisés de manière contrôlée, directement sur les conteneurs et les
machines supervisées, en simulant des comportements réalistes pouvant survenir en
situation normale ou en cas d’incident de sécurité.

=== Méthodologie de test

La validation des règles Falco repose sur l’exécution d’actions ciblées correspondant aux
conditions définies dans les règles de détection. Pour chaque scénario, une action unique
est réalisée afin de provoquer l’alerte attendue, puis la détection est vérifiée à l’aide des
journaux Falco et de la visualisation dans Grafana.

=== Test des règles Nextcloud : création de dossier

En complément de la détection de suppression de dossiers, un test a été réalisé afin de
valider la règle Falco détectant la création de dossiers dans l’environnement Nextcloud.
Ce type d’action peut correspondre à un usage légitime, mais également à une activité
automatisée ou anormale en cas de compromission.

*Action réalisée :*
```bash
docker exec -it taaf_nextcloud mkdir /var/www/html/data/admin.cloud.af/files/test_creation
```

*Résultat attendu :*
Déclenchement d’une alerte Falco signalant la création d’un dossier dans l’arborescence de
données Nextcloud.

*Résultat observé :*

Dans le fichier `/var/log/falco.log`, l’événement est enregistré au format JSON, tel que
configuré dans Falco. L’extrait ci-dessous met en évidence les informations essentielles
de l’alerte générée :

```json
{
  "rule": "Nextcloud Folder Creation",
  "priority": "Warning",
  "output": "[TAAF-NEXTCLOUD] Création de dossier Nextcloud détectée",
  "container.name": "taaf_nextcloud",
  "proc.name": "mkdir",
  "fs.path.name": "/var/www/html/data/admin.cloud.af/files/test_creation",
  "user.name": "root"
}

```

#figure(
image("./img/falco-nextcloud-create-alert.png", width: 100%),
caption: [Alerte Falco détectant la création d’un dossier dans Nextcloud],
)

=== Test des règles Nextcloud : suppression de dossier

En complément du test de création de dossier, un test a été réalisé afin de valider la règle
Falco détectant la suppression de dossiers dans l’environnement Nextcloud. Ce type
d’action peut être légitime, mais peut également indiquer une suppression massive ou
malveillante de données en cas de compromission.

*Action réalisée :*
```bash
docker exec -it taaf_nextcloud rm -rf /var/www/html/data/admin.cloud.af/files/test_creation
```

*Résultat attendu :*
Déclenchement d’une alerte Falco signalant la suppression d’un dossier dans
l’arborescence de données Nextcloud.

*Résultat observé :*

Dans le fichier /var/log/falco.log, l’événement est enregistré au format JSON, tel que
configuré dans Falco. L’extrait ci-dessous met en évidence les informations essentielles
de l’alerte générée :

```json
{
  "rule": "Nextcloud Folder Deletion",
  "priority": "Warning",
  "output": "[TAAF-NEXTCLOUD] Suppression de dossier Nextcloud détectée",
  "container.name": "taaf_nextcloud",
  "proc.name": "rm",
  "fs.path.name": "/var/www/html/data/admin.cloud.af/files/test_creation",
  "user.name": "root"
}
```

#figure(
image("./img/falco-nextcloud-delete-alert.png", width: 100%),
caption: [Alerte Falco détectant la suppression d’un dossier dans Nextcloud],
)

=== Test des règles PostgreSQL : accès shell non autorisé

La base de données PostgreSQL étant un composant critique de l’infrastructure, un test a
été réalisé afin de valider la règle Falco détectant l’ouverture d’un shell interactif au
sein du conteneur PostgreSQL. Ce type de comportement n’est pas attendu en
fonctionnement normal et peut indiquer une compromission du service.

*Action réalisée :*
```bash
docker exec -it taaf_postgres bash
```

*Résultat attendu :*
Déclenchement d’une alerte Falco de niveau CRITICAL signalant l’ouverture d’un shell dans
le conteneur PostgreSQL.

*Résultat observé :*

Dans le fichier /var/log/falco.log, l’événement est enregistré au format JSON, tel que
configuré dans Falco. L’extrait ci-dessous met en évidence les informations essentielles
de l’alerte générée :

```json
{
  "rule": "Shell in PostgreSQL Container",
  "priority": "Critical",
  "output": "[TAAF-POSTGRES] SHELL détecté dans PostgreSQL",
  "container.name": "taaf_postgres",
  "proc.name": "bash",
  "user.name": "root"
}
```

#figure(
image("./img/falco-postgres-shell-alert.png", width: 100%),
caption: [Alerte Falco détectant un accès shell au conteneur PostgreSQL],
)

=== Test des règles PostgreSQL : accès au fichier de configuration

Un second test a été réalisé afin de valider la règle Falco détectant l’accès aux fichiers de
configuration critiques du service PostgreSQL. Ces fichiers contiennent des paramètres
sensibles influençant le comportement du service et ne sont normalement consultés ou
modifiés que lors d’opérations d’administration planifiées.

*Action réalisée :*
```bash
docker exec taaf_postgres cat /var/lib/postgresql/data/postgresql.conf
```

*Résultat attendu :*
Déclenchement d’une alerte Falco signalant l’accès à un fichier de configuration critique
du service PostgreSQL.

*Résultat observé :*

Dans le fichier /var/log/falco.log, l’événement est enregistré au format JSON, tel que
configuré dans Falco. L’extrait ci-dessous met en évidence les informations essentielles
de l’alerte générée :

```json
{
  "rule": "PostgreSQL Config Access",
  "priority": "Critical",
  "output": "[TAAF-POSTGRES] Accès config PostgreSQL",
  "container.name": "taaf_postgres",
  "fd.name": "/var/lib/postgresql/data/postgresql.conf",
  "user.name": "root"
}
```

#figure(
image("./img/falco-postgres-config-alert.png", width: 100%),
caption: [Alerte Falco détectant l’accès au fichier de configuration PostgreSQL],
)

=== Test des règles système : accès à un fichier sensible

Dans le cadre de la supervision du système hôte, un test a été réalisé afin de valider la
règle Falco détectant l’accès à des fichiers sensibles du système, tels que le fichier
`/etc/shadow`. Ce fichier contient des informations critiques liées à l’authentification
des utilisateurs et ne doit être consulté que dans des contextes strictement maîtrisés.

*Action réalisée :*
```bash
sudo cat /etc/shadow
```

*Résultat attendu :*
Déclenchement d’une alerte Falco signalant l’accès à un fichier sensible sur l’hôte.

*Résultat observé :*

Dans le fichier /var/log/falco.log, l’événement est enregistré au format JSON, tel que
configuré dans Falco. L’extrait ci-dessous met en évidence les informations essentielles
de l’alerte générée :

```json
{
  "rule": "Host Sensitive File Access (Untrusted)",
  "priority": "Warning",
  "output": "[TAAF] Accès fichier sensible sur l'hôte",
  "fd.name": "/etc/shadow",
  "proc.name": "cat",
  "user.name": "root"
}
```

#figure(
image("./img/falco-host-sensitive-file-alert.png", width: 100%),
caption: [Alerte Falco détectant l’accès à un fichier sensible sur l’hôte],
)

=== Test des règles système : tentative d’escalade de privilèges

Un test a été réalisé afin de valider la règle Falco détectant les tentatives d’escalade de
privilèges sur le système hôte. Ce type de comportement peut indiquer une phase
d’exploitation ou de post-exploitation à la suite d’une compromission initiale.

*Action réalisée :*
```bash
sudo -s
```

*Résultat attendu :*

Déclenchement d’une alerte Falco de niveau CRITICAL signalant une tentative d’escalade de
privilèges sur le système.

*Résultat observé :*

Dans le fichier /var/log/falco.log, l’événement est enregistré au format JSON, tel que
configuré dans Falco. L’extrait ci-dessous met en évidence les informations essentielles
de l’alerte générée :

```json
{
  "rule": "Privilege Escalation Attempt",
  "priority": "Critical",
  "output": "[TAAF] Tentative d'escalade de privilèges",
  "proc.name": "sudo",
  "proc.cmdline": "sudo -s",
  "user.name": "root"
}
```

#figure(
image("./img/falco-privilege-escalation-alert.png", width: 100%),
caption: [Alerte Falco détectant une tentative d’escalade de privilèges sur l’hôte],
)

=== Conclusion de la phase de tests Falco

L’ensemble des tests réalisés a permis de valider le bon fonctionnement des règles Falco
personnalisées mises en place sur l’infrastructure. Les différents scénarios testés,
couvrant les applications conteneurisées (Nextcloud, PostgreSQL) ainsi que le système
hôte, ont correctement déclenché les alertes attendues, avec des niveaux de sévérité
adaptés à la criticité des actions détectées.

Les événements générés par Falco ont été enregistrés au format JSON, centralisés via la
stack d’observabilité et visualisés dans Grafana, facilitant leur analyse et leur
interprétation. Ces résultats confirment la pertinence des règles définies et la capacité
de Falco à détecter des comportements anormaux en temps réel.

Cette phase de validation constitue une base fiable pour la suite du projet, notamment
pour l’intégration des événements de sécurité dans une solution SIEM afin d’enrichir la
corrélation et l’analyse des incidents.

// =============================================================================
// PHASE 2 : WAZUH
// =============================================================================
= Phase 2 : SIEM centralisé avec Wazuh

Cette seconde phase du projet a pour objectif la mise en place d’un SIEM (Security
Information and Event Management) centralisé afin de collecter, corréler et analyser les
événements de sécurité issus de l’ensemble de l’infrastructure.

Contrairement à Falco, qui se concentre sur la détection en temps réel des comportements
anormaux au niveau du runtime des conteneurs et du système, Wazuh permet une vision
globale et centralisée de la sécurité. Il offre des mécanismes de corrélation avancés, une
gestion des incidents ainsi que des capacités d’alerte et de supervision adaptées à un
contexte SOC.

L’objectif de cette phase est donc de déployer la solution Wazuh, d’y intégrer les
différentes sources de logs (systèmes, applications et événements Falco), de mettre en
place des règles de corrélation personnalisées et de visualiser les alertes de sécurité à
l’aide de tableaux de bord dédiés.

== Présentation de Wazuh

Wazuh est une plateforme SIEM open source permettant la centralisation, l’analyse et la
corrélation des événements de sécurité issus de systèmes, d’applications et de services
réseau. Elle s’appuie sur des agents déployés sur les machines supervisées ainsi que sur
un serveur central chargé de l’analyse et de la corrélation des événements.

Wazuh offre notamment les fonctionnalités suivantes :
- Détection d’intrusion de type HIDS (Host-based Intrusion Detection System) ;
- Analyse et corrélation des journaux système et applicatifs ;
- Surveillance de l’intégrité des fichiers (*File Integrity Monitoring – FIM*) ;
- Évaluation de conformité et détection de mauvaises configurations ;
- Gestion des alertes et assistance à la réponse aux incidents.

== Déploiement de l’infrastructure Wazuh

=== Architecture Wazuh retenue

Dans le cadre de ce projet, Wazuh a été déployé selon une architecture dite *All-in-One*,
regroupant l’ensemble des composants de la solution sur une seule machine dédiée, nommée
TAAF-WAZUH-001.

Cette architecture comprend :
- le *Wazuh Manager*, chargé de la collecte, de l’analyse et de la corrélation des événements ;
- le *Wazuh Indexer*, basé sur OpenSearch, assurant le stockage et l’indexation des données ;
- le *Wazuh Dashboard*, permettant la visualisation des alertes et l’analyse des incidents.

Le choix d’une architecture All-in-One est adapté au contexte de la SAÉ et à
l’infrastructure disponible. Il permet de simplifier le déploiement tout en conservant
l’ensemble des fonctionnalités essentielles d’un SIEM centralisé.


=== Installation de Wazuh (All-in-One)

L’installation de Wazuh a été réalisée sur la machine dédiée TAAF-WAZUH-001, en
utilisant les scripts officiels fournis par l’éditeur. Ce choix garantit une installation
conforme aux bonnes pratiques et une compatibilité optimale entre les différents
composants de la solution.

L’installation comprend le déploiement automatique du Wazuh Manager, du Wazuh
Indexer et du Wazuh Dashboard. Les étapes principales de l’installation sont présentées
ci-dessous à titre illustratif, sans entrer dans les détails spécifiques de configuration.


```bash
# Téléchargement du script d'installation
curl -sO https://packages.wazuh.com/4.14/wazuh-install.sh

# Installation complète (Manager + Indexer + Dashboard)
sudo bash wazuh-install.sh -a
```

À l’issue de l’installation, l’interface web du Wazuh Dashboard est accessible via un
navigateur. La capture ci-dessous présente la page de connexion de l’interface, attestant
du bon déploiement et de la disponibilité du service.

#figure(
  image("./img/wazuh-login.png", width: 90%),
  caption: [Page de connexion du Wazuh Dashboard],
)

== Déploiement des agents Wazuh

=== Principe général de déploiement

L’installation des agents Wazuh sur les machines Linux de l’infrastructure a été réalisée
à l’aide des paquets officiels fournis par l’éditeur. Les commandes ci-dessous illustrent
la méthodologie générale utilisée pour l’installation et l’enrôlement d’un agent Wazuh
sur une machine hôte.

```bash
# Téléchargement et installation de l’agent Wazuh
wget https://packages.wazuh.com/4.x/apt/pool/main/w/wazuh-agent/wazuh-agent_4.14.2-1_amd64.deb

sudo WAZUH_MANAGER="192.168.5.6" dpkg -i ./wazuh-agent_4.14.2-1_amd64.deb

# Activation et démarrage de l’agent
sudo systemctl daemon-reload
sudo systemctl enable wazuh-agent
sudo systemctl start wazuh-agent
```
Les agents Wazuh ont pour rôle de collecter localement les journaux système, les
événements de sécurité et certaines informations d’intégrité, puis de les transmettre au
serveur Wazuh central pour analyse et corrélation.

Dans le cadre de cette infrastructure, les agents ont été déployés sur les machines
critiques afin d’assurer une visibilité cohérente sur l’ensemble des composants exposés
ou sensibles, tout en conservant une architecture simple et maintenable.

=== Agents Wazuh sur les machines virtuelles

Un agent Wazuh a été déployé sur la machine virtuelle TAAF-DOCKER-001, qui héberge les
conteneurs applicatifs. Cette machine constitue un point critique de l’infrastructure, car
elle exécute les services exposés aux utilisateurs et concentre une part importante des
événements de sécurité.

Un second agent a été installé sur la machine virtuelle TAAF-MONITORING-001, dédiée aux
services de supervision et d’observabilité. La surveillance de cette machine permet de
détecter des anomalies pouvant affecter la collecte, le stockage ou la visualisation des
événements de sécurité.

L’installation et l’enrôlement des agents sur ces deux machines reposent sur la même
méthodologie, à l’aide des paquets officiels Wazuh. Cette approche garantit une
configuration homogène et facilite la maintenance de l’infrastructure.

=== Agents Wazuh sur composants critiques (optionnel)

À titre complémentaire, des agents Wazuh ont été déployés de manière optionnelle sur
certains composants critiques de l’infrastructure, notamment le pare-feu pfSense et
l’hyperviseur Proxmox.

La supervision du pare-feu permet de centraliser les événements liés au filtrage réseau,
aux connexions entrantes et sortantes ainsi qu’aux tentatives d’accès non autorisées.
L’agent déployé sur l’hyperviseur Proxmox offre quant à lui une visibilité sur la couche de
virtualisation et les événements système liés à l’hébergement des machines virtuelles.

Ces déploiements ne sont pas indispensables au respect des objectifs principaux de la
SAÉ, mais renforcent la couverture de sécurité globale de l’infrastructure.

La capture ci-dessous présente la liste des agents Wazuh enrôlés sur le serveur central, illustrant la supervision des principales machines de l’infrastructure.

#figure(
  image("./img/wazuh-agents-list.png", width: 100%),
  caption: [Liste des agents Wazuh enregistrés sur le serveur central],
)

=== Agents Wazuh sur les conteneurs (optionnel)

#info-box(
  title: "Choix d’architecture pour la collecte des logs applicatifs",
  type: "info"
)[
Le déploiement d’agents Wazuh directement au sein des conteneurs applicatifs peut
apporter une visibilité fine sur certains événements internes. Toutefois, cette approche
introduit une complexité supplémentaire et s’éloigne des principes d’immutabilité et de
simplicité généralement recherchés dans des environnements conteneurisés.

Dans une optique plus proche des pratiques professionnelles, la solution retenue repose
principalement sur la collecte des journaux applicatifs via des volumes de logs exposés
par les conteneurs, puis analysés par l’agent Wazuh installé sur la machine hôte. Cette
méthode permet de centraliser les événements applicatifs sans modifier les images des
conteneurs ni multiplier les agents.

Associée à Falco pour la détection runtime des comportements anormaux, cette approche
offre un compromis efficace entre visibilité, maintenabilité et sécurité de
l’infrastructure.
]

== Collecte des alertes Falco par Wazuh

Dans le cadre de cette infrastructure, Falco est déployé nativement sur les machines
virtuelles TAAF-DOCKER-001 et TAAF-MONITORING-001. Les alertes générées par Falco sont
écrites localement dans le fichier `/var/log/falco.log`, au format JSON, conformément à
la configuration définie lors de la phase de déploiement.

Afin de centraliser ces alertes au sein du SIEM, le choix a été fait d’exploiter les
capacités natives de collecte de fichiers de logs offertes par l’agent Wazuh. Cette
approche permet une intégration simple et robuste des événements Falco, sans recourir à
des mécanismes de transmission réseau supplémentaires ni à l’installation d’agents
supplémentaires dans les conteneurs.

=== Normalisation des alertes Falco dans Wazuh

Avant la collecte des alertes Falco par l’agent Wazuh, une étape de normalisation a été
mise en place côté SIEM afin d’assurer une interprétation cohérente des événements de
sécurité.

Falco génère des alertes au format JSON, avec un champ `priority` indiquant le niveau de
sévérité (Info, Warning, Critical, etc.). Afin de traduire ces niveaux en alertes SIEM
exploitables, un fichier de règles personnalisé a été ajouté à la configuration de
Wazuh.

=== Règles Wazuh de classification des alertes Falco

Les règles ci-dessous permettent à Wazuh :
- d’identifier les événements Falco via le champ
  `output_fields.wazuh_integration = falco` ;
- d’associer chaque priorité Falco à un niveau d’alerte Wazuh adapté ;
- de générer des alertes homogènes et exploitables dans les tableaux de bord et les
  mécanismes d’alerte.

```xml
<group name="falco,">
  <rule id="100600" level="0">
    <decoded_as>json</decoded_as>
    <field name="output_fields.wazuh_integration">falco</field>
    <description>Falco: run-time security logs.</description>
    <options>no_full_log</options>
  </rule>

  <rule id="100601" level="4">
    <if_sid>100600</if_sid>
    <field name="priority">Info</field>
    <description>"Falco Alert - " $(output)</description>
  </rule>

  <rule id="100602" level="6">
    <if_sid>100600</if_sid>
    <field name="priority">Notice</field>
    <description>"Falco Alert - " $(output)</description>
  </rule>

  <rule id="100603" level="8">
    <if_sid>100600</if_sid>
    <field name="priority">Warning</field>
    <description>"Falco Alert - " $(output)</description>
  </rule>

  <rule id="100604" level="10">
    <if_sid>100600</if_sid>
    <field name="priority">Error</field>
    <description>"Falco Alert - " $(output)</description>
  </rule>

  <rule id="100605" level="12">
    <if_sid>100600</if_sid>
    <field name="priority">Critical</field>
    <description>"Falco Alert - " $(output)</description>
  </rule>

  <rule id="100606" level="14">
    <if_sid>100600</if_sid>
    <field name="priority">Alert</field>
    <description>"Falco Alert - " $(output)</description>
  </rule>

  <rule id="100607" level="16">
    <if_sid>100600</if_sid>
    <field name="priority">Emergency</field>
    <description>"Falco Alert - " $(output)</description>
  </rule>
</group>
```

Ces règles permettent de garantir une cohérence entre les priorités définies dans Falco
et les niveaux d’alerte utilisés par le SIEM, facilitant ainsi la corrélation, la
priorisation des incidents et la mise en place d’alertes automatiques.

#info-box(
  title: "Intégration Falco–Wazuh orientée SOC",
  type: "success"
)[
La mise en correspondance des priorités Falco avec les niveaux d’alerte Wazuh permet
d’intégrer efficacement les alertes runtime dans une logique SIEM. Cette approche
s’inscrit dans une démarche SOC, en facilitant la priorisation des incidents et leur
exploitation opérationnelle.
]

=== Configuration de l’agent Wazuh pour la collecte des logs Falco

La collecte des alertes Falco est réalisée par l’ajout d’une entrée dédiée dans le fichier
de configuration de l’agent Wazuh `/var/ossec/etc/ossec.conf`. Cette configuration permet
à l’agent de prendre en charge le fichier de log Falco au format JSON.

```xml
<ossec_config>
  <localfile>
    <log_format>json</log_format>
    <location>/var/log/falco.log</location>
  </localfile>
</ossec_config>
```
Une fois cette configuration appliquée et l’agent Wazuh redémarré, les alertes Falco sont
automatiquement collectées et visibles dans l’interface Wazuh, au même titre que les
autres événements de sécurité de l’infrastructure.

#info-box(
  title: "Gestion des droits d’accès aux fichiers de logs",
  type: "info"
)[
Les droits d’accès au fichier `/var/log/falco.log` ont été vérifiés afin de garantir sa
lecture par l’agent Wazuh. Lorsque nécessaire, les permissions ont été ajustées pour
assurer la collecte correcte des alertes Falco, tout en respectant les principes de
sécurité du système.
]

== Règles de corrélation Wazuh personnalisées

Dans le cadre de l’intégration des alertes Falco au sein du SIEM, des règles de corrélation
personnalisées ont été définies dans le fichier `local_rules.xml`. Ces règles s’appuient
directement sur les alertes Falco collectées par Wazuh afin de qualifier les événements de
sécurité et de les adapter au contexte applicatif de l’infrastructure.


=== Principe général des règles personnalisées

Les règles de corrélation Wazuh permettent d’enrichir l’analyse des alertes Falco en :
- élevant la gravité de certains événements critiques ;
- distinguant les actions légitimes des comportements suspects ;
- regroupant des événements techniques sous une logique d’incident de sécurité.

Cette approche permet de transformer des alertes runtime générées par Falco en incidents
de sécurité exploitables dans un contexte SIEM.

=== Détection d’exécution de commandes suspectes dans Nextcloud

La règle suivante permet d’identifier l’exécution de commandes ou l’ouverture de shells
au sein du conteneur Nextcloud, un comportement généralement non attendu en
fonctionnement normal et pouvant indiquer une compromission applicative.

```xml
<rule id="100651" level="13">
  <if_sid>100605</if_sid>
  <field name="rule">Shell.*Nextcloud Container|Suspicious Command in Nextcloud</field>
  <description>TAAF: Exécution de commande suspecte dans Nextcloud</description>
</rule>
```

#figure(
  image("./img/wazuh-suspicious-commande.png", width: 110%),
  caption: [Alerte Wazuh déclenchée : Suspicious Command],
)

=== Détection de modification du fichier de configuration Nextcloud

Le fichier `config.php` constitue un élément critique de la configuration de
l’application Nextcloud. Toute modification non prévue de ce fichier peut indiquer une
tentative de prise de contrôle ou de persistance.

```xml
<rule id="100652" level="13">
  <if_sid>100605</if_sid>
  <field name="rule">Nextcloud Config Modification</field>
  <description>TAAF: Modification suspecte de config.php</description>
</rule>
```
#figure(
  image("./img/wazuh-modif-php.png", width: 110%),
  caption: [Alerte Wazuh déclenchée : Nextcloud Config Modification],
)

=== Détection de création de fichier PHP suspect dans Nextcloud

La création de fichiers PHP dans l’arborescence de Nextcloud peut être le signe de la mise
en place d’un webshell ou d’un mécanisme de persistance par un attaquant. Une règle de
corrélation spécifique permet de mettre en évidence ce type de comportement.

```xml
<rule id="100653" level="15">
  <if_sid>100605</if_sid>
  <field name="rule">Nextcloud Suspicious PHP File Creation</field>
  <description>TAAF: Création fichier PHP suspect - Possible webshell</description>
</rule>
```

#figure(
  image("./img/wazuh-fichier-php.png", width: 110%),
  caption: [Alerte Wazuh déclenchée : Nextcloud Suspicious PHP File],
)

En complément de ces règles, d’autres mécanismes ont été mis en place dans le fichier
`local_rules.xml`, notamment :
- la gestion des événements légitimes (healthchecks, processus autorisés) afin de réduire
  le bruit ;
- la détection d’accès à des fichiers système sensibles ;
- des mécanismes de corrélation multi-événements permettant d’identifier des chaînes
  d’attaque plus complexes.

Ces règles complémentaires ont été utilisées dans le cadre des scénarios d’incident
analysés, sans être détaillées exhaustivement dans ce rapport.

#info-box(
  title: "Apport des règles Wazuh personnalisées",
  type: "success"
)[
Les règles de corrélation personnalisées permettent d’exploiter efficacement les alertes
Falco au sein du SIEM. Elles apportent une lecture orientée incident des événements
détectés et facilitent leur analyse dans le cadre du rapport d’incident réalisé.
]

=== Extension de la corrélation Wazuh à des composants critiques (pfSense et Proxmox)

En complément des règles de corrélation appliquées aux alertes Falco et aux services
applicatifs, des règles spécifiques ont également été définies pour certains composants
critiques de l’infrastructure, notamment le pare-feu pfSense et l’hyperviseur Proxmox.

Ces règles, mises en place à titre complémentaire, permettent d’étendre la supervision
aux couches réseau et virtualisation de l’infrastructure. Elles contribuent à améliorer
la visibilité globale sur les événements de sécurité, en particulier les activités liées
au filtrage réseau, aux connexions entrantes et sortantes, ainsi qu’aux opérations
d’administration sur l’hyperviseur.

L’intégration de pfSense et Proxmox au sein du SIEM ne faisait pas partie des exigences
initiales de la SAÉ. Elle s’inscrit toutefois dans une démarche d’amélioration continue
et de rapprochement avec les pratiques rencontrées dans un environnement SOC réel.

Les règles de corrélation associées à ces composants sont disponibles dans le répertoire
`config/wazuh` fourni avec le rendu du projet. Elles n’ont pas été détaillées
exhaustivement dans ce rapport, l’accent ayant été mis sur les règles applicatives et
les scénarios d’incident principaux.

#info-box(
  title: "Extension hors périmètre pédagogique",
  type: "info"
)[
L’ajout de règles de corrélation pour pfSense et Proxmox permet d’élargir la supervision
à la couche réseau et à la couche de virtualisation. Cette extension, bien que facultative,
renforce la cohérence globale de l’architecture SIEM sans être indispensable à la
validation des objectifs de la SAÉ.
]

== Configuration du dashboard Wazuh

Un tableau de bord de supervision a été configuré dans Wazuh afin de centraliser
les alertes issues des agents et des règles de corrélation personnalisées.
L’objectif est d’obtenir une vue opérationnelle de l’état de sécurité de
l’infrastructure, pour faciliter l’analyse et la priorisation des actions.

Ce dashboard, nommé *TAAF_SECURITY*, regroupe les indicateurs nécessaires à une
première analyse SOC : volume d’alertes, répartition par criticité, règles les
plus déclenchées et disponibilité des agents.

#figure(
  image("./img/wazuh-dashboard-taaf-security.png", width: 100%),
  caption: [Dashboard Wazuh – Vue globale de la sécurité],
)


=== Top des règles déclenchées

#figure(
  image("./img/wazuh-top-rules.png", width: 100%),
  caption: [Les 10 règles les plus déclenchées],
)

Cette visualisation présente les règles Wazuh les plus fréquemment déclenchées sur la période observée.
Elle permet d’identifier les comportements récurrents, les composants les plus bruyants et les règles à ajuster afin de réduire le bruit.

Sur notre période, la règle *INFO: Healthcheck Nextcloud (légitime)* est largement dominante avec 91 418 déclenchements (rule_id 100658). 
Cela confirme une forte activité applicative et une collecte efficace, mais aussi la présence d’un volume important d’événements attendus qui peut masquer les alertes plus critiques. 

Les règles personnalisées restent néanmoins visibles : *TAAF : Accès fichier système sensible dans Nextcloud* totalise 4 360 événements (rule_id 100655) et *TAAF : Exécution de commande suspecte dans Nextcloud* 1 018 événements (rule_id 100651).

Dans une logique SOC, il est pertinent de filtrer ou de baisser la priorité des healthchecks dans les vues opérationnelles afin de mieux mettre en avant les alertes à forte valeur sécurité.

#figure(
  table(
    columns: 3,
    [Règle], [rule_id], [Count],
    [INFO: Healthcheck Nextcloud (légitime)], [100658], [91 418],
    [TAAF : Accès fichier système sensible dans Nextcloud], [100655], [4 360],
    [TAAF : Exécution de commande suspecte dans Nextcloud], [100651], [1 018], 
  ),
  caption: [Extrait du top des règles Wazuh observées],
)

=== Timeline des alertes

#figure(
  image("./img/wazuh-alert-timeline.png", width: 100%),
  caption: "Timeline des alertes"
)

Le graphique temporel montre un pic important d’alertes au début de la période, suivi d’une baisse nette et d’une stabilisation à un niveau faible, avec un léger regain en fin de période.
Ce comportement est cohérent avec une phase de tests (génération volontaire d’événements) puis un fonctionnement plus nominal.
Cette vue est utile pour recaler la chronologie d’un incident et vérifier l’effet d’un tuning (baisse du bruit après ajustements).

=== Répartition des événements par priorité

#figure(
  image("./img/wazuh-events-priority.png", width: 100%),
  caption: "Événements par priorité"
)

Ce diagramme circulaire présente la distribution des alertes selon leur niveau de gravité.
On observe une majorité d’événements de niveaux faibles (3/4) et une part plus réduite de niveaux élevés (12/13), généralement associés à des alertes plus critiques.
Dans notre contexte, cela reste cohérent : beaucoup d’événements informatifs liés à l’activité applicative (ex. healthchecks) et un volume plus faible d’alertes issues de scénarios simulés et de règles de corrélation personnalisées.

#info-box(
  title: [Point de vue SOC (réduction du bruit)],
  type: "warning",
  [Le dashboard met en évidence un volume très important d’événements attendus (ex. healthchecks). Dans une logique SOC, il est pertinent de les filtrer dans les vues opérationnelles et/ou d’ajuster leur niveau afin de mettre en avant les alertes à plus forte valeur sécurité.]
) 

=== Agents actifs

#figure(
  image("./img/wazuh-agents-actifs.png", width: 100%),
  caption: "Agents actifs"
)


Ce panneau affiche le nombre d’agents connectés et actifs. Il permet de valider :
- la bonne remontée des événements depuis les machines critiques ;
- l’absence de “zone aveugle” dans le périmètre supervisé ;
- la stabilité de la chaîne de collecte (agent → manager → indexer → dashboard). 

== Alertes automatiques Discord (Wazuh)

Afin d’améliorer la réactivité et de rapprocher la supervision d’un fonctionnement SOC, des alertes automatiques ont été mises en place depuis Wazuh vers Discord via le mécanisme d’intégrations du manager.  
L’objectif est de recevoir en temps réel les événements les plus pertinents dans des canaux dédiés (Falco, authentification, et alertes de niveau ≥ 10), sans dépendre d’une consultation manuelle du dashboard.

=== Déploiement de l’intégration custom

Une intégration personnalisée a été utilisée pour publier les alertes Wazuh vers Discord à l’aide d’un webhook.  
Les deux fichiers `custom-discord` et `custom-discord.py` ont été déposés sur le serveur Wazuh dans le répertoire `/var/ossec/integrations/`, puis rendus exécutables avec les droits adaptés (`root:wazuh`, permissions d’exécution).

```bash
sudo cp custom-discord custom-discord.py /var/ossec/integrations/
sudo chmod 750 /var/ossec/integrations/custom-*
sudo chown root:wazuh /var/ossec/integrations/custom-*
```
=== Configuration Discord

Côté Discord, un canal dédié aux alertes Wazuh a été créé afin de centraliser les notifications de sécurité et de faciliter le suivi en temps réel.
Un webhook a ensuite été configuré sur ce canal, puis l’URL correspondante a été récupérée afin d’être utilisée côté serveur Wazuh pour l’envoi automatique des alertes.

#figure(
image("./img/discord-webhook-creation.png", width: 100%),
caption: [Création d’un webhook Discord pour un canal d’alertes],
)

#info-box(
  title: [Différents canaux Discord],
  type: "info",
)[
À titre d’amélioration personnelle (non demandée initialement), il est également possible de créer plusieurs canaux et webhooks afin de séparer les alertes par thématique (ex. Falco, authentifications, niveau élevé) et de réduire le bruit opérationnel.
]
 

=== Configuration Wazuh (ossec.conf)

La configuration a été ajoutée dans '/var/ossec/etc/ossec.conf' sous forme de plusieurs
blocs integration. Chaque bloc pointe vers le même script (custom-discord), mais
applique un critère différent (group ou level) afin d’alimenter un canal Discord
spécifique.

```xml
<!-- Canal Discord : alertes Falco uniquement -->
<integration>
  <name>custom-discord</name>
  <hook_url>https://discord.com/api/webhooks/XXXXXXX</hook_url>
  <group>falco</group>
  <alert_format>json</alert_format>
</integration>

<!-- Canal Discord : alertes d'authentification -->
<integration>
  <name>custom-discord</name>
  <hook_url>https://discord.com/api/webhooks/XXXXXXXXXX</hook_url>
  <group>authentication_failed,authentication_success</group>
  <alert_format>json</alert_format>
</integration>

<!-- Canal Discord : alertes niveau >= 10 -->
<integration>
  <name>custom-discord</name>
  <hook_url>https://discord.com/api/webhooks/XXXXXXXXX6</hook_url>
  <level>10</level>
  <alert_format>json</alert_format>
</integration>
```

Le choix de séparer les alertes par canaux permet une lecture plus rapide et une priorisation opérationnelle : un canal “niv-10” pour les alertes à traiter en priorité, et des canaux thématiques pour Falco et l’authentification.

#info-box(
title: [Remarque (doublons possibles)],
type: "warning",
[Le canal “niveau ≥ 10” peut potentiellement recevoir certaines alertes déjà envoyées dans les canaux thématiques (Falco / authentification) si ces alertes ont un niveau supérieur ou égal à 10. Ce comportement est acceptable dans notre contexte, car il permet de conserver à la fois une vue priorisée (niv-10) et une vue thématique.]
)

=== Application et validation

Après modification du fichier de configuration, le service Wazuh Manager a été redémarré afin de prendre en compte les intégrations.

```bash
sudo systemctl restart wazuh-manager
```
Les alertes ont ensuite été observées directement dans Discord, confirmant le bon fonctionnement de la chaîne “détection → corrélation → notification”.

#figure(
image("./img/discord-alert-example.png", width: 90%),
caption: [Exemple d’alerte Wazuh reçue dans un canal Discord],
)

= Conclusion 

Ce projet réalisé dans le cadre de la SAÉ5.Cyber.03 a permis de concevoir, déployer et valider
une infrastructure complète de supervision et de sécurité défensive, combinant détection
d’intrusion en temps réel et corrélation centralisée des événements de sécurité.

La mise en place de Falco a apporté une visibilité fine sur le comportement runtime des
conteneurs, permettant de détecter rapidement des actions anormales telles que des accès
shell non autorisés, des modifications de fichiers sensibles ou des opérations suspectes sur
les données de l’application Nextcloud. L’intégration de ces alertes dans la stack
d’observabilité (Loki et Grafana) a facilité leur exploitation et leur analyse en temps réel.

En complément, le déploiement du SIEM Wazuh a permis de centraliser les journaux de sécurité
issus des différentes machines de l’infrastructure, d’appliquer des règles de corrélation
personnalisées et de mettre en place des alertes automatiques. Cette approche renforce la
capacité de détection et d’analyse des incidents, en offrant une vision globale et structurée
de l’état de sécurité du système d’information.

Enfin, l’infrastructure déployée constitue une base solide et évolutive pour une supervision
de sécurité plus avancée, pouvant être enrichie par des mécanismes supplémentaires
d’automatisation, de réponse aux incidents et d’optimisation des règles de détection.


= Axes d’amélioration et perspectives

Malgré les résultats satisfaisants obtenus, plusieurs axes d’amélioration peuvent être
envisagés afin d’optimiser la sécurité et la supervision de l’infrastructure.

Un premier axe concerne l’affinage progressif des règles Falco et Wazuh. Une exploitation
sur une période plus longue permettrait de réduire davantage les faux positifs et d’améliorer
la pertinence des alertes en fonction des usages réels de l’infrastructure et du comportement
normal des services supervisés.

Un autre axe d’amélioration porte sur le renforcement du filtrage réseau au niveau des
machines. La mise en place et le durcissement de règles de pare-feu locales à l’aide de
l’outil UFW permettraient de restreindre l’accès à certains ports et services en fonction des
machines autorisées, réduisant ainsi la surface d’attaque et limitant les communications non
nécessaires entre les composants de l’infrastructure.

L’intégration d’un mécanisme de réponse automatique aux incidents (SOAR) constitue
également une perspective d’évolution intéressante. Certaines alertes critiques pourraient
déclencher automatiquement des actions telles que l’isolement d’un conteneur, la
désactivation d’un compte compromis ou l’envoi de notifications enrichies aux équipes de
sécurité.

Par ailleurs, l’extension de la collecte des événements à d’autres composants de
l’infrastructure, tels que les services d’authentification, les équipements réseau ou des
journaux applicatifs plus détaillés, permettrait d’améliorer la corrélation des événements et
la détection de scénarios d’attaque plus complexes.

Enfin, dans un contexte de déploiement à plus grande échelle, une architecture Wazuh
distribuée ainsi qu’un dimensionnement matériel plus important seraient nécessaires afin de
garantir la haute disponibilité, la performance et la résilience du SIEM.

== Compétences acquises

#figure(
  table(
    columns: 2,
    [*Domaine*], [*Compétences développées*],
    [Détection], [Création de règles Falco, détection runtime, File Integrity Monitoring (FIM)],
    [SIEM], [Déploiement et administration de Wazuh (Manager, Indexer, Dashboard, Agents)],
    [Observabilité], [Centralisation des logs avec Loki, visualisation Grafana, requêtes LogQL, conception de dashboards],
    [Incident Response], [Analyse forensique des événements, corrélation des alertes, Active Response],
    [DevSecOps], [Conteneurisation avec Docker, automatisation, Infrastructure as Code],
  ),
  caption: [Compétences développées durant la SAÉ],
)

== Points clés

- La mise en œuvre d’une approche de *défense en profondeur* reposant sur deux stacks
  complémentaires (observabilité et SIEM) permet une meilleure visibilité sur les
  événements de sécurité.

- L’utilisation de *règles personnalisées*, adaptées au contexte applicatif et aux usages
  réels de l’infrastructure, est essentielle pour réduire le bruit et limiter les faux positifs.

- L’*automatisation partielle de la réponse aux incidents* contribue à réduire
  significativement le temps moyen de détection et de réaction (MTTR).

- La *corrélation d’événements multi-sources* améliore la détection de scénarios
  d’attaque complexes et facilite l’analyse des incidents de sécurité.

Ce projet constitue une base technique et méthodologique solide pour une poursuite
d’études ou une insertion professionnelle dans le domaine de la cybersécurité, notamment
au sein d’un SOC en tant qu’analyste sécurité ou ingénieur sécurité.

// =============================================================================
// GLOSSAIRE
// =============================================================================

#glossaire((
  ("SIEM", "Security Information and Event Management – Solution de centralisation, de corrélation et d’analyse des événements de sécurité"),
  ("SOC", "Security Operations Center – Centre opérationnel chargé de la supervision, de la détection et de la réponse aux incidents de sécurité"),
  ("FIM", "File Integrity Monitoring – Mécanisme de surveillance permettant de détecter les modifications non autorisées de fichiers sensibles"),
  ("CTI", "Cyber Threat Intelligence – Ensemble des informations et analyses relatives aux menaces et acteurs malveillants"),
  ("SOAR", "Security Orchestration, Automation and Response – Approche visant à automatiser et orchestrer la réponse aux incidents de sécurité"),
  ("MTTD", "Mean Time To Detect – Temps moyen nécessaire pour détecter un incident de sécurité"),
  ("MTTR", "Mean Time To Respond – Temps moyen nécessaire pour répondre à un incident de sécurité"),
  ("IDS", "Intrusion Detection System – Système permettant de détecter des activités suspectes ou malveillantes sur un hôte ou un réseau"),
  ("Syscall", "System Call – Appel système permettant à un programme d’interagir avec le noyau du système d’exploitation"),
  ("Webshell", "Script malveillant déployé sur un serveur web permettant à un attaquant d’exécuter des commandes à distance"),
  ("Runtime Security", "Approche de sécurité visant à surveiller le comportement des applications et des conteneurs durant leur exécution"),
  ("Corrélation", "Processus consistant à analyser et à relier plusieurs événements afin d’identifier un incident ou un scénario d’attaque"),
))

// =============================================================================
// PAGE DE GARDE FINALE
// =============================================================================

#page-garde-finale(
  logo-gauche: "../img/UR_LOGO_2025_BLEU.jpg",
  logo-centre: "../img/logo-IUT-departements_RT.png",
  logo-droite: "../img/MESRE_RVB.png",
  nom: "Johan Lebon & Jeremie Montegu",
  email: "johan.lebon@rt-iut.re | j.montegu@rt-iut.re",
  adresse: "IUT de La Réunion - Département R&T\n40 avenue de Soweto, 97410 Saint-Pierre",
)