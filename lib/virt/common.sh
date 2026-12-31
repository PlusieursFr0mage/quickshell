# Commun aux scripts : $URI vient du premier argument. Les messages de virsh sont lus en anglais
export LC_ALL=C.UTF-8 LANGUAGE=
v() { virsh -q -c "$URI" "$@"; }
fail() { echo "$1" >&2; exit 1; }
say() { echo "@@$1"; }       # étape en cours, affichée dans le panneau
pools() { v pool-list --name | sed 's/[[:space:]]*$//; /^$/d'; }
refresh_pools() { pools | while read -r p; do v pool-refresh "$p" >/dev/null 2>&1; done; }

# Réserve de disques « default », créée si elle manque
ensure_pool() {
    if ! v pool-info default >/dev/null 2>&1; then
        case $URI in
            *session*) dir=${XDG_DATA_HOME:-$HOME/.local/share}/libvirt/images ;;
            *) dir=/var/lib/libvirt/images ;;
        esac
        v pool-define-as default dir --target "$dir" >/dev/null || exit 1
        v pool-build default >/dev/null || exit 1
        v pool-autostart default >/dev/null
    fi
    v pool-info default | grep -q '^State:.*running' || v pool-start default >/dev/null || exit 1
}

# Copie un fichier dans la réserve : libvirt tourne sous un autre compte, qui ne peut pas entrer
# dans ton dossier personnel. import FICHIER NOM FORMAT → chemin dans $imported
import() {
    size=$(stat -L -c %s "$1") || fail "Fichier introuvable : $1"
    ensure_pool
    if v vol-info --bytes --pool default "$2" >/dev/null 2>&1; then
        have=$(v vol-info --bytes --pool default "$2" | sed -n 's/^Allocation: *\([0-9]*\).*/\1/p')
        [ "$3" = raw ] && [ "$(v vol-info --bytes --pool default "$2" | sed -n 's/^Capacity: *\([0-9]*\).*/\1/p')" = "$size" ] && [ "${have:-0}" -gt 0 ] || fail "Il existe déjà un fichier « $2 » dans les disques"
    else
        say "Copie de ${label:-$(basename "$1")}…"
        v vol-create-as default "$2" "$size"B --format raw >/dev/null || exit 1
        if ! v vol-upload --pool default "$2" "$1" >/dev/null; then
            v vol-delete --pool default "$2" >/dev/null 2>&1
            exit 1
        fi
        v pool-refresh default >/dev/null 2>&1
    fi
    imported=$(v vol-path --pool default "$2")
}

# Lisible tel quel par libvirt ? (déjà dans une réserve, ou ouvert à tous sur tout le chemin)
reachable() {
    case $URI in *session*) return 0 ;; esac
    v vol-info "$1" >/dev/null 2>&1 && return 0
    [ $((0$(stat -L -c %a "$1") & 4)) -ne 0 ] || return 1
    d=$(dirname "$(readlink -f "$1")")
    while [ "$d" != / ]; do
        [ $((0$(stat -c %a "$d") & 1)) -ne 0 ] || return 1
        d=$(dirname "$d")
    done
}

# Premier disque fondé sur celui-ci (instantané, copie légère) : l'effacer le détruirait
dependent() {
    x=$(printf '%s' "$1" | sed "s/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g")
    pools | while read -r p; do
        v vol-list "$p" | sed 's/[[:space:]]\{2,\}.*//; s/^[[:space:]]*//; /^$/d' | while read -r n; do
            v vol-dumpxml --pool "$p" "$n" | sed -n '/<backingStore>/,/<\/backingStore>/p' | grep -qF "<path>$x</path>" && echo "$n"
        done
    done | head -1
}
