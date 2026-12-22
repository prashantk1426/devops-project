# Troubleshooting

## Deliberate failure: app stopped
1. Break it: `sudo systemctl stop devops-app`
2. Symptom: `curl -i http://localhost/health` fails (nginx cannot reach the app).
3. Diagnose: `systemctl status devops-app` shows `inactive (dead)`; `sudo tail /var/log/nginx/error.log` shows `connect() failed (111: Connection refused)` for 127.0.0.1:5000.
4. Fix: `sudo systemctl start devops-app`
5. Verify: `curl -i http://localhost/health` returns `200 OK`.

## UFW: Could not find a profile matching 'OpenSSH'
The profile comes with the `openssh-server` package. Install it (`sudo apt install -y openssh-server`), then run `sudo ufw allow OpenSSH`.

## Permission denied on configs/.env
`/opt/devops-app` is mode 750 and owned by `webapp`, so normal users cannot read it. This is intended. Use `sudo ls -l` to inspect.
