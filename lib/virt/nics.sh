#!/bin/sh
# nics.sh URI [MACHINE] : applique des étapes lues sur l'entrée standard, séparées par \036. Chacune :
# une ligne « action argument », puis au besoin son XML. Actions :
# define-nic MAC, live-nic, add-nic, remove-nic MAC, bounce MAC,
# define-net NOM, restart-net NOM, start-net NOM, drop-host NOM, add-host NOM
URI=$1; . "$(dirname "$0")/common.sh"; vm=$2
work=$(mktemp -d) || exit 1; trap 'rm -rf "$work"' EXIT
on() { [ "$(v domstate "$1")" != "shut off" ]; }
active() { v net-list --name | sed 's/[[:space:]]*$//' | grep -qxF -- "$1"; }
WAIT=panneau-attente

# Carte d'une machine allumée : nic MACHINE MAC
nic() { v dumpxml "$1" | awk -v mac="$2" '/<interface /{b="";k=1} k{b=b $0 "\n"} /<\/interface>/{if(index(b,mac))printf "%s",b;k=0}'; }
# Cartes branchées sur un réseau : « machine mac », une par ligne
plugged() { for u in $(v list --uuid); do v domiflist "$u" | awk -v u="$u" -v n="$1" '$2=="network" && $3==n {print u, $NF}'; done; }
move() { nic "$1" "$2" | sed "s,<source network='[^']*'[^>]*/>,<source network='$3'/>," > "$work/nic"; v update-device "$1" "$work/nic" --live >/dev/null; }

# Un réseau qui redémarre laisse les machines allumées débranchées, et libvirt croit que rien n'a
# changé. Un passage par un réseau d'attente les rebranche vraiment
wait_on() { [ -s "$work/plugged" ] || return 0; echo "<network><name>$WAIT</name></network>" > "$work/wait"; v net-create "$work/wait" >/dev/null 2>&1; while read -r u m; do move "$u" "$m" $WAIT; done < "$work/plugged"; }
wait_off() {    # réseau
    [ -s "$work/plugged" ] || return 0
    while read -r u m; do
        state=$(v domif-getlink "$u" "$m" | awk '{print $NF}')
        v domif-setlink "$u" "$m" down >/dev/null
        move "$u" "$m" "$1" || bad="$bad $(v domname "$u")"
        # move garde l'état débranché : le système invité voit la coupure et redemande une adresse
        sleep 1; [ "$state" = down ] || v domif-setlink "$u" "$m" up >/dev/null
    done < "$work/plugged"
    v net-destroy $WAIT >/dev/null 2>&1
    [ -z "$bad" ] || fail "Rebranchement impossible pour :$bad. Éteins puis rallume."
}

step() {
    action=$1; arg=$2; xml=$3
    case $action in
    define-nic)
        # Remplace la carte dans la description complète : garde tout le reste, mots de passe compris
        v dumpxml --inactive --security-info "$vm" > "$work/old" || return 1
        awk -v mac="$arg" -v new="$xml" '
            /<interface /{b="";k=1} k{b=b $0 "\n"}
            /<\/interface>/{ if (index(b,mac) && !done) { while ((getline l < new) > 0) print l; done=1 } else printf "%s", b; k=0; next }
            !k{print} END{exit !done}' "$work/old" > "$work/new" || fail "Carte introuvable : elle a changé entre-temps"
        v define "$work/new" --validate >/dev/null ;;
    live-nic) v update-device "$vm" "$xml" --live >/dev/null 2>&1 || echo "##Enregistré ; prendra effet après une extinction complète" ;;
    add-nic)
        v attach-device "$vm" "$xml" --config >/dev/null || return 1
        if on "$vm"; then v attach-device "$vm" "$xml" --live >/dev/null 2>&1 || echo "##Carte ajoutée ; visible après une extinction complète"; fi ;;
    remove-nic)
        type=$(v domiflist "$vm" --inactive | awk -v m="$arg" '$NF==m {print $(NF-3)}')
        if on "$vm"; then
            live=$(v domiflist "$vm" | awk -v m="$arg" '$NF==m {print $(NF-3)}')
            [ -z "$live" ] || v detach-interface "$vm" "$live" --mac "$arg" --live >/dev/null 2>&1 || echo "##Carte retirée ; disparaîtra après une extinction complète"
        fi
        [ -z "$type" ] || v detach-interface "$vm" "$type" --mac "$arg" --config >/dev/null ;;
    bounce) v domif-setlink "$vm" "$arg" down >/dev/null && sleep 2 && v domif-setlink "$vm" "$arg" up >/dev/null ;;
    define-net) v net-dumpxml --inactive "$arg" > "$work/net-old"; v net-define "$xml" >/dev/null ;;
    restart-net)
        active "$arg" || return 0
        echo "@@Redémarrage du réseau $arg…"
        plugged "$arg" > "$work/plugged"; wait_on
        v net-destroy "$arg" >/dev/null
        if ! problem=$(v net-start "$arg" 2>&1); then
            [ -s "$work/net-old" ] && v net-define "$work/net-old" >/dev/null 2>&1
            v net-start "$arg" >/dev/null 2>&1; wait_off "$arg"
            fail "$problem"
        fi
        wait_off "$arg" ;;
    start-net)
        plugged "$arg" > "$work/plugged"
        v net-start "$arg" >/dev/null || return 1
        wait_on; wait_off "$arg" ;;
    drop-host) v net-update "$arg" delete ip-dhcp-host "$xml" --live >/dev/null 2>&1; true ;;
    add-host) v net-update "$arg" add ip-dhcp-host "$xml" --live >/dev/null ;;
    esac
}

awk -v d="$work" 'BEGIN{RS="\036"} {sub(/^\n+/,"")} length{f=sprintf("%s/step%03d",d,++n); printf "%s\n",$0 > f; close(f)}'
for f in "$work"/step*; do
    [ -f "$f" ] || continue
    read -r action arg < "$f"
    sed 1d "$f" > "$f.xml"
    step "$action" "$arg" "$f.xml" || exit 1
done
