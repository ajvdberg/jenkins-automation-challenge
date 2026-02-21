# Jenkins Automation Challenge

## Overview
This repository contains a Bash-based automation solution that installs and configures Jenkins on Ubuntu Server 24.04.

The script installs Jenkins and its prerequisites without manual intervention, configures Jenkins itself to listen on port 8000, and can be safely re-applied without causing failures or redundant configuration changes.

The solution intentionally prioritises correctness, repeatability, and service-level configuration behaviour over tooling complexity.

---

## Assumptions
- Target OS: Ubuntu Server 24.04 LTS (clean installation)
- Internet connectivity available for package repositories
- Script executed with sudo/root privileges
- systemd is used as the service manager

---

## Execution

Make the script executable (one-time step):

    chmod +x install_jenkins_8000.sh

Run:

    sudo ./install_jenkins_8000.sh

Access Jenkins:

    http://<server-ip>:8000

Retrieve initial admin password (if required):

    sudo cat /var/lib/jenkins/secrets/initialAdminPassword

---

## Port Configuration Strategy
Jenkins is configured to listen on port 8000 using a systemd service override.

This ensures Jenkins itself binds to the required port independent of package defaults and avoids modifying vendor-managed unit files directly.

---

## Idempotent Behaviour
The script can be executed multiple times without reinstalling Jenkins or causing configuration failures.

Existing packages and configuration states are evaluated before changes are applied, allowing the system to converge safely to the intended state.

---

## Security Considerations (Scope Notes)
For the purposes of this exercise, Jenkins is exposed over HTTP on port 8000.

In a production deployment, additional controls would typically be applied:

- Restrict inbound access via firewall or security groups
- Terminate HTTPS using a reverse proxy (e.g., Nginx)
- Manage credentials using a secrets manager or vault
- Apply OS and package patching policies
- Implement monitoring and backup strategies

---

## Automation Approach
This solution uses an imperative automation model via Bash scripting.

A comparable declarative solution (e.g., Puppet) would define the desired system state rather than procedural steps, with idempotency intrinsic to the configuration management model.
