#!/bin/bash

# Nom du script : setup_initial_server.sh

# --- Vérification des privilèges root ---
if [ "$(id -u)" -ne 0 ]; then
  echo "Ce script doit être exécuté avec des privilèges root."
  echo "Veuillez utiliser : sudo bash $(basename "$0")"
  exit 1
fi

echo "--- Démarrage de la configuration initiale du serveur ---"

# --- 1. Définition des utilisateurs et des clés SSH ---
echo "--- Configuration de l'utilisateur local ---"
read -p "Entrez le nom de votre utilisateur local (ex: tech-taaf): " USERNAME
if [ -z "$USERNAME" ]; then
    echo "ERREUR : Le nom d'utilisateur ne peut pas être vide. Exiting."
    exit 1
fi

echo "Génération d'une clé SSH ed25519 sans passphrase pour l'utilisateur '$USERNAME'..."
HOME_DIR="/home/$USERNAME"
SSH_KEY_PATH="$HOME_DIR/.ssh/id_ed25519"

echo "Création de l'utilisateur '$USERNAME'..."
if id "$USERNAME" &>/dev/null; then
    echo "L'utilisateur '$USERNAME' existe déjà. Ignoré."
else
    useradd -m -s /bin/bash "$USERNAME"
    if [ $? -eq 0 ]; then
        echo "Utilisateur '$USERNAME' créé."
    else
        echo "ERREUR : Impossible de créer l'utilisateur '$USERNAME'. Exiting."
        exit 1
    fi
fi

echo "Ajout de l'utilisateur '$USERNAME' aux groupes 'users' et 'admin'..."
usermod -aG users "$USERNAME"
usermod -aG admin "$USERNAME" # Sur Debian/Ubuntu, 'admin' ou 'sudo' donne les privilèges sudo

echo "Configuration de '$USERNAME' pour 'sudo' sans mot de passe..."
# Ajout de la règle NOPASSWD pour l'utilisateur dans sudoers.d
echo "$USERNAME ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/90-$USERNAME-nopasswd"
chmod 0440 "/etc/sudoers.d/90-$USERNAME-nopasswd"
echo "Règle sudo NOPASSWD configurée pour '$USERNAME'."


# Génération de la clé SSH ed25519 sans passphrase
mkdir -p "$HOME_DIR/.ssh"
chown "$USERNAME:$USERNAME" "$HOME_DIR/.ssh"
chmod 700 "$HOME_DIR/.ssh"

# Génération de la clé SSH avec ssh-keygen
sudo -u "$USERNAME" ssh-keygen -t ed25519 -f "$SSH_KEY_PATH" -N "" -C "$USERNAME@$(hostname)"
if [ $? -eq 0 ]; then
    echo "Clé SSH ed25519 générée avec succès pour '$USERNAME'."
    # Ajout de la clé publique aux authorized_keys
    cat "$SSH_KEY_PATH.pub" >> "$HOME_DIR/.ssh/authorized_keys"
    chmod 600 "$HOME_DIR/.ssh/authorized_keys"
    chown "$USERNAME:$USERNAME" "$HOME_DIR/.ssh/authorized_keys"
    echo "Clé publique ajoutée aux authorized_keys."
    echo ""
    echo "=== INFORMATIONS IMPORTANTES - CONFIGURATION SSH ==="
    echo "Clé privée générée : $SSH_KEY_PATH"
    echo "Clé publique générée : $SSH_KEY_PATH.pub"
    echo ""
    echo "ÉTAPES POUR CONFIGURER VOTRE ACCÈS SSH :"
    echo "1. Copiez la clé privée vers votre machine locale :"
    echo "   scp root@$(hostname -I | awk '{print $1}'):$SSH_KEY_PATH ~/.ssh/$(hostname)_key"
    echo ""
    echo "2. Définissez les bonnes permissions sur votre machine locale :"
    echo "   chmod 600 ~/.ssh/$(hostname)_key"
    echo ""
    echo "3. Ajoutez cette configuration à votre fichier ~/.ssh/config :"
    echo "   Host $(hostname)"
    echo "     HostName $(hostname -I | awk '{print $1}')"
    echo "     User $USERNAME"
    echo "     IdentityFile ~/.ssh/$(hostname)_key"
    echo "     IdentitiesOnly yes"
    echo ""
    echo "4. Connectez-vous avec : ssh $(hostname)"
    echo ""
    echo "Contenu de la clé publique (pour référence) :"
    cat "$SSH_KEY_PATH.pub"
    echo ""
    echo "IMPORTANT: Sauvegardez la clé privée MAINTENANT avant de fermer cette session !"
    echo "=========================================================="
else
    echo "ERREUR : Impossible de générer la clé SSH. Exiting."
    exit 1
fi

# --- 2. Mise à jour des paquets ---
echo "Mise à jour et mise à niveau des paquets du système..."
apt update -y
apt upgrade -y
echo "Paquets mis à jour et mis à niveau."

# --- 3. Configuration du fuseau horaire ---
echo "Configuration du fuseau horaire à 'Indian/Reunion'..."
echo "Indian/Reunion" > /etc/timezone
ln -sf /usr/share/zoneinfo/Indian/Reunion /etc/localtime
dpkg-reconfigure --frontend noninteractive tzdata
systemctl restart cron # Pour que cron prenne en compte le nouveau fuseau horaire.
echo "Fuseau horaire configuré sur Indian/Reunion."

# --- 4. Partie Hardening SSH ---
echo "Application du hardening SSH..."

# Utilisation de sed pour modifier sshd_config.
# Les expressions régulières gèrent les lignes commentées ou existantes.
sed -i -e '/^\(#\|\)PermitRootLogin/s/^.*$/PermitRootLogin no/' /etc/ssh/sshd_config
sed -i -e '/^\(#\|\)PasswordAuthentication/s/^.*$/PasswordAuthentication no/' /etc/ssh/sshd_config
# KbdInteractiveAuthentication est souvent géré par ChallengeResponseAuthentication
sed -i -e '/^\(#\|\)KbdInteractiveAuthentication/s/^.*$/KbdInteractiveAuthentication no/' /etc/ssh/sshd_config
sed -i -e '/^\(#\|\)ChallengeResponseAuthentication/s/^.*$/ChallengeResponseAuthentication no/' /etc/ssh/sshd_config
sed -i -e '/^\(#\|\)AllowTcpForwarding/s/^.*$/AllowTcpForwarding no/' /etc/ssh/sshd_config
sed -i -e '/^\(#\|\)X11Forwarding/s/^.*$/X11Forwarding no/' /etc/ssh/sshd_config
sed -i -e '/^\(#\|\)AllowAgentForwarding/s/^.*$/AllowAgentForwarding no/' /etc/ssh/sshd_config
sed -i -e '/^\(#\|\)AuthorizedKeysFile/s/^.*$/AuthorizedKeysFile .ssh\/authorized_keys/' /etc/ssh/sshd_config

# Ajout de AllowUsers avec l'utilisateur créé dynamiquement
if ! grep -q "AllowUsers" /etc/ssh/sshd_config; then
    echo "AllowUsers $USERNAME" >> /etc/ssh/sshd_config
else
    sed -i -e "/AllowUsers/s/$/ $USERNAME/" /etc/ssh/sshd_config
fi

# Redémarrage du service SSH pour appliquer les changements
echo "Redémarrage du service SSH..."
systemctl restart sshd
echo "Hardening SSH appliqué et service SSH redémarré."

echo "--- Script de configuration initiale terminé avec succès ! ---"
echo "Veuillez vous assurer que la clé SSH publique de '$USERNAME' est correcte pour vous connecter."
