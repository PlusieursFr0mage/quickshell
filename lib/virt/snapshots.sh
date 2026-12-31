#!/bin/sh
# snapshots.sh URI MACHINE list | create NOM | revert NOM | delete NOM
URI=$1; . "$(dirname "$0")/common.sh"; vm=$2
case $3 in
list)
    v snapshot-current "$vm" --name 2>/dev/null; printf '\036'
    v snapshot-list "$vm" --name | sed '/^$/d' | while read -r n; do v snapshot-dumpxml "$vm" "$n"; printf '\036'; done ;;
create)
    # Complet (mémoire comprise) si possible ; sinon les disques seuls, comme souvent en UEFI
    out=$(v snapshot-create-as "$vm" "$4" 2>&1) && exit
    case $out in
        *pflash*|*"internal snapshot"*|*"storage type raw"*|*raw*)
            v snapshot-create-as "$vm" "$4" --disk-only --atomic >/dev/null && echo "disques seuls" ;;
        *) fail "$out" ;;
    esac ;;
revert) v snapshot-revert "$vm" --snapshotname "$4" ;;
delete) v snapshot-delete "$vm" --snapshotname "$4" ;;
esac
