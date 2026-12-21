# DevOps Project Deployment

Deploys a small Flask web app on Ubuntu behind nginx, run by systemd under a dedicated user.

## Architecture
Client -> UFW (22, 80, 443) -> nginx :80 -> Flask 127.0.0.1:5000 (systemd, user `webapp`)

HTTPS port 443 is open in the firewall, but TLS is not configured yet.

## Layout
- `app/` Flask application
- `configs/` systemd unit, nginx site, example environment file
- `scripts/` `setup.sh` and `health_check.sh`
- `docs/` architecture notes

## Setup
1. Add your SSH public key to the server: `ssh-copy-id user@server`
2. Clone this repo on the server.
3. Run `sudo bash scripts/setup.sh`
4. Check: `curl http://localhost/health`

Settings live in `/opt/devops-app/configs/.env`. Restart the service after editing it.

## Monitoring
`sudo bash scripts/health_check.sh` writes to `/var/log/devops-health.log`.

## Troubleshooting
- Service state: `systemctl status devops-app`
- App logs: `journalctl -u devops-app`
- nginx errors: `sudo tail /var/log/nginx/error.log`
