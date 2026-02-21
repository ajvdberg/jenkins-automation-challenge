# Jenkins Automation Challenge

## Overview
This repository contains a Bash-based automation solution that installs and configures Jenkins on Ubuntu Server 24.04.

The script installs Jenkins and its prerequisites without manual intervention, configures Jenkins itself to listen on port 8000, and is safe to reapply without causing failures or redundant changes.

## Assumptions
- Target OS: Ubuntu Server 24.04 LTS
- Internet connectivity available for package repositories
- Script executed with sudo/root privileges
- systemd is used as the service manager

## Execution

Make the script executable:

    chmod +x install_jenkins_8000.sh

Run:

    sudo ./install_jenkins_8000.sh

Access Jenkins:

    http://<server-ip>:8000

Retrieve initial admin password (if required):

    sudo cat /var/lib/jenkins/secrets/initialAdminPassword

## Automation Approach
This solution uses an imperative automation model via Bash scripting.  
A comparable declarative solution (e.g., Puppet) would define the desired system state rather than procedural steps.