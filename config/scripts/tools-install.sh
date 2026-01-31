#!/bin/bash

# Nom du script : install_dev_tools.sh
# Description : Script pour installer Git, Docker et Tree sur Debian.
# Note : Ce script utilise les dépôts Docker pour Debian. Pour Ubuntu,
#        modifier les URLs vers /linux/ubuntu/ dans les sections Docker.

# --- Vérification des privilèges root ---
if [ "$(id -u)" -ne 0 ]; then
  echo "Ce script doit être exécuté avec des privilèges root. Utilisez 'sudo bash install_dev_tools.sh'."
  exit 1
fi

echo "--- Mise à jour des paquets existants ---"
apt update
apt upgrade -y

echo "--- Installation de Git ---"
apt install git -y

echo "--- Installation de Tree ---"
apt install tree -y

echo "--- Installation de Docker ---"
# Désinstallation des versions précédentes de Docker si elles existent
for pkg in docker.io docker-doc docker-compose podman-docker containerd runc; do
  apt remove $pkg -y
done

# Ajout du dépôt GPG officiel de Docker
apt update
apt install ca-certificates curl gnupg -y
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg

# Ajout du dépôt Docker à APT sources
echo \
  "deb [arch="$(dpkg --print-architecture)" signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian \
  "$(. /etc/os-release && echo "$VERSION_CODENAME")" stable" | \
  tee /etc/apt/sources.list.d/docker.list > /dev/null

# Installation des paquets Docker Engine
apt update
apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin -y

# --- Vérification de l'installation ---
echo "--- Vérification des installations ---"
git --version
tree --version
docker --version

echo "--- Installation terminée ! ---"