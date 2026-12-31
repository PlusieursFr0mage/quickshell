#!/bin/sh
# remove-volume.sh URI CHEMIN : efface un disque, sauf s'il sert encore
URI=$1; . "$(dirname "$0")/common.sh"
refresh_pools
xml=$(printf '%s' "$2" | sed "s/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g")
for u in $(v list --all --uuid); do
    # Réglages enregistrés, et ce que la machine allumée utilise en ce moment
    { v dumpxml --inactive "$u"; v dumpxml "$u"; } | grep -qF "='$xml'" && fail "Utilisé par « $(v domname "$u") »"
done
base=$(dependent "$2"); [ -z "$base" ] || fail "Sert de base à « $base »"
v vol-delete "$2"
