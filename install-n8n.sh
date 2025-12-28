#!/bin/bash
set -e

echo "=============================="
echo " n8n Auto Installer (Docker)"
echo " Ubuntu + HTTPS + Nginx"
echo "=============================="
echo

read -p "Enter your domain (example: n8n.example.com): " DOMAIN

if [ -z "$DOMAIN" ]; then
  echo "❌ Domain name required"
  exit 1
fi

echo
echo "➡️ Using domain: $DOMAIN"
echo

# ---------- Basic packages ----------
apt update -y
apt install -y \
  ca-certificates \
  curl \
  gnupg \
  lsb-release \
  nginx \
  ufw

# ---------- Docker ----------
if ! command -v docker >/dev/null 2>&1; then
  curl -fsSL https://get.docker.com | bash
fi

# ---------- Docker Compose v2 ----------
if ! docker compose version >/dev/null 2>&1; then
  mkdir -p /usr/local/lib/docker/cli-plugins
  curl -SL https://github.com/docker/compose/releases/download/v2.27.0/docker-compose-linux-x86_64 \
    -o /usr/local/lib/docker/cli-plugins/docker-compose
  chmod +x /usr/local/lib/docker/cli-plugins/docker-compose
fi

systemctl enable docker
systemctl start docker

# ---------- n8n directories ----------
mkdir -p /opt/n8n/n8n_data
chown -R 1000:1000 /opt/n8n/n8n_data
chmod -R 755 /opt/n8n/n8n_data

# ---------- docker-compose.yml ----------
cat > /opt/n8n/docker-compose.yml <<EOF
services:
  n8n:
    image: n8nio/n8n:latest
    container_name: n8n
    restart: unless-stopped
    ports:
      - "127.0.0.1:5678:5678"
    environment:
      N8N_HOST: $DOMAIN
      N8N_PROTOCOL: http
      WEBHOOK_URL: https://$DOMAIN
      N8N_EDITOR_BASE_URL: https://$DOMAIN
      N8N_TRUST_PROXY: "true"
      N8N_SECURE_COOKIE: "true"
      NODE_ENV: production
      TZ: Asia/Dhaka
    volumes:
      - /opt/n8n/n8n_data:/home/node/.n8n
EOF

# ---------- Start n8n ----------
cd /opt/n8n
docker compose pull
docker compose up -d

# ---------- Nginx config ----------
cat > /etc/nginx/sites-available/$DOMAIN <<EOF
server {
    listen 80;
    server_name $DOMAIN;
    return 301 https://\$host\$request_uri;
}

server {
    listen 443 ssl;
    server_name $DOMAIN;

    ssl_certificate /etc/letsencrypt/live/$DOMAIN/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/$DOMAIN/privkey.pem;

    client_max_body_size 50m;

    location / {
        proxy_pass http://127.0.0.1:5678;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto https;
        proxy_read_timeout 3600;
    }
}
EOF

ln -sf /etc/nginx/sites-available/$DOMAIN /etc/nginx/sites-enabled/$DOMAIN
nginx -t
systemctl reload nginx

# ---------- SSL ----------
apt install -y certbot python3-certbot-nginx
certbot --nginx -d $DOMAIN --non-interactive --agree-tos -m admin@$DOMAIN

# ---------- Firewall ----------
ufw allow OpenSSH
ufw allow 'Nginx Full'
ufw --force enable

echo
echo "=============================="
echo " ✅ n8n Installed Successfully"
echo "=============================="
echo
echo "🌐 URL: https://$DOMAIN"
echo "📂 Data: /opt/n8n/n8n_data"
echo "🐳 Container: n8n"
echo
