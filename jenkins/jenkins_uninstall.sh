#!/bin/bash
set -euo pipefail

echo "=============================="
echo "   Jenkins Full Cleanup 🗑️"
echo "=============================="

read -p "⚠️  This will completely remove Jenkins, configs, and plugins. Continue? (y/n): " CONFIRM
if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
  echo "Aborted."
  exit 0
fi

# Stop and disable Jenkins
echo "[*] Stopping Jenkins..."
sudo systemctl stop jenkins 2>/dev/null || true
sudo systemctl disable jenkins 2>/dev/null || true

# Remove Jenkins package
echo "[*] Removing Jenkins package..."
sudo apt purge -y jenkins || true

# Remove leftover files
echo "[*] Cleaning up files..."
sudo rm -rf /var/lib/jenkins \
            /var/cache/jenkins \
            /var/log/jenkins \
            /etc/default/jenkins \
            /etc/init.d/jenkins \
            /etc/systemd/system/jenkins.service \
            /usr/share/jenkins

# Remove Jenkins repo and key
sudo rm -f /etc/apt/sources.list.d/jenkins.list
sudo rm -f /usr/share/keyrings/jenkins-keyring.asc

# Remove Jenkins plugin CLI
sudo rm -f /usr/local/bin/jenkins-plugin-cli

# Cleanup dependencies
echo "[*] Cleaning dependencies..."
sudo apt autoremove -y
sudo apt clean

echo "======================================"
echo " Jenkins has been fully removed ✅"
echo " All configs, logs, and plugins wiped."
echo "======================================"

