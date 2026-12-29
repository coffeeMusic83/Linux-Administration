# Week 7: Hardening a Linux server

Restricting a service with AppArmor, building a firewall with nftables, and studying real vulnerabilities.
The full documentation of each part is in the HTML files of its folder.

| Part | Topic | Folder |
|---|---|---|
| A | Node.js service restricted with AppArmor and an append-only log | [`apparmor/`](apparmor/) |
| B | nftables firewall, tested from another server | [`nftables/`](nftables/) |
| C and D | Vulnerabilities: CISA KEV, Node.js and Nginx | [`cisa/`](cisa/) |

## A: AppArmor and an append-only log

A small Node.js service writes the lines it receives to a log file. It runs as its own user without a login shell.
The AppArmor profile lists what the service may do, and everything else is denied. The attribute `chattr +a` lets the log only grow.

| Test | Result | Blocked by |
|---|---|---|
| Add a line to the log | allowed | – |
| Read the log | denied | AppArmor |
| Overwrite the log | denied | `chattr +a` |
| Create a file in `/tmp` | denied | AppArmor |
| Read `/etc/passwd` | denied | AppArmor |
| Run another program | denied | AppArmor |

![AppArmor denials in the kernel log](apparmor/img/07-log-apparmor-denied.png)

## B: nftables firewall

The firewall drops everything that is not allowed. SSH and HTTP/HTTPS are open to everyone, and port 8080 only to my other server.
I scanned the server with nmap before and after:

![nmap before and after the firewall](nftables/img/01-03-nmap-before-and-after.png)

What I learned:

- **Allow SSH first**, so that you do not lock yourself out
- **The order of the rules matters:** the first matching rule decides
- **DROP and REJECT are different:** DROP gives no answer and the client waits, REJECT answers at once
- **Two layers are better than one:** the cloud security group stopped most of the scan before it reached the server

## C and D: Vulnerabilities

| Vulnerability | Type |
|---|---|
| CVE-2024-1086, Linux kernel (nf_tables) | a local user can become root |
| CVE-2026-24061, telnetd (GNU InetUtils) | login can be bypassed over the network |
| CVE-2026-111497, Node.js (Brotli) | writing outside a memory buffer |
| CVE-2026-42945, Nginx (rewrite module) | heap buffer overflow |

For Node.js and Nginx I also checked whether my own server was affected. The vulnerable features were not in use,
but the right action is still to install the updates.
