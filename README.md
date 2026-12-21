# DevOps Project Deployment
This repository contains the infrastructure code and scripts to deploy a Flask web app securely on Ubuntu.

## Architecture
- **Web Server:** Nginx (Reverse Proxy)
- **App Server:** Flask (Python) running via systemd
- **Security:** UFW Firewall, SSH Key-only login

## Setup
1. Clone this repo.
2. Run `sudo bash scripts/setup.sh`
3. Copy your app code to `/opt/devops-app/app/`
4. Start service: `sudo systemctl start devops-app`

<<<<<<< HEAD
## Installation Guide
Run setup.sh to install dependencies.
<<<<<<< HEAD
## Troubleshooting
Run: systemctl status devops-app
=======
=======
## Troubleshooting
Check logs: journalctl -u devops-app
>>>>>>> feature/readme-update
## Troubleshooting
Run: journalctl -u devops-app
>>>>>>> feature/conflict-fix
