#!/bin/sh
# network.sh URI create NOM | remove RÉSEAU
URI=$1; . "$(dirname "$0")/common.sh"
case $2 in
create)
    v net-info "$3" >/dev/null 2>&1 && fail "Il existe déjà un réseau « $3 »"
    # Première plage 192.168.x.0/24 libre à partir de 123
    used=$(for u in $(v net-list --all --uuid); do v net-dumpxml "$u"; done; ip -4 -o addr 2>/dev/null)
    x=123; while printf '%s' "$used" | grep -q "192\.168\.$x\."; do x=$((x + 1)); done
    f=$(mktemp) || exit 1; trap 'rm -f "$f"' EXIT
    cat > "$f" <<X
<network><name>$3</name><forward mode='nat'/><ip address='192.168.$x.1' netmask='255.255.255.0'>
<dhcp><range start='192.168.$x.2' end='192.168.$x.254'/></dhcp></ip></network>
X
    v net-define "$f" >/dev/null && v net-start "$3" >/dev/null && v net-autostart "$3" >/dev/null ;;
remove)
    v net-destroy "$3" >/dev/null 2>&1
    v net-undefine "$3" >/dev/null ;;
esac
