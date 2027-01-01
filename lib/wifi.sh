#!/bin/sh
# Toutes les commandes nmcli de Musen.
# Les mots de passe arrivent par l'entrée standard, jamais en argument :
# ils n'apparaissent donc pas dans la liste des processus.
export LC_ALL=C.UTF-8
unset NMCLI_COLORS

# Lignes « MUSEN clé valeur » lues par Network.qml
say() { printf 'MUSEN\t%s\t%s\n' "$1" "$2"; }

# État complet, sections séparées par le caractère RS
state() {
    command -v nmcli >/dev/null 2>&1 || { printf 'nonmcli'; exit 0; }
    radio=$(nmcli -t -f WIFI-HW,WIFI radio 2>/dev/null) || { printf 'stopped'; exit 0; }
    printf '%s\036' "$radio"
    nmcli -t -f DEVICE,TYPE,STATE,CONNECTION,CON-UUID device 2>/dev/null
    printf '\036'
    nmcli -t -f IN-USE,SSID,BSSID,CHAN,FREQ,RATE,SIGNAL,SECURITY,DEVICE device wifi list --rescan no 2>/dev/null
    printf '\036'
    profiles=$(nmcli -t -f UUID,TYPE,TIMESTAMP,ACTIVE connection show 2>/dev/null | grep ':802-11-wireless:')
    printf '%s\036' "$profiles"
    ids=$(printf '%s\n' "$profiles" | cut -d: -f1)
    # shellcheck disable=SC2086
    [ -n "$ids" ] && nmcli -t -f connection.uuid,connection.id,connection.autoconnect,connection.metered,802-11-wireless.ssid,802-11-wireless.mode,802-11-wireless.hidden,802-11-wireless-security.key-mgmt connection show $ids 2>/dev/null
    printf '\036'
    for dev in $(nmcli -t -f DEVICE,TYPE device 2>/dev/null | sed -n 's/:wifi$//p'); do
        nmcli -t -f GENERAL.DEVICE,GENERAL.HWADDR,GENERAL.DRIVER,IP4.ADDRESS,IP4.GATEWAY,IP4.DNS,IP6.ADDRESS,IP6.GATEWAY device show "$dev" 2>/dev/null
        echo
    done
}

read_password() {
    nmcli -s -e no -g 802-11-wireless-security.psk connection show uuid "$1" 2>/dev/null
}

# Écrit le mot de passe lu sur l'entrée standard dans un profil
write_password() {
    IFS= read -r password
    printf 'set 802-11-wireless-security.psk %s\nsave persistent\nquit\n' "$password" \
        | nmcli connection edit uuid "$1" >/dev/null 2>&1
    # nmcli ne signale pas toujours un refus : on relit
    [ "$(read_password "$1")" = "$password" ] && return 0
    echo "Error: psk: property is invalid"
    return 1
}

# Active un profil ; en cas d'échec ou d'annulation, « $new » est effacé
activate() {
    uuid=$1 dev=$2 new=$3
    out=$(mktemp)
    trap 'kill $job 2>/dev/null; nmcli connection down uuid "$uuid" >/dev/null 2>&1; [ -n "$new" ] && nmcli connection delete uuid "$uuid" >/dev/null 2>&1; rm -f "$out"; exit 1' TERM INT HUP
    nmcli -w 40 connection up uuid "$uuid" ifname "$dev" >"$out" 2>&1 &
    job=$!
    wait $job
    code=$?
    if [ $code -eq 0 ]; then
        say ok "$uuid"
    else
        [ -n "$new" ] && nmcli connection delete uuid "$uuid" >/dev/null 2>&1
        say error "$(grep -m1 '^Error' "$out" || head -n1 "$out")"
    fi
    rm -f "$out"
}

# create INTERFACE SSID SÉCURITÉ(none|wpa-psk|sae|owe) MASQUÉ(yes|no)
create() {
    dev=$1 ssid=$2 security=$3 hidden=$4
    set -- type wifi con-name "$ssid" ssid "$ssid" 802-11-wireless.hidden "$hidden"
    if [ "$security" = none ]; then
        set -- "$@" connection.autoconnect yes
    elif [ "$security" = owe ]; then
        set -- "$@" 802-11-wireless-security.key-mgmt owe connection.autoconnect yes
    else
        # Pas de connexion automatique tant que le mot de passe n'est pas écrit
        set -- "$@" 802-11-wireless-security.key-mgmt "$security" connection.autoconnect no
    fi
    answer=$(nmcli connection add "$@" 2>&1) || { say error "$answer"; return; }
    uuid=$(printf '%s' "$answer" | sed -n 's/.*(\([0-9a-f-]\{36\}\)) successfully added.*/\1/p')
    case $security in
    wpa-psk | sae)
        reason=$(write_password "$uuid") || { nmcli connection delete uuid "$uuid" >/dev/null 2>&1; say error "$reason"; return; }
        # À part : dans l'éditeur, nmcli demanderait une confirmation
        nmcli connection modify uuid "$uuid" connection.autoconnect yes >/dev/null 2>&1
        ;;
    esac
    activate "$uuid" "$dev" new
}

# Réglages d'adresse, de DNS et de carte d'un profil
settings() {
    nmcli -t -e no -f ipv4.method,ipv4.addresses,ipv4.gateway,ipv4.dns,ipv4.ignore-auto-dns,ipv6.method,ipv6.addresses,ipv6.gateway,ipv6.dns,ipv6.ignore-auto-dns,802-11-wireless.cloned-mac-address,802-11-wireless.powersave connection show uuid "$1" 2>/dev/null
}

# configure PROFIL INTERFACE save|reapply|up NOMBRE nouveaux… anciens…
# (paires « propriété valeur » ; NOMBRE = arguments des nouveaux réglages)
# Si la connexion ne repart pas, les anciens réglages sont remis
configure() {
    uuid=$1 dev=$2 mode=$3 count=$4
    shift 4
    new='' old='' i=1
    for _ in "$@"; do
        if [ $i -le "$count" ]; then new="$new \"\${$i}\""; else old="$old \"\${$i}\""; fi
        i=$((i + 1))
    done
    answer=$(eval "nmcli connection modify uuid \"\$uuid\" $new" 2>&1) || { say error "$answer"; return; }
    case $mode in
    save) say ok ""; return ;;
    # Applique sans couper la connexion, quand c'est possible
    reapply) nmcli -w 20 device reapply "$dev" >/dev/null 2>&1 && { say ok ""; return; } ;;
    esac
    answer=$(nmcli -w 40 connection up uuid "$uuid" ifname "$dev" 2>&1) && { say ok ""; return; }
    eval "nmcli connection modify uuid \"\$uuid\" $old" >/dev/null 2>&1
    nmcli -w 40 connection up uuid "$uuid" ifname "$dev" >/dev/null 2>&1
    say restored "$answer"
}

run() {
    answer=$("$@" 2>&1) && say ok "" || say error "$answer"
}

command=$1
shift
case $command in
state) state ;;
scan) nmcli device wifi rescan ifname "$1" 2>/dev/null ;;
create) create "$@" ;;
up) activate "$1" "$2" "" ;;
repass) reason=$(write_password "$1") && activate "$1" "$2" "" || say error "$reason" ;;
settings) settings "$1" ;;
configure) configure "$@" ;;
wake) run nmcli -w 40 device connect "$1" ;;
renew) run nmcli -w 40 connection up uuid "$1" ifname "$2" ;;
down) run nmcli device disconnect "$1" ;;
forget) run nmcli connection delete uuid "$1" ;;
set) run nmcli connection modify uuid "$1" "$2" "$3" ;;
radio) run nmcli radio wifi "$1" ;;
password) read_password "$1" ;;
esac
