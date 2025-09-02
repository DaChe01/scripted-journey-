# Jenkins Automation Scripts

This folder contains scripts to **install** and **uninstall Jenkins** automatically.

## Scripts

* **jenkins_install.sh** → Installs Jenkins with required dependencies, sets up an admin user, and configures the system automatically.
* **jenkins_uninstall.sh** → Completely removes Jenkins, its data, and related dependencies from the system.

## Usage

```bash
# Make scripts executable
chmod +x install.sh uninstall.sh

# Run installation
./jenkins_install.sh

# Run uninstallation
./jenkins_uninstall.sh
```

## Notes

* Run scripts with **sudo privileges**.
* Designed for Ubuntu/Debian-based systems.
* Safe to use for fresh installs and testing environments.
