# Week 6: Docker, reverse proxy, DNS and HTTPS

> The course servers (CSC cPouta) close on 1 January 2027, so there are no live links. The screenshots show the working services.

| What | Address on the course server | Screenshot |
|---|---|---|
| SearXNG (Docker) through Nginx | `/salainenhakukone/` | [front page](img/searxng-home.png), [results](img/searxng-results.png) |
| Virtual host 1, HTTPS | `https://srv001.dyn.oulu.net/` | [HTTPS](img/vhost-srv001-https.png) |
| Virtual host 1, HTTP (same page) | `http://srv001.dyn.oulu.net/` | [HTTP](img/vhost-srv001-http.png) |
| Virtual host 2, HTTP (different page) | `http://fip-195-148-21-16.kaj.poutavm.fi/` | [HTTP](img/vhost-fip-http.png) |
| Same page under both names | `/common/` on both virtual hosts | – |

![SearXNG in a Docker container behind Nginx](img/searxng-home.png)

```
Browser → :80 /salainenhakukone/ → Nginx → 127.0.0.1:8080 → Docker container "searxng"
https://srv001.dyn.oulu.net (443/80)        → Nginx vhost 1 → /var/www/srv001
http://fip-195-148-21-16.kaj.poutavm.fi (80) → Nginx vhost 2 → /var/www/fip
http://195.148.21.16/...                    → existing default site (weeks 1–6)
```

## Files

| File | Installed as | Purpose |
|---|---|---|
| `config/docker-run.sh` | – | Starts SearXNG (`--restart unless-stopped`, port on 127.0.0.1 only) |
| `config/viikko6-searxng.conf` | `/etc/nginx/snippets/viikko6-searxng.conf` | Reverse proxy `/salainenhakukone/` → container, adds the theme stylesheet with `sub_filter` |
| `config/viikko6-vhosts` | `/etc/nginx/sites-available/viikko6-vhosts` (+ symlink in `sites-enabled/`) | Two name-based virtual hosts, HTTPS for srv001 |
| `config/dyndns-update.sh` | – | Updates the A record of srv001.dyn.oulu.net (asks the key, never stores it) |
| `sites/srv001/index.html` | `/var/www/srv001/index.html` | Page of virtual host 1 (green) |
| `sites/fip/index.html` | `/var/www/fip/index.html` | Page of virtual host 2 (pink) |
| `sites/common/index.html` | `/var/www/common/index.html` | Shared page, served at `/common/` by both virtual hosts (`alias`) |
| `theme/ocean.css`, `theme/fonts/` | `/var/www/html/viikko6-theme/` | Extra: "Deep Search" underwater theme for SearXNG (self-hosted OFL fonts) |
| `index.html`, `img/` | `/var/www/html/viikko6/` | Documentation page with screenshots |

## Setup summary

1. **Docker:** `sudo apt-get install -y docker.io`, `sudo systemctl enable --now docker`, then `config/docker-run.sh`.
   Check with `sudo docker ps` and `sudo docker stats --no-stream`.
2. **Reverse proxy:** copy the snippet to `/etc/nginx/snippets/`, add `include snippets/viikko6-searxng.conf;`
   inside the existing `server { }` block, `sudo nginx -t && sudo systemctl reload nginx`.
3. **DNS:** run `config/dyndns-update.sh` (answer `good <IP>` or `nochg <IP>`), check with `dig +short srv001.dyn.oulu.net`.
4. **Virtual hosts:** create `/var/www/srv001` and `/var/www/fip`, copy the pages, copy `config/viikko6-vhosts`,
   `sudo ln -s /etc/nginx/sites-available/viikko6-vhosts /etc/nginx/sites-enabled/`, test and reload.
   The shared page goes to `/var/www/common/` and both server blocks serve it at `/common/` with `alias`.
5. **HTTPS:** install the wildcard certificate as `/etc/ssl/dyn.oulu.net/fullchain.pem` (644) and
   `/etc/ssl/dyn.oulu.net/privkey.key` (600, root only). TCP 443 is open in the cPouta security group.

6. **Extra theme:** copy `theme/*` to `/var/www/html/viikko6-theme/`; the snippet already contains the `sub_filter` lines.

## Not in this repository

The DYNDNS key, the private key of the wildcard certificate and the certificate archive are never committed.
