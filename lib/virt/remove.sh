#!/bin/sh
# remove.sh URI MACHINE keep|disks : oublie la machine ; « disks » efface aussi ses disques,
# instantanés compris, mais jamais un CD ni un disque réel, ni un disque servant à une autre machine
URI=$1; . "$(dirname "$0")/common.sh"; vm=$2
# Fichiers des disques inscriptibles d'une description
sources() {
    tr '\n' ' ' | sed 's/<disk /\n<disk /g; s,</disk>,</disk>\n,g' | grep '^<disk ' | grep -v "device='\(cdrom\|floppy\)'" | grep -v '<readonly/>' \
        | grep -o "<source \(file\|dev\)='[^']*'" | sed "s/.*='//; s/'\$//; s/&amp;/\&/g; s/&apos;/'/g; s/&lt;/</g; s/&gt;/>/g"
}
mine=$({
    v dumpxml --inactive "$vm" | sources
    v snapshot-list "$vm" --name | sed '/^$/d' | while read -r n; do v snapshot-dumpxml "$vm" "$n" | sources; done
} | sort -u)
others=$(v list --all --uuid | while read -r u; do [ -n "$u" ] && [ "$u" != "$vm" ] && v dumpxml --inactive "$u" | sources; done)

if [ "$(v domstate "$vm")" != "shut off" ]; then v destroy "$vm" >/dev/null || exit 1; fi
v undefine "$vm" --managed-save --snapshots-metadata --checkpoints-metadata --nvram >/dev/null || exit 1
[ "$3" = disks ] || exit 0
refresh_pools
# Un disque dont un autre dépend attend que celui-ci soit effacé ; s'il est à une autre machine, il reste
todo=$(printf '%s\n' "$mine" | while read -r f; do case $f in ''|/dev/*) continue ;; esac; printf '%s\n' "$others" | grep -qxF -- "$f" || echo "$f"; done)
while [ -n "$todo" ]; do
    rest=$(printf '%s\n' "$todo" | while read -r f; do [ -z "$(dependent "$f")" ] && v vol-delete "$f" >/dev/null 2>&1 || echo "$f"; done)
    [ "$rest" = "$todo" ] && fail "Machine supprimée. Fichiers gardés : $(echo $todo)"
    todo=$rest
done
