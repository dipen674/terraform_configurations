#!/bin/bash
set -euxo pipefail

apt-get update -y
curl -fsSL https://get.docker.com -o docker_install.sh
sh ./docker_install.sh

systemctl enable --now docker

mkdir -p /home/ubuntu/app
cd /home/ubuntu/app

cat > docker-compose.yml <<'EOF'
services:
  web:
    image: deependrabhatta/simple_static_website:latest
    ports:
      - "80:80"
    restart: always
EOF

docker compose up -d
