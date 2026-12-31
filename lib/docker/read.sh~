#!/bin/sh
# État complet de Docker, en JSON : version, conteneurs, images, volumes, réseaux (séparés par \036)
command -v docker >/dev/null || { printf missing; exit; }
version=$(docker version --format '{{.Server.Version}}' 2>&1) || { printf 'error\n%s' "$version"; exit; }
printf '%s\036' "$version"

section() {     # genre, identifiants…
    kind=$1; shift
    [ $# -gt 0 ] && docker "$kind" inspect "$@" 2>/dev/null
    printf '\036'
}
section container $(docker container ls -aq)
# Les images sans nom ne sont pas listées d'office par toutes les versions
section image $({ docker image ls -q; docker image ls -q --filter dangling=true; } | sort -u)
section volume $(docker volume ls -q)
section network $(docker network ls -q)
