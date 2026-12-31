#!/bin/sh
# storage.sh URI MACHINE : applique des étapes lues sur l'entrée standard, séparées par \036. Chacune :
# une ligne « action argument », puis au besoin son XML. Dans un XML ajouté, @CHEMIN@ et @FORMAT@
# sont ceux du disque préparé par new-volume, use-file ou use-device. Actions :
# new-volume Go FORMAT full|thin NOM, use-file CHEMIN, use-device /dev/…, add-disk CIBLE,
# define-disk CIBLE, remove-disk CIBLE, cd CIBLE:CHEMIN, grow CIBLE:Go:CHEMIN,
# limits CIBLE lecture écriture opérations, first CIBLE,
# folder CHEMIN, add-fs NOM, define-fs NOM, remove-fs NOM
URI=$1; here=$(dirname "$0"); . "$here/common.sh"; vm=$2
work=$(mktemp -d) || exit 1; trap 'rm -rf "$work"' EXIT
on() { [ "$(v domstate "$vm")" != "shut off" ]; }
xml() { printf '%s' "$1" | sed "s/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g; s/'/\&apos;/g"; }
path=; format=; created=

# Description enregistrée, complète (mots de passe compris), à modifier sur place
saved() { v dumpxml --inactive --security-info "$vm"; }
define() { v define "$1" --validate >/dev/null; }

# Remplace un bloc : swap ÉLÉMENT MARQUE FICHIER ; fichier vide : l'enlève
swap() {
    saved > "$work/old" || return 1
    awk -v tag="$1" -v key="$2" -v new="$3" '
        $0 ~ "^ *<" tag "[ >]" {b="";k=1} k{b=b $0 "\n"}
        $0 ~ "</" tag ">" && k { if (index(b,key) && !done) { while ((getline l < new) > 0) print l; done=1 } else printf "%s", b; k=0; next }
        !k{print} END{exit !done}' "$work/old" > "$work/new" || fail "Introuvable : la machine a changé entre-temps"
    define "$work/new"
}
# Même bloc, tel que la machine l'a en ce moment (--inactive : tel qu'enregistré)
block() { v dumpxml "$vm" $3 | awk -v tag="$1" -v key="$2" '$0 ~ "^ *<" tag "[ >]" {b="";k=1} k{b=b $0 "\n"} $0 ~ "</" tag ">" && k {if(index(b,key))printf "%s",b;k=0}'; }

# Le bus SCSI demande un contrôleur rapide, que libvirt n'ajoute pas toujours de lui-même
scsi() {
    grep -q "bus='scsi'" "$1" || return 0
    echo "<controller type='scsi' model='virtio-scsi'/>" > "$work/scsi"
    v dumpxml --inactive "$vm" | grep -q "<controller type='scsi'" || v attach-device "$vm" "$work/scsi" --config >/dev/null
    if on && ! v dumpxml "$vm" | grep -q "<controller type='scsi'"; then v attach-device "$vm" "$work/scsi" --live >/dev/null 2>&1; fi
    true
}
# virtiofs lit la mémoire de la machine : elle doit être partageable
share_memory() {
    saved > "$work/old" || return 1
    awk '
        /^ *<memoryBacking\/>/ {next}
        /^ *<memoryBacking>/ {have=1; print; print "    <access mode='"'shared'"'/>"; next}
        have==1 && /<access mode=/ {next}
        have==1 && /<(source type|hugepages)/ {source=1}
        have==1 && /<\/memoryBacking>/ { if (!source) print "    <source type='"'memfd'"'/>"; have=2 }
        {print}
        /^ *<\/?currentMemory/ && !seen {seen=NR}' "$work/old" > "$work/mem"
    grep -q '<memoryBacking>' "$work/mem" || sed "/^  <currentMemory/a\\
  <memoryBacking><source type='memfd'/><access mode='shared'/></memoryBacking>" "$work/mem" > "$work/mem2"
    [ -f "$work/mem2" ] || cp "$work/mem" "$work/mem2"
    grep -q "<access mode='shared'/>" "$work/mem2" || fail "Impossible de rendre la mémoire de la machine partageable"
    cmp -s "$work/old" "$work/mem2" || define "$work/mem2"
}
undo() { [ -z "$created" ] || v vol-delete "$created" >/dev/null 2>&1; }

step() {
    action=$1; arg=$2; file=$3
    case $action in
    new-volume)
        read -r size format full name <<A
$arg
A
        ensure_pool
        v vol-info --pool default "$name" >/dev/null 2>&1 && fail "Il existe déjà un disque « $name »"
        say "Création du disque…"
        set -- ; [ "$full" = full ] && set -- --allocation "${size}G"
        [ "$full" = full ] && [ "$format" = qcow2 ] && set -- "$@" --prealloc-metadata
        v vol-create-as default "$name" "${size}G" --format "$format" "$@" >/dev/null || return 1
        path=$(v vol-path --pool default "$name"); created=$path ;;
    use-file)
        path=$arg
        [ -r "$path" ] || v vol-info "$path" >/dev/null 2>&1 || fail "Fichier introuvable : $path"
        [ -d "$path" ] && fail "C’est un dossier : partage-le plutôt avec « + Dossier partagé »"
        if ! v vol-info "$path" >/dev/null 2>&1; then
            format=$(qemu-img info -U "$path" 2>/dev/null | sed -n 's/^file format: //p' | head -1)
            [ -z "$(qemu-img info -U "$path" 2>/dev/null | sed -n 's/^backing file: //p')" ] || fail "Ce disque dépend d’un autre fichier : passe par « Importer » dans l’onglet Disques"
            if ! reachable "$path"; then import "$path" "$(basename "$path")" "$format"; path=$imported; created=$path; fi
        else format=$(v vol-dumpxml "$path" | sed -n "/<target>/,/<\/target>/s/.*<format type='\([^']*\)'.*/\1/p" | head -1); fi
        # Image ISO et tout format inconnu : lus tels quels
        case $format in qcow2|vmdk|vdi|vhdx|vpc|qed) ;; *) format=raw ;; esac ;;
    use-device)
        [ -b "$arg" ] || fail "Ce disque n’est plus branché"
        [ -z "$(lsblk -nro MOUNTPOINTS "$arg" | tr -d '[:space:]')" ] || fail "Ce disque est utilisé par l’ordinateur : démonte-le d’abord"
        path=$arg; format=raw
        # Nom stable d'un branchement à l'autre
        for l in /dev/disk/by-id/*; do [ "$(readlink -f "$l")" = "$(readlink -f "$arg")" ] && path=$l && break; done ;;
    add-disk)
        awk -v p="$(xml "$path")" -v f="$format" 'function r(s,k,n, i){ i=index(s,k); return i ? substr(s,1,i-1) n substr(s,i+length(k)) : s } {print r(r($0,"@CHEMIN@",p),"@FORMAT@",f)}' "$file" > "$work/disk"
        scsi "$work/disk"
        v attach-device "$vm" "$work/disk" --config >/dev/null || { undo; exit 1; }
        if on; then v attach-device "$vm" "$work/disk" --live >/dev/null 2>&1 || echo "##Enregistré ; visible après une extinction complète"; fi ;;
    define-disk) scsi "$file"; swap disk "<target dev='$arg'" "$file" || return 1
        if on; then echo "##Enregistré ; prendra effet après une extinction complète"; fi ;;
    remove-disk)
        if on && [ -n "$(block disk "<target dev='$arg'")" ]; then
            v detach-disk "$vm" "$arg" --live >/dev/null 2>&1; sleep 1
            [ -z "$(block disk "<target dev='$arg'")" ] || echo "##Retiré des réglages ; débranché après une extinction complète"
        fi
        v detach-disk "$vm" "$arg" --config >/dev/null ;;
    cd) sh "$here/edit.sh" "$URI" "$vm" cdtarget "${arg%%:*}" cd "${arg#*:}" ;;
    grow) sh "$here/edit.sh" "$URI" "$vm" grow "$arg" ;;
    limits)     # à chaud ; les réglages enregistrés passent par define-disk
        on || return 0
        read -r t r w n <<A
$arg
A
        v blkdeviotune "$vm" "$t" --read-bytes-sec "$r" --write-bytes-sec "$w" --total-iops-sec "$n" --live >/dev/null 2>&1 || echo "##Enregistré ; prendra effet après une extinction complète" ;;
    first)
        # L'ordre par appareil remplace l'ordre général : la cible d'abord, puis les autres comme avant
        saved > "$work/old" || return 1
        awk -v key="<target dev='$arg'" '
            { l[NR]=$0 }
            /^ *<(disk|interface|hostdev|redirdev)[ >]/ {s=NR; o=0; hit=0; disk=($0 ~ /<disk/); cd=($0 ~ /device=.cdrom/)}
            /<os[ >]/ {inos=1} /<\/os>/ {inos=0}
            inos && /<boot dev=/ {drop[NR]=1; if ($0 ~ /cdrom/) wantcd=++g; else if ($0 ~ /hd/) wanthd=++g; else if ($0 ~ /network/) wantnet=++g}
            /<boot order=/ {drop[NR]=1; match($0,/[0-9]+/); o=substr($0,RSTART,RLENGTH)+0; any=1}
            s && index($0,key) {hit=1}
            s && /^ *<\/(disk|interface|hostdev|redirdev)>/ {n++; end[n]=NR; ord[n]=o; me[n]=(hit&&disk); kind[n]=disk?(cd?"cd":"hd"):($0 ~ /interface/?"net":""); s=0}
            END {
                for (i=1;i<=n;i++) { if (me[i]) {rank[i]=0; continue}
                    if (any) rank[i]=ord[i]; else { w=kind[i]=="cd"?wantcd:kind[i]=="hd"?wanthd:kind[i]=="net"?wantnet:0; rank[i]=w?w*1000+i:0 } }
                pos=1; for (i=1;i<=n;i++) if (me[i]) at[end[i]]=pos++
                while (1) { b=0; for (i=1;i<=n;i++) if (!me[i] && rank[i]>0 && (!b || rank[i]<rank[b])) b=i; if (!b) break; at[end[b]]=pos++; rank[b]=0 }
                for (i=1;i<=NR;i++) { if (i in at) print "      <boot order=\x27" at[i] "\x27/>"; if (!(i in drop)) print l[i] }
            }' "$work/old" > "$work/new"
        define "$work/new" ;;
    folder)
        [ -e "$arg" ] && [ ! -d "$arg" ] && fail "Ce n’est pas un dossier : $arg"
        if [ ! -d "$arg" ]; then
            mkdir -p "$arg" || fail "Impossible de créer $arg"
            # Dossier neuf : étiqueté tout de suite pour les machines virtuelles (SELinux)
            command -v chcon >/dev/null && chcon -t svirt_image_t "$arg" 2>/dev/null; true
        fi ;;
    add-fs)
        share_memory || return 1
        v attach-device "$vm" "$file" --config >/dev/null || return 1
        if on; then v attach-device "$vm" "$file" --live >/dev/null 2>&1 || echo "##Dossier enregistré ; éteins complètement la machine puis rallume-la pour qu’elle le voie"; fi ;;
    define-fs) share_memory && swap filesystem "<target dir='$(xml "$arg")'" "$file" || return 1
        if on; then echo "##Enregistré ; prendra effet après une extinction complète"; fi ;;
    remove-fs)
        block filesystem "<target dir='$(xml "$arg")'" > "$work/fs"
        if on && [ -s "$work/fs" ]; then
            v detach-device "$vm" "$work/fs" --live >/dev/null 2>&1; sleep 1
            [ -z "$(block filesystem "<target dir='$(xml "$arg")'")" ] || echo "##Partage retiré ; la machine le perdra à l’extinction complète"
        fi
        swap filesystem "<target dir='$(xml "$arg")'" /dev/null ;;
    esac
}

awk -v d="$work" 'BEGIN{RS="\036"} {sub(/^\n+/,"")} length{f=sprintf("%s/step%03d",d,++n); printf "%s\n",$0 > f; close(f)}'
for f in "$work"/step*; do
    [ -f "$f" ] || continue
    read -r action arg < "$f"
    sed 1d "$f" > "$f.xml"
    step "$action" "$arg" "$f.xml" || exit 1
done
