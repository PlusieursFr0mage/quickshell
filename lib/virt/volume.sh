#!/bin/sh
# volume.sh URI action… : disques des réserves
#   create NOM Go FORMAT full|thin [BASE]        disque vide, ou léger fondé sur un autre
#   copy CHEMIN NOM FORMAT full|thin keep|use|swap   copie, conversion, compactage ;
#        use : les machines passent à la copie ; swap : et l'ancien est effacé
#   import FICHIER NOM FORMAT                    qcow2, raw, vmdk, vdi, vhdx…
#   export CHEMIN FICHIER FORMAT
URI=$1; here=$(dirname "$0"); . "$here/common.sh"; shift
xml() { printf '%s' "$1" | sed "s/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g; s/'/\&apos;/g"; }
work=$(mktemp -d "${XDG_CACHE_HOME:-/var/tmp}/panneau-vm.XXXXXX" 2>/dev/null) || work=$(mktemp -d) || exit 1
trap 'rm -rf "$work"' EXIT; trap 'exit 1' INT TERM
free() { v vol-info --pool "$1" "$2" >/dev/null 2>&1 && fail "Il existe déjà un disque « $2 »"; true; }
field() { v vol-dumpxml "$1" | sed -n "s/.*<$2[^>]*>\([0-9]*\)<.*/\1/p" | head -1; }
kind() { v vol-dumpxml "$1" | sed -n "/<target>/,/<\/target>/s/.*<format type='\([^']*\)'.*/\1/p" | head -1; }
# Machines qui utilisent ce disque : users CHEMIN [option de list]
users() { p=$(xml "$1"); for u in $(v list --uuid ${2:---all}); do { v dumpxml --inactive "$u"; [ "$2" ] && v dumpxml "$u"; } | grep -qF "='$p'" && echo "$u"; done; }
still() { for u in $(users "$1" --state-running) $(users "$1" --state-paused); do fail "Éteins d’abord « $(v domname "$u") » : elle écrit sur ce disque"; done; }

case $1 in
create)
    ensure_pool; free default "$2"
    set -- "$@" ""; base=$6
    if [ -n "$base" ]; then
        still "$base"
        v vol-create-as default "$2" "${3}G" --format qcow2 --backing-vol "$base" --backing-vol-format "$(kind "$base")" >/dev/null
    else
        n=$2 g=$3 f=$4 full=$5; set --
        [ "$full" = full ] && set -- --allocation "${g}G"
        [ "$full" = full ] && [ "$f" = qcow2 ] && set -- "$@" --prealloc-metadata
        v vol-create-as default "$n" "${g}G" --format "$f" "$@" >/dev/null
    fi ;;
copy)
    src=$2 name=$3 format=$4 full=$5 after=$6
    still "$src"
    pool=$(v vol-pool "$src") || exit 1; free "$pool" "$name"
    if [ "$after" != keep ]; then
        for u in $(users "$src"); do
            [ -z "$(v snapshot-list "$u" --name | sed '/^$/d')" ] || fail "« $(v domname "$u") » a des instantanés, qu’une copie ne garde pas : supprime-les d’abord"
            v list --all --with-managed-save --uuid | grep -qF "$u" && fail "« $(v domname "$u") » a un état enregistré : démarre-la puis éteins-la d’abord"
        done
    fi
    if [ "$after" = swap ]; then base=$(dependent "$src"); [ -z "$base" ] || fail "Sert de base à « $base » : garde l’ancien disque"; fi
    bytes=$(field "$src" capacity)
    alloc=0; [ "$full" = full ] && alloc=$bytes
    echo "<volume><name>$(xml "$name")</name><capacity unit='bytes'>$bytes</capacity><allocation unit='bytes'>$alloc</allocation><target><format type='$format'/></target></volume>" > "$work/vol"
    say "Copie du disque…"
    old=$(v vol-info "$src" | sed -n 's/^Name: *//p')
    v vol-create-from "$pool" "$work/vol" --inputpool "$pool" "$old" >/dev/null || exit 1
    new=$(v vol-path --pool "$pool" "$name")
    [ "$after" = keep ] && exit 0
    say "Branchement de la copie…"
    a="='$(xml "$src")'"; b="='$(xml "$new")'"
    for u in $(users "$src"); do
        v dumpxml --inactive --security-info "$u" | awk -v a="$a" -v b="$b" -v f="$format" '
            /^ *<disk[ >]/ {n=0;k=1} k{l[++n]=$0} !k{print}
            /<\/disk>/ && k { hit=0; for(i=1;i<=n;i++) if (index(l[i],a)) hit=1
                skip=0
                for(i=1;i<=n;i++) { s=l[i]
                    if (hit) { if (s ~ /<backingStore>/) skip=1
                        if (skip || s ~ /<backingStore\/>/) { if (s ~ /<\/backingStore>/) skip=0; continue }
                        if ((p=index(s,a))) s=substr(s,1,p-1) b substr(s,p+length(a))
                        if (s ~ /<driver /) sub(/ type=\x27[^\x27]*\x27/, " type=\x27" f "\x27", s) }
                    print s }
                k=0 }' > "$work/dom"
        v define "$work/dom" --validate >/dev/null || fail "La copie est prête, mais « $(v domname "$u") » garde l’ancien disque"
    done
    [ "$after" = swap ] || exit 0
    sh "$here/remove-volume.sh" "$URI" "$src" >/dev/null ;;
import)
    [ -r "$2" ] || fail "Fichier introuvable : $2"
    command -v qemu-img >/dev/null || fail "Il manque « qemu-img » : sudo dnf install qemu-img"
    ensure_pool; free default "$3"
    info=$(qemu-img info -U "$2" 2>&1) || fail "Ce fichier n’est pas un disque lisible"
    from=$2
    if [ "$(echo "$info" | sed -n 's/^file format: //p' | head -1)" != "$4" ] || echo "$info" | grep -q '^backing file:'; then
        say "Conversion…"
        qemu-img convert -O "$4" "$2" "$work/disk" || exit 1
        from=$work/disk
    fi
    label=$(basename "$2"); import "$from" "$3" "$4" ;;
export)
    still "$2"
    [ -e "$3" ] && fail "Ce fichier existe déjà : $3"
    [ -w "$(dirname "$3")" ] || fail "Impossible d’écrire dans $(dirname "$3")"
    v vol-dumpxml "$2" | grep -q '<backingStore>' && fail "Ce disque dépend d’un autre : fais-en d’abord une copie complète"
    part="$3.partiel"; trap 'rm -rf "$work" "$part"' EXIT
    # Le compte de libvirt garde ses fichiers pour lui : le contenu passe par libvirt
    say "Lecture du disque…"
    v vol-download "$2" "$part" --sparse >/dev/null || v vol-download "$2" "$part" >/dev/null || exit 1
    if [ "$(kind "$2")" = "$4" ]; then mv "$part" "$3"
    else
        say "Conversion…"
        qemu-img convert -f "$(kind "$2")" -O "$4" "$part" "$3" || { rm -f "$3"; exit 1; }
    fi ;;
esac
