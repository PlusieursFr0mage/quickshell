#!/bin/sh
# recreate.sh ID ANCIEN_NOM NOUVEAU_NOM IMAGE missing|always    (configuration JSON sur l'entrée standard)
# Docker ne sait pas changer les ports ou l'image d'un conteneur : on en crée un neuf avec les mêmes
# réglages. L'ancien n'est supprimé qu'une fois le nouveau démarré ; au moindre échec, il est remis en place.
id=$1; name=$2; new=$3; image=$4; pull=$5
body=$(mktemp) || exit 1; answer=$(mktemp) || exit 1
trap 'rm -f "$body" "$answer"' EXIT
cat > "$body"
fail() { echo "$1" >&2; exit 1; }

command -v curl >/dev/null || fail "Il manque « curl » : sudo dnf install curl"
host=${DOCKER_HOST:-$(docker context inspect --format '{{.Endpoints.docker.Host}}' 2>/dev/null)}
case ${host:=unix:///var/run/docker.sock} in
    unix://*) ;;
    *) fail "Modification possible seulement avec le Docker de cet ordinateur" ;;
esac

if [ "$pull" = always ] || ! docker image inspect "$image" >/dev/null 2>&1; then
    docker pull "$image" || exit 1
fi

running=$(docker container inspect --format '{{.State.Running}}' "$id") || exit 1
old=$name-minato-ancien
docker rename "$id" "$old" || exit 1
restore() {
    [ -n "$made" ] && docker rm -f "$made" >/dev/null 2>&1
    docker rename "$id" "$name" >/dev/null 2>&1
    [ "$running" = true ] && docker start "$id" >/dev/null 2>&1
}
trap 'restore; exit 1' INT TERM HUP
made=
[ "$running" = true ] && { docker stop "$id" >/dev/null || { restore; exit 1; }; }

code=$(curl -sS --unix-socket "${host#unix://}" -o "$answer" -w '%{http_code}' -H 'Content-Type: application/json' \
    --data-binary @"$body" "http://localhost/containers/create?name=$new")
if [ "$code" != 201 ]; then
    restore
    fail "$(sed 's/^{"message":"//; s/"}[[:space:]]*$//' "$answer")"
fi
made=$(sed 's/.*"Id":"\([0-9a-f]*\)".*/\1/' "$answer")
if [ "$running" = true ]; then
    problem=$(docker start "$made" 2>&1 >/dev/null) || { restore; fail "$problem"; }
fi
trap - INT TERM HUP
docker rm "$id" >/dev/null       # sans -v : les données restent
