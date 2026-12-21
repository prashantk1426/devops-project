# Architecture Diagram
Request -> Internet -> Nginx (Port 80) -> Proxy Pass -> Flask App (Port 5000) -> Systemd Service (user: webapp)
