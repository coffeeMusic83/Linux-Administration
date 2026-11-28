#!/usr/bin/env bash
# Week 6: start the SearXNG metasearch engine in Docker.
# The port is published on localhost only, so the container is reachable only through Nginx.
sudo docker run -d \
  --name searxng \
  --restart unless-stopped \
  -p 127.0.0.1:8080:8080 \
  -e SEARXNG_BASE_URL=http://195.148.21.16/salainenhakukone/ \
  searxng/searxng:latest
