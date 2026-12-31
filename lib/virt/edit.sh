#!/bin/sh
# edit.sh URI MACHINE [réglage valeur]… : applique les réglages l'un après l'autre
# name, memory (Mo), cores, cd (chemin, vide pour éjecter), cdtarget, adddisk (Go),
# grow (cible:Go:chemin), autostart (on/off)
URI=$1; . "$(dirname "$0")/common.sh"; vm=$2; shift 2
running=; [ "$(v domstate "$vm")" = "shut off" ] || running=1
xml() { command -v virt-xml >/dev/null || fail "Il manque « virt-xml » : sudo dnf install virt-install"; virt-xml --connect "$URI" "$vm" "$@"; }
target=
while [ $# -ge 2 ]; do
    value=$2
    case $1 in
    name) v domrename "$vm" "$value" ;;
    memory) v setmaxmem "$vm" "${value}M" --config && v setmem "$vm" "${value}M" --config ;;
    cores) v setvcpus "$vm" "$value" --maximum --config && v setvcpus "$vm" "$value" --config ;;
    autostart) if [ "$value" = on ]; then v autostart "$vm"; else v autostart --disable "$vm"; fi ;;
    cdtarget) target=$value ;;
    cd)
        if [ -z "$value" ]; then
            v change-media "$vm" "$target" --eject --force --config ${running:+--live}
        else
            [ -r "$value" ] || v vol-info "$value" >/dev/null 2>&1 || fail "Fichier introuvable : $value"
            if ! reachable "$value"; then import "$value" "$(basename "$value")" raw; value=$imported; fi
            if [ -n "$target" ]; then v change-media "$vm" "$target" "$value" --update --force --config ${running:+--live}
            else xml --add-device --disk "path=$value,device=cdrom"; fi
        fi ;;
    adddisk) ensure_pool; xml --add-device --disk "size=$value,bus=virtio" ${running:+--update} ;;
    grow)
        t=${value%%:*}; rest=${value#*:}; size=${rest%%:*}; path=${rest#*:}
        if [ -n "$running" ]; then v blockresize "$vm" "$t" "${size}G"; else v vol-resize "$path" "${size}G"; fi ;;
    esac || exit 1
    shift 2
done
