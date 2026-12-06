# 🚀 n8n Auto Installer for Ubuntu

A one-command installer to self-host **n8n** on an Ubuntu server using **Docker**, **Nginx**, and **HTTPS (Let’s Encrypt)**.

This project removes common problems such as 502 Bad Gateway errors, permission issues (EACCES), broken webhooks, and URLs showing port numbers.

Run one script → enter your domain → n8n becomes production-ready.

---

## Why This Project

Manually installing n8n often leads to:

- Reverse proxy misconfiguration
- HTTPS / SSL errors
- Docker volume permission issues
- Webhook URLs exposing :5678

This installer solves all of these automatically.

---

## Features

- Latest n8n (Docker-based)
- Free HTTPS with Let’s Encrypt
- Clean domain-based URL (no ports)
- Production-ready webhooks
- Docker & Docker Compose v2
- Persistent data storage
- Automatic permission fixes
- Nginx reverse proxy
- One-command setup

---

## Requirements

- Ubuntu 20.04 or 22.04
- A domain name pointing to your server IP (A record)
- Root or sudo access
- Ports 80 and 443 open

---

## Architecture

Internet (HTTPS)
        ↓
     Nginx (SSL)
        ↓  HTTP
     n8n (Docker)

Nginx handles HTTPS, n8n runs internally over HTTP.  
This is the recommended production architecture.

---

## Installation

Download the installer:

    curl -O https://raw.githubusercontent.com/nuxrif/n8n-auto-installer/main/install-n8n.sh

Make the script executable:

    chmod +x install-n8n.sh

Run the installer:

    sudo ./install-n8n.sh

When prompted, enter your domain:

    Enter your domain (example: n8n.example.com):

The script will automatically install Docker, configure Nginx, obtain SSL certificates, fix permissions, and start n8n.

---

## Access n8n

Open your browser and visit:

    https://your-domain.com

Example:

    https://n8n.example.com

---

## Webhook URLs

All webhooks will use this format:

    https://your-domain.com/webhook/...

No port numbers are exposed.

---

## Data Storage & Backup

All n8n data (workflows, credentials, settings) is stored in:

    /opt/n8n/n8n_data

Back up this directory regularly.

---

## Useful Docker Commands

Check container status:

    docker ps

View logs:

    docker logs n8n

Restart n8n:

    docker restart n8n

---

## Security

- HTTPS enforced automatically
- Secure cookies enabled
- Reverse proxy trusted correctly
- Firewall configured

---

## Troubleshooting

Domain not working?

- Ensure the domain A record points to your server IP
- DNS propagation may take a few minutes

SSL issues?

- Make sure ports 80 and 443 are open
- Re-run the installer if Certbot fails

---

## Tested On

- Ubuntu 20.04 LTS
- Ubuntu 22.04 LTS

---

## Roadmap

- PostgreSQL support
- Auto updates (Watchtower)
- Cloudflare-compatible mode
- Backup & restore scripts

---

## License

MIT License

---

Built by **[Sharif Ahammed](https://sharif.bd/)** (nuxrif), software engineer from Dhaka, Bangladesh. Project page: [sharif.bd/projects/n8n-auto-installer](https://sharif.bd/projects/n8n-auto-installer/)
