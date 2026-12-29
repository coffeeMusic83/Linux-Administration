# Linux Administration – course work on my own cloud servers

Weekly assignments from the Linux Administration course (Oulu University of Applied Sciences),
built and run on my own Ubuntu virtual machines in CSC cPouta. Each week builds on the previous one:
from a single web server to replication, backups, containers, HTTPS and hardening.
I made this using guides and an AI assistant.

**Skills:** Linux (Ubuntu), Nginx, systemd, Bash, cron, Python/Flask + Gunicorn, MariaDB
(replication), SSH, Docker, DNS and TLS/HTTPS, nftables, AppArmor, vulnerability analysis (CISA KEV).

| Week | Topic | Where |
|---|---|---|
| 2 | Python + MariaDB visitor counter behind Nginx, run as a systemd service | repository root (see below) |
| 3 | Bash server status report, updated by cron | [`viikko3/`](viikko3/) |
| 4 | Server cloning from a snapshot, hourly backups over SSH, MariaDB master–replica replication | [`viikko4/`](viikko4/) |
| 5 | CI/CD with GitHub Actions and a self-hosted LLM chat | separate repository: [viikko5-llm-chat](https://github.com/coffeeMusic83/viikko5-llm-chat) |
| 6 | Docker (SearXNG), Nginx reverse proxy, virtual hosts, DNS and HTTPS | [`viikko6/`](viikko6/) |
| 7 | Hardening: AppArmor + `chattr +a`, nftables firewall, CISA KEV and Node.js/Nginx vulnerability analysis | [`viikko7/`](viikko7/) |

Every week's folder has its own README or documentation page with the commands, configuration and test results.

> The course servers (CSC cPouta) close on 1 January 2027, so there are no live links. The screenshots show the working services.

---

## Week 2: Python + MariaDB visitor counter

A Flask application served by Gunicorn (127.0.0.1:8000) behind Nginx at the path `/viikko2/`.
The visit count is stored in the MariaDB table `counter`, so it survives restarts.

![Visitor counter page](docs/viikko2-counter.png)

### Files
- `app.py` – Flask application
- `schema.sql` – database creation
- `deploy/viikko2.service` – systemd service (starts automatically)
- `deploy/nginx.conf` – Nginx configuration (`/viikko2/` → 127.0.0.1:8000)
- `.env.example` – required environment variables (the real values are in `.env` on the server, not in the repository)
