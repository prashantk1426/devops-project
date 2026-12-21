#!/bin/bash
# Reproduces the server setup on a fresh Ubuntu VM. Run from a clone: sudo bash scripts/setup.sh
set -euo pipefail
trap 'echo "ERROR: setup failed at line $LINENO" >&2' ERR

[ "$EUID" -eq 0 ] || { echo "Run with sudo" >&2; exit 1; }
REPO="$(cd "$(dirname "$0")/.." && pwd)"
APP=/opt/devops-app

echo "[1/6] Packages"
apt update
apt install -y nginx python3-venv python3-pip ufw openssh-server curl bc

echo "[2/6] Service user and files"
id webapp &>/dev/null || useradd --system --home-dir "$APP" --shell /usr/sbin/nologin webapp
mkdir -p "$APP"/{app,configs,scripts,logs}
cp "$REPO"/app/{app.py,requirements.txt} "$APP/app/"
cp "$REPO/scripts/health_check.sh" "$APP/scripts/"
[ -f "$APP/configs/.env" ] || cp "$REPO/configs/.env.example" "$APP/configs/.env"
python3 -m venv "$APP/venv"
"$APP/venv/bin/pip" install -r "$APP/app/requirements.txt"
chown -R webapp:webapp "$APP"
chmod 750 "$APP"
chmod 640 "$APP/configs/.env"

echo "[3/6] systemd service"
cp "$REPO/configs/devops-app.service" /etc/systemd/system/
systemctl daemon-reload
systemctl enable devops-app
systemctl restart devops-app

echo "[4/6] nginx"
cp "$REPO/configs/nginx-devops-app.conf" /etc/nginx/sites-available/devops-app
ln -sf /etc/nginx/sites-available/devops-app /etc/nginx/sites-enabled/devops-app
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl restart nginx

echo "[5/6] Firewall"
ufw allow OpenSSH
ufw allow 'Nginx Full'
ufw --force enable

echo "[6/6] SSH hardening"
systemctl enable --now ssh
KEYS="$(getent passwd "${SUDO_USER:-root}" | cut -d: -f6)/.ssh/authorized_keys"
if [ -s "$KEYS" ]; then
    printf 'PubkeyAuthentication yes\nPasswordAuthentication no\nKbdInteractiveAuthentication no\n' \
        > /etc/ssh/sshd_config.d/00-hardening.conf
    sshd -t
    systemctl restart ssh
else
    echo "WARNING: no SSH key in $KEYS, so password login is still enabled."
    echo "Add a key (ssh-copy-id), then run this script again."
fi

echo "Setup complete. Test with: curl http://localhost/health"
