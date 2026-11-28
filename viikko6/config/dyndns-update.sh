#!/usr/bin/env bash
# Week 6: point srv001.dyn.oulu.net to this server (dynamic DNS A record at dns.he.net).
# The key is read without echo, so it is not shown on screen or saved in the shell history.
read -rs -p "DYNDNS key: " DYNKEY; echo
curl -s "https://dyn.dns.he.net/nic/update" \
  -d "hostname=srv001.dyn.oulu.net" \
  -d "password=$DYNKEY" \
  -d "myip=195.148.21.16"
echo
unset DYNKEY
