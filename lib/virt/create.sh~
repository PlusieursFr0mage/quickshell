#!/bin/sh
# create.sh URI NOM SOURCE MÉMOIRE_Mo CŒURS DISQUE_Go RÉSEAU ARCH kvm|qemu
# SOURCE : une image ISO d'installation, ou un disque déjà prêt (qcow2, img, raw)
URI=$1; . "$(dirname "$0")/common.sh"
name=$2; source=$3; memory=$4; cores=$5; disk=$6; network=$7; arch=$8; type=$9
command -v virt-install >/dev/null || fail "Il manque « virt-install » : sudo dnf install virt-install"
v dominfo "$name" >/dev/null 2>&1 && fail "Il existe déjà une machine « $name »"
[ -r "$source" ] || v vol-info "$source" >/dev/null 2>&1 || fail "Fichier introuvable : $source"
ensure_pool

# Puces à deux sortes de cœurs (Apple…) : KVM peut échouer si la machine passe de l'une à l'autre.
# On la garde sur les plus rapides
vcpus=$cores
if [ "$type" = kvm ]; then
    best=$(cat /sys/devices/system/cpu/cpu[0-9]*/cpu_capacity 2>/dev/null | sort -n | tail -1)
    least=$(cat /sys/devices/system/cpu/cpu[0-9]*/cpu_capacity 2>/dev/null | sort -n | head -1)
    if [ -n "$best" ] && [ "$best" != "$least" ]; then
        fast=$(grep -lx "$best" /sys/devices/system/cpu/cpu[0-9]*/cpu_capacity | sed 's,.*/cpu\([0-9]*\)/.*,\1,' | sort -n | paste -sd, -)
        vcpus="$cores,cpuset=$fast"
    fi
fi

set -- --connect "$URI" --name "$name" --memory "$memory" --vcpus "$vcpus" --arch "$arch" --virt-type "$type" \
    --osinfo detect=on,require=off --network "network=$network" --graphics vnc --video virtio --noautoconsole
case $source in
    *.qcow2|*.QCOW2|*.img|*.raw)
        v vol-info --pool default "$name.qcow2" >/dev/null 2>&1 && fail "Il existe déjà un disque « $name.qcow2 »"
        if [ -r "$source" ]; then
            import "$source" "$name.qcow2" disk
        else
            say "Copie du disque…"
            from=$(v vol-pool "$source")
            v vol-clone --pool "$from" "$(v vol-info "$source" | sed -n 's/^Name: *//p')" "$name.qcow2" >/dev/null || exit 1
            imported=$(v vol-path --pool "$from" "$name.qcow2")
        fi
        v vol-resize "$imported" "${disk}G" >/dev/null 2>&1    # seulement si c'est plus grand
        set -- "$@" --import --disk "path=$imported,bus=virtio" ;;
    *)
        if ! reachable "$source"; then
            import "$source" "$(basename "$source")" raw
            source=$imported
        fi
        set -- "$@" --cdrom "$source" --disk "size=$disk,bus=virtio" ;;
esac
say "Création…"
virt-install "$@"
