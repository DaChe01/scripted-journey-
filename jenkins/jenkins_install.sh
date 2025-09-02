#!/bin/bash
set -euo pipefail

echo "=============================="
echo "   Jenkins Auto Installer 🚀"
echo "=============================="

# Ask for username/password with validation
while [[ -z "${JENKINS_USER:-}" ]]; do
  read -p "Enter Jenkins admin username: " JENKINS_USER
done
while [[ -z "${JENKINS_PASS:-}" ]]; do
  read -sp "Enter Jenkins admin password: " JENKINS_PASS
  echo ""
done

# Update system
echo "[*] Updating system packages..."
sudo apt update -y

# Install Java + dependencies
echo "[*] Installing dependencies..."
sudo apt install -y fontconfig openjdk-17-jre curl gnupg2 git wget

# Add Jenkins repo safely
if ! grep -q "pkg.jenkins.io" /etc/apt/sources.list.d/jenkins.list 2>/dev/null; then
  echo "[*] Adding Jenkins repository..."
  curl -fsSL https://pkg.jenkins.io/debian/jenkins.io-2023.key | sudo tee \
    /usr/share/keyrings/jenkins-keyring.asc > /dev/null
  echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian binary/" \
    | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null
fi

# Install Jenkins
echo "[*] Installing Jenkins..."
sudo apt update -y
sudo apt install -y jenkins

# Disable setup wizard (avoid duplicate entry)
sudo sed -i '/jenkins.install.runSetupWizard/d' /etc/default/jenkins
echo 'JAVA_ARGS="-Djenkins.install.runSetupWizard=false"' | sudo tee -a /etc/default/jenkins > /dev/null

# Create Groovy init script
echo "[*] Creating Groovy init script..."
sudo mkdir -p /var/lib/jenkins/init.groovy.d
sudo tee /var/lib/jenkins/init.groovy.d/basic-security.groovy > /dev/null <<EOF
import jenkins.model.*
import hudson.security.*

def instance = Jenkins.getInstance()

if (instance.getSecurityRealm() == null || instance.getSecurityRealm() instanceof HudsonPrivateSecurityRealm) {
    println "--> creating local user: ${JENKINS_USER}"

    def hudsonRealm = new HudsonPrivateSecurityRealm(false)
    hudsonRealm.createAccount("${JENKINS_USER}", "${JENKINS_PASS}")
    instance.setSecurityRealm(hudsonRealm)

    def strategy = new FullControlOnceLoggedInAuthorizationStrategy()
    instance.setAuthorizationStrategy(strategy)
    instance.save()
} else {
    println "--> Security realm already configured, skipping user creation."
}
EOF

# Create plugins.txt file
echo "[*] Preparing plugin list..."
sudo tee /var/lib/jenkins/plugins.txt > /dev/null <<EOF
git
pipeline
blueocean
docker-workflow
EOF

# Install Jenkins plugin CLI
if ! command -v jenkins-plugin-cli &>/dev/null; then
  echo "[*] Installing Jenkins plugin CLI..."
  sudo wget -q -O /usr/local/bin/jenkins-plugin-cli https://github.com/jenkinsci/plugin-installation-manager-tool/releases/latest/download/jenkins-plugin-cli
  sudo chmod +x /usr/local/bin/jenkins-plugin-cli
fi

# Install plugins
echo "[*] Installing plugins..."
sudo jenkins-plugin-cli --plugin-file /var/lib/jenkins/plugins.txt --verbose

# Fix permissions
echo "[*] Fixing permissions..."
sudo chown -R jenkins:jenkins /var/lib/jenkins

# Restart Jenkins
echo "[*] Restarting Jenkins..."
sudo systemctl restart jenkins
sleep 5

if systemctl is-active --quiet jenkins; then
  echo ""
  echo "======================================"
  echo " Jenkins setup complete ✅"
  echo " Login at: http://localhost:8080"
  echo " Username: $JENKINS_USER"
  echo " Password: $JENKINS_PASS"
  echo " Installed plugins: git, pipeline, blueocean, docker-workflow"
  echo "======================================"
else
  echo "❌ Jenkins failed to start. Check logs with: sudo journalctl -u jenkins -f"
  exit 1
fi
