#!/bin/sh
# save-compose.sh FICHIER RANG options de compose…    (nouveau contenu sur l'entrée standard)
# Vérifie le contenu avec compose avant d'enregistrer ; l'ancien fichier est gardé en .bak
file=$1; rank=$2; shift 2
here=$(dirname "$0"); dir=$(dirname "$file")
mkdir -p "$dir" || exit 1
new=$(mktemp "$dir/.minato-XXXXXX") || exit 1
trap 'rm -f "$new"' EXIT
cat > "$new"
# Remplace le énième « -f fichier » par le nouveau contenu
i=0; n=$#; f=0
while [ $i -lt "$n" ]; do
    arg=$1; shift
    if [ "$previous" = -f ]; then
        [ "$f" = "$rank" ] && arg=$new
        f=$((f + 1))
    fi
    previous=$arg; set -- "$@" "$arg"; i=$((i + 1))
done
sh "$here/compose.sh" "$@" config -q || exit 1
if [ -e "$file" ]; then cp -p "$file" "$file.bak" || exit 1; fi
cat "$new" > "$file"
