#!/usr/bin/env bash
set -euo pipefail

LOGFILE="/var/log/jenkins_install_$(date +%Y%m%d_%H%M%S).log"
exec > >(tee -a "$LOGFILE") 2>&1

PORT="8000"
KEYRING="/usr/share/keyrings/jenkins-keyring.asc"
LIST="/etc/apt/sources.list.d/jenkins.list"
KEY_URL="https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key"
REPO_URL="https://pkg.jenkins.io/debian-stable"

OVERRIDE_DIR="/etc/systemd/system/jenkins.service.d"
OVERRIDE_FILE="${OVERRIDE_DIR}/override.conf"
DEFAULTS="/etc/default/jenkins"

echo "== Jenkins install/start (port ${PORT}) =="

if [[ $EUID -ne 0 ]]; then
  echo "Run as root (use: sudo $0)"
  exit 1
fi

echo "-- Waiting for apt/dpkg lock (if busy)"
while fuser /var/lib/dpkg/lock-frontend >/dev/null 2>&1; do
  echo "apt is busy, waiting..."
  sleep 3
done

echo "-- Apt update + prereqs"
apt-get update -y
apt-get install -y ca-certificates curl gnupg fontconfig openjdk-21-jre

echo "-- Jenkins repo/key"
install -d -m 0755 /usr/share/keyrings

NEED_KEY=0
if [[ ! -f "$KEYRING" ]]; then
  NEED_KEY=1
else
  if ! gpg --quiet --show-keys "$KEYRING" 2>/dev/null | grep -q "7198F4B714ABFC68"; then
    NEED_KEY=1
  fi
fi

if [[ "$NEED_KEY" -eq 1 ]]; then
  curl -fsSL "$KEY_URL" | tee "$KEYRING" > /dev/null
  chmod 0644 "$KEYRING"
fi

if [[ ! -f "$LIST" ]] || ! grep -q "$REPO_URL" "$LIST"; then
  echo "deb [signed-by=${KEYRING}] ${REPO_URL} binary/" > "$LIST"
fi

echo "-- Install Jenkins (if needed)"
apt-get update -y
if ! dpkg -s jenkins >/dev/null 2>&1; then
  apt-get install -y jenkins
else
  echo "Jenkins already installed"
fi

echo "-- Set Jenkins HTTP port to ${PORT}"
if [[ -f "$DEFAULTS" ]]; then
  if grep -qE '^HTTP_PORT=' "$DEFAULTS"; then
    sed -i "s/^HTTP_PORT=.*/HTTP_PORT=${PORT}/" "$DEFAULTS"
  else
    echo "HTTP_PORT=${PORT}" >> "$DEFAULTS"
  fi
else
  echo "HTTP_PORT=${PORT}" > "$DEFAULTS"
fi

echo "-- Force Jenkins port via systemd override"
install -d -m 0755 "$OVERRIDE_DIR"

DESIRED_OVERRIDE=$'[Service]\nEnvironment="JENKINS_PORT='"${PORT}"$'"\n'
if [[ ! -f "$OVERRIDE_FILE" ]] || [[ "$(cat "$OVERRIDE_FILE")" != "$DESIRED_OVERRIDE" ]]; then
  printf "%s" "$DESIRED_OVERRIDE" > "$OVERRIDE_FILE"
fi

echo "-- Reload + restart Jenkins"
systemctl daemon-reload
systemctl enable jenkins >/dev/null
systemctl restart jenkins

echo "-- Verify"
systemctl is-active --quiet jenkins && echo "Jenkins: active" || (systemctl status jenkins --no-pager; exit 1)

ss -ltnp | grep -q ":${PORT} " && echo "Listening on :${PORT}" || {
  echo "Not listening on :${PORT}"
  ss -ltnp | grep -E ':8000|:8080' || true
  exit 1
}

echo "-- Initial admin password (if needed)"
if [[ -f /var/lib/jenkins/secrets/initialAdminPassword ]]; then
  echo "sudo cat /var/lib/jenkins/secrets/initialAdminPassword"
fi

IP=$(hostname -I 2>/dev/null | awk '{print $1}')
if [[ -n "${IP}" ]]; then
  echo "Done. Open: http://${IP}:${PORT}"
else
  echo "Done. Open: http://localhost:${PORT}"
fi