#!/bin/sh
# docker compose, ou l'ancien docker-compose s'il est seul installé
if docker compose version >/dev/null 2>&1; then exec docker compose "$@"; fi
command -v docker-compose >/dev/null || { echo "Docker Compose n’est pas installé" >&2; exit 1; }
exec docker-compose "$@"
