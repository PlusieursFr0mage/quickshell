#!/bin/sh
# read.sh URI [refresh] : état complet de libvirt, en sections séparées par \036 :
# version, machines, états, démarrage auto, états enregistrés, adresses, réseaux, réseaux actifs,
# réseaux auto, réserves, disques, machines allumées telles qu'elles tournent, réseaux enregistrés,
# cartes de l'ordinateur, outils présents, disques de l'ordinateur
URI=$1; . "$(dirname "$0")/common.sh"
command -v virsh >/dev/null || { printf missing; exit; }
# Demande au système si l'accès est permis, sans faire surgir de fenêtre de mot de passe
case $URI in
    *system*)
        if [ "$(id -u)" != 0 ] && command -v pkcheck >/dev/null; then
            pkcheck --action-id org.libvirt.unix.manage --process $$ >/dev/null 2>&1
            # 1 à 3 : refusé, ou mot de passe demandé. Au-delà : pkcheck lui-même a échoué, on essaie quand même
            case $? in 1|2|3) printf 'error\nauthentication unavailable'; exit ;; esac
        fi ;;
esac
version=$(v version 2>&1 </dev/null) || { printf 'error\n%s' "$version"; exit; }
[ "$2" = refresh ] && refresh_pools
cut() { printf '\036'; }
batch() { [ -n "$1" ] && v "$1" 2>/dev/null; cut; }

printf '%s' "$version"; cut
all=$(v list --all --uuid)
batch "$(for u in $all; do printf 'dumpxml --inactive %s;' "$u"; done)"
v domstats --state 2>/dev/null; cut
v list --all --autostart --uuid; cut
v list --all --with-managed-save --uuid; cut
batch "$(for u in $(v list --state-running --uuid); do printf 'echo @%s;domifaddr %s;domifaddr %s --source agent;domifaddr %s --source arp;' "$u" "$u" "$u" "$u"; done)"
batch "$(for u in $(v net-list --all --uuid); do printf 'net-dumpxml %s;' "$u"; done)"
v net-list --uuid; cut
v net-list --all --autostart --uuid; cut
v pool-list --all --details; cut
batch "$(pools | while read -r p; do
    printf 'echo @%s;' "$p"
    v vol-list "$p" | sed 's/[[:space:]]\{2,\}.*//; s/^[[:space:]]*//; /^$/d' | while read -r n; do printf 'vol-dumpxml --pool "%s" "%s";' "$p" "$n"; done
done)"
batch "$(for u in $(v list --uuid); do printf 'dumpxml %s;' "$u"; done)"
batch "$(for u in $(v net-list --all --uuid); do printf 'net-dumpxml --inactive %s;' "$u"; done)"
for d in /sys/class/net/*; do
    n=${d##*/}
    if [ -d "$d/bridge" ]; then echo "$n bridge"
    elif [ -d "$d/wireless" ] || [ -e "$d/phy80211" ]; then echo "$n wifi"
    elif [ -e "$d/device" ]; then echo "$n cable"; fi
done; cut
grep -lq virtiofsd /usr/share/qemu/vhost-user/*.json 2>/dev/null && echo virtiofsd; cut
lsblk -Jbpo NAME,SIZE,TYPE,TRAN,MODEL,MOUNTPOINTS 2>/dev/null
