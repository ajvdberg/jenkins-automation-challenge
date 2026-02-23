# Jenkins Automation Challenge

A Bash-based automation solution that installs and configures Jenkins CI on Ubuntu Server 24.04 LTS.

The script runs on a clean OS installation, installs Jenkins and all prerequisites without manual intervention, configures Jenkins itself to listen directly on port 8000, and can be safely re-applied any number of times without causing failures or repeating unnecessary work.

---

## Assumptions

- Target OS: Ubuntu Server 24.04 LTS (clean installation)
- Internet connectivity available for package repositories and the Jenkins GPG key
- Script executed with root privileges using `sudo`
- `systemd` is the active service manager on the target system
- No prior Jenkins installation or service bound to port 8000

---

## Execution

Make the script executable (one-time step):

    chmod +x install_jenkins_8000.sh

Run:

    sudo ./install_jenkins_8000.sh

Access Jenkins in a browser once the script completes:

    http://<server-ip>:8000

Retrieve the initial admin password if prompted at first login:

    sudo cat /var/lib/jenkins/secrets/initialAdminPassword

---

## Verification

Confirm Jenkins is active:

    systemctl is-active jenkins

Confirm Jenkins is listening directly on port 8000:

    ss -ltnp | grep :8000

View the full service configuration including the port override:

    systemctl cat jenkins

---

## Port Configuration Strategy

Jenkins is configured to listen on port 8000 using a systemd service override file:

    /etc/systemd/system/jenkins.service.d/override.conf

This sets `JENKINS_PORT=8000` at the systemd environment layer, meaning Jenkins binds to port 8000 at process startup regardless of any other configuration state. This approach avoids modifying vendor-managed unit files directly, which would be overwritten on package upgrades.

---

## Idempotent Behaviour

The script evaluates existing system state before taking any action. Running it multiple times on the same system will not reinstall Jenkins, re-download the GPG key if already valid, overwrite configuration files if the content has not changed, or cause service failures.

Each run concludes with active service and port binding checks. A non-zero exit code is returned if either check fails.

---

## Known Limitations

- No drift detection: the script converges on every run but does not alert if configuration is manually changed between runs
- HTTP only: Jenkins is exposed over HTTP on port 8000 for the purposes of this exercise
- No backup or recovery strategy included

---

## Security Considerations

For the purposes of this exercise, Jenkins is exposed over HTTP on port 8000.

In a production deployment, additional controls would typically be applied:

- Restrict inbound access via firewall rules or security groups
- Terminate HTTPS using a reverse proxy (e.g. Nginx) with a valid TLS certificate
- Manage credentials using a secrets manager or vault
- Apply OS and package patching policies
- Implement monitoring, alerting, and backup strategies

---

## Automation Approach

This solution uses an imperative automation model via Bash scripting. Each step is executed in a defined sequence with idempotency enforced through explicit conditional checks before any action is taken.

A comparable declarative solution (e.g. Puppet) would define the desired system state rather than procedural steps, with idempotency and drift detection intrinsic to the configuration management model.
