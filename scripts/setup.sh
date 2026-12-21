#!/bin/bash

# DevOps Project - Automated Server Setup Script
# This script reproduces the entire server setup on a fresh Ubuntu VM

set -e  # Exit on error

echo "=== Starting DevOps Project Setup ==="

# 1. Update system and install required packages
echo "[1/8] Updating system and installing packages..."
sudo apt update -y
sudo apt install -y nginx python3-venv python3-pip ufw openssh-server curl

# 2. Create dedicated service user
echo "[2/8] Creating service user 'webapp'..."
sudo useradd --system --create-home --home-dir /opt/devops-app --shell /usr/sbin/nologin webapp || echo "User already exists"

# 3. Set up project directory structure
echo "[3/8] Setting up directory structure..."
sudo mkdir -p /opt/devops-app/{app,configs,scripts,logs}
sudo chown -R webapp:webapp /opt/devops-app
sudo chmod 750 /opt/devops-app

# 4. Create Python virtual environment and install Flask
echo "[4/8] Setting up Python environment..."
sudo python3 -m venv /opt/devops-app/venv
sudo /opt/devops-app/venv/bin/pip install flask

# 5. Create systemd service file
echo "[5/8] Configuring systemd service..."
sudo tee /etc/systemd/system/devops-app.service > /dev/null <<'SERVICEEOF'
[Unit]
Description=DevOps Project Flask App
After=network.target

[Service]
User=webapp
Group=webapp
WorkingDirectory=/opt/devops-app
EnvironmentFile=/opt/devops-app/configs/.env
ExecStart=/opt/devops-app/venv/bin/python app/app.py
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
SERVICEEOF

sudo systemctl daemon-reload
sudo systemctl enable devops-app

# 6. Configure Nginx reverse proxy
echo "[6/8] Configuring Nginx..."
sudo tee /etc/nginx/sites-available/devops-app > /dev/null <<'NGINXEOF'
server {
    listen 80;
    server_name _;

    location / {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
NGINXEOF

sudo ln -sf /etc/nginx/sites-available/devops-app /etc/nginx/sites-enabled/devops-app
sudo rm -f /etc/nginx/sites-enabled/default
sudo systemctl reload nginx

# 7. Configure Firewall
echo "[7/8] Configuring UFW firewall..."
sudo ufw allow OpenSSH
sudo ufw allow 'Nginx Full'
sudo ufw --force enable

# 8. SSH Hardening (disable password login)
echo "[8/8] Hardening SSH..."
sudo sed -i 's/#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config
sudo sed -i 's/PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config
sudo systemctl restart ssh

echo "=== Setup Complete ==="
echo "Next steps:"
echo "1. Copy your app code to /opt/devops-app/app/"
echo "2. Create /opt/devops-app/configs/.env with APP_NAME and APP_PORT"
echo "3. Start the service: sudo systemctl start devops-app"
