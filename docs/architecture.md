# Architecture

    Client -> UFW (22, 80, 443) -> nginx :80 -> Flask 127.0.0.1:5000
                                                run by systemd as user webapp
                                                settings from configs/.env

| Part | Role |
|------|------|
| UFW | Allows only SSH, HTTP and HTTPS |
| nginx | Reverse proxy on port 80, passes X-Real-IP and X-Forwarded-For |
| Flask app | Listens on 127.0.0.1 only, so it is reachable only through nginx |
| systemd | Starts the app at boot as `webapp` and restarts it on failure |
| health_check.sh | Checks disk, memory, CPU and /health and logs with timestamps |
