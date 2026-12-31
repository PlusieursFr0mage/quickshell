import QtQuick
import qs.components
import qs.config
import qs.services

// Cartes réseau d'une machine : branchement, adresse, DNS, matériel et débit
Item {
    id: root
    // Toujours la version à jour de la machine
    readonly property var machine: Virt.view === "nics" && Virt.target ? Virt.machines.find(m => m.key === Virt.target.key) || Virt.target : null
    readonly property bool busy: machine !== null && Virt.busy[machine.key] !== undefined
    property string current: ""         // adresse MAC de la carte affichée ; vide : nouvelle carte
    readonly property var nic: machine ? machine.nics.find(n => n.mac === current) || null : null
    property var before: ({})

    property string kind: "network"
    property string source: ""
    property string model: "virtio"
    property bool link: true
    property bool isolated: false

    readonly property var network: Nics.networkFor(kind, source, Virt.networks)
    readonly property bool bridged: kind === "network" || kind === "bridge" || kind === "other"
    readonly property bool managed: network !== null && network.dhcp       // libvirt y distribue les adresses
    readonly property var bridges: Virt.hostCards.filter(c => c.kind === "bridge")
    readonly property var cables: Virt.hostCards.filter(c => c.kind !== "bridge")
    readonly property bool wifi: Virt.hostCards.some(c => c.name === source && c.kind === "wifi")

    readonly property var form: ({
            kind: kind, source: source, model: model, link: link, isolated: isolated, mac: mac.text.trim().toLowerCase(),
            ip: managed ? ip.text.trim() : "", name: managed ? hostname.text.trim() : "", dns: managed ? Nics.list(dns.text).join(", ") : "",
            // Réglages que libvirt refuse sur certains branchements
            mtu: bridged ? mtu.text.trim() : "", down: kind !== "user" ? down.text.trim() : "", up: kind !== "user" ? up.text.trim() : ""
        })
    readonly property bool changed: nic === null || Object.keys(form).some(k => form[k] !== before[k])
    readonly property string problem: {
        const f = form
        if (machine === null)
            return ""
        const speed = t => t === "" || Number(t.replace(",", ".")) > 0
        const taken = network ? network.hosts.find(h => h.ip === f.ip && h.mac !== f.mac && h.mac !== current) : undefined
        return (f.kind === "network" || f.kind === "bridge" || f.kind === "direct") && f.source === "" ? "Choisis à quoi brancher la carte"
            : !/^([0-9a-f]{2}:){5}[0-9a-f]{2}$/.test(f.mac) || parseInt(f.mac[1], 16) % 2 === 1 ? "Adresse MAC invalide : le bouton « Au hasard » en propose une"
            : Virt.machines.some(m => m.nics.some(n => n.mac === f.mac && !(m.key === machine.key && n.mac === current))) ? "Cette adresse MAC est déjà utilisée par une autre carte"
            : f.ip !== "" && Nics.number(f.ip) < 0 ? "Adresse IP invalide : 192.168.122.50 par exemple"
            : f.ip !== "" && !Nics.within(f.ip, network.address, Number(network.prefix)) ? "L’adresse doit être dans le réseau " + network.address + "/" + network.prefix
            : f.ip !== "" && f.ip === network.address ? "Cette adresse est celle de l’ordinateur dans ce réseau"
            : taken ? "Adresse déjà réservée à " + (taken.name || taken.mac)
            : f.name !== "" && f.ip === "" ? "Un nom demande aussi une adresse fixe"
            : f.name !== "" && !/^[a-zA-Z0-9]([a-zA-Z0-9.-]*[a-zA-Z0-9])?$/.test(f.name) ? "Nom invalide : lettres, chiffres et tirets"
            : Nics.list(f.dns).some(d => !Nics.isIp(d)) ? "DNS : des adresses IP, par exemple 1.1.1.1, 9.9.9.9"
            : f.mtu !== "" && !(/^\d+$/.test(f.mtu) && Number(f.mtu) >= 576 && Number(f.mtu) <= 65535) ? "MTU entre 576 et 65535 ; 1500 d’habitude"
            : !speed(f.down) || !speed(f.up) ? "Débit en Mbit/s : 100 par exemple" : ""
    }
    // Réglages enregistrés que la machine allumée n'a pas encore pris
    readonly property bool waiting: nic !== null && machine.running && (nic.now === null || ["kind", "source", "model", "mtu", "link", "isolated", "down", "up"].some(k => nic.now[k] !== nic[k]))
    // Un DNS modifié oblige à redémarrer le réseau
    readonly property int disturbed: network && network.active && form.dns !== (before.dns || "") ? network.running : 0

    function load() {
        const f = nic ? Nics.formOf(nic, Virt.networks) : {
            kind: "network", source: (Virt.networks.find(n => n.name === "default") || Virt.networks[0] || { name: "" }).name, model: "virtio", link: true, isolated: false,
            mac: Nics.randomMac(), ip: "", name: "", dns: "", mtu: "", down: "", up: ""
        }
        before = f
        kind = f.kind
        source = f.source
        model = f.model
        link = f.link
        isolated = f.isolated
        mac.text = f.mac
        ip.text = f.ip
        hostname.text = f.name
        dns.text = f.dns
        mtu.text = f.mtu
        down.text = f.down
        up.text = f.up
    }
    function choose(address) {
        current = address
        load()
    }
    function first() {
        choose(machine && machine.nics.length > 0 ? machine.nics[0].mac : "")
    }
    Component.onCompleted: if (Virt.view === "nics") first()
    Connections {
        target: Virt
        function onViewChanged() {
            if (Virt.view === "nics")
                root.first()
        }
    }
    // Change de réseau : une adresse fixe de l'ancien n'y a plus de sens
    function plug(target) {
        source = target
        const kept = before.source === target && before.ip ? before.ip : ip.text.trim()
        const fits = managed && Nics.number(kept) >= 0 && Nics.within(kept, network.address, Number(network.prefix))
        ip.text = fits ? kept : ""
        hostname.text = !fits ? "" : before.source === target && before.name ? before.name : hostname.text
    }
    function submit() {
        if (machine === null || problem !== "" || busy || !changed)
            return
        const address = form.mac
        // La page reste ouverte : la liste se relit, puis la carte se recharge
        Virt.saveNic(machine, nic, form, () => reload.expect(address))
    }
    // Recharge le formulaire quand la machine relue contient la carte enregistrée
    Connections {
        id: reload
        property string wanted: ""
        property int since: 0
        function expect(address) {
            since = Virt.reads
            wanted = address
        }
        target: Virt
        function onMachinesChanged() {
            if (reload.wanted === "" || root.machine === null)
                return
            // Lecture commencée avant la fin du changement : la suivante sera la bonne
            if (Virt.lastRead <= reload.since)
                return
            const address = reload.wanted
            reload.wanted = ""
            // Une fois les propriétés de la page à jour elles aussi
            Qt.callLater(() => address === "-" ? root.first() : root.choose(address))
        }
    }

    // ── Cartes ──
    Flow {
        id: tabs
        width: parent.width
        spacing: 6

        Repeater {
            model: root.machine ? root.machine.nics : []

            Chip {
                required property var modelData
                required property int index
                text: "Carte " + (index + 1) + "  ·  " + (modelData.source || "utilisateur")
                selected: root.current === modelData.mac
                onClicked: root.choose(modelData.mac)
            }
        }
        Chip {
            text: "+ Ajouter une carte"
            selected: root.nic === null
            onClicked: root.choose("")
        }
    }

    Flickable {
        id: flick
        anchors.top: tabs.bottom
        anchors.topMargin: 14
        anchors.bottom: footer.top
        anchors.bottomMargin: 10
        width: parent.width
        contentHeight: column.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: column
            width: parent.width - 8
            spacing: 14

            // État du moment
            CutRect {
                width: parent.width
                height: 44
                radius: 10
                visible: root.nic !== null
                color: Theme.lacquer

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.right: nowActions.left
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: root.nic === null || root.machine === null ? "" : !root.machine.running ? "Machine éteinte" : root.nic.now === null ? "Carte visible au prochain allumage"
                        : root.nic.addresses.length > 0 ? root.nic.addresses.join("   ") : "Pas encore d’adresse connue"
                    color: root.nic !== null && root.nic.addresses.length > 0 ? Theme.gold : Theme.mutedColor
                    font.family: Theme.monoFont
                    font.pixelSize: 12
                }
                Row {
                    id: nowActions
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6
                    enabled: !root.busy

                    Chip {
                        visible: root.nic !== null && root.nic.addresses.length > 0
                        text: "Copier"
                        onClicked: Virt.copy(root.nic.addresses[0])
                    }
                    Chip {
                        visible: root.nic !== null && root.nic.now !== null && root.nic.now.link
                        text: "Rebrancher"
                        onClicked: Virt.bounceNic(root.machine, root.nic)
                    }
                    ConfirmChip {
                        label: "Retirer la carte"
                        question: "Confirmer"
                        onConfirmed: Virt.removeNic(root.machine, root.nic, () => reload.expect("-"))
                    }
                }
            }

            // Branchement
            Column {
                width: parent.width
                spacing: 7

                FormLabel {
                    text: "Branchée sur"
                }
                Choice {
                    options: [["network", "Réseau virtuel"]].concat(root.bridges.length > 0 || root.kind === "bridge" ? [["bridge", "Pont de l’ordinateur"]] : [],
                        root.cables.length > 0 || root.kind === "direct" ? [["direct", "Ton réseau local"]] : [], [["user", "Internet seul"]], root.kind === "other" || root.before.kind === "other" ? [["other", "Montage particulier"]] : [])
                    value: root.kind
                    onChosen: value => {
                        root.kind = value
                        root.plug(value === root.before.kind ? root.before.source : value === "network" ? (Virt.networks[0] || { name: "" }).name
                            : value === "bridge" ? (root.bridges[0] || { name: "" }).name : value === "direct" ? (root.cables.find(c => c.kind === "cable") || root.cables[0] || { name: "" }).name : "")
                    }
                }
                Flow {
                    width: parent.width
                    spacing: 6
                    visible: targets.count > 0

                    Repeater {
                        id: targets
                        model: root.kind === "network" ? Virt.networks.map(n => n.name) : root.kind === "bridge" ? root.bridges.map(c => c.name) : root.kind === "direct" ? root.cables.map(c => c.name) : []

                        Chip {
                            required property string modelData
                            text: modelData
                            selected: root.source === modelData
                            onClicked: root.plug(modelData)
                        }
                    }
                }
                Text {
                    width: parent.width
                    visible: text !== ""
                    wrapMode: Text.WordWrap
                    text: root.kind === "network" ? (root.network && !root.network.active ? "Ce réseau est arrêté : démarre-le dans l’onglet Réseaux." : root.network && !root.network.dhcp ? "Ce réseau ne distribue pas d’adresses : règle-les dans le système installé." : "")
                        : root.wifi ? "Attention : la plupart des box refusent plusieurs machines derrière une seule carte Wi-Fi. Préfère un réseau virtuel, ou un câble."
                        : root.kind === "direct" ? "La machine reçoit son adresse de ta box, comme un ordinateur de plus. Elle ne pourra pas parler à cet ordinateur-ci."
                        : root.kind === "bridge" ? "La machine est reliée directement au pont : son adresse vient du réseau qui est derrière."
                        : root.kind === "user" ? "Accès à Internet, mais personne ne peut joindre la machine. Adresse automatique." : ""
                    color: root.wifi || root.network && !root.network.active ? Theme.gold : Theme.mutedColor
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.smallFontSize
                }
            }

            // Adresse et DNS
            Row {
                width: parent.width
                spacing: 16
                visible: root.managed

                LabeledField {
                    id: ip
                    width: (parent.width - 32) / 3
                    title: "Adresse IP fixe"
                    placeholder: "automatique"
                    onAccepted: root.submit()
                }
                LabeledField {
                    id: dns
                    width: (parent.width - 32) / 3
                    title: "Serveurs DNS"
                    placeholder: "ceux du réseau"
                    onAccepted: root.submit()
                }
                LabeledField {
                    id: hostname
                    width: (parent.width - 32) / 3
                    title: "Nom sur le réseau"
                    placeholder: "celui du système"
                    onAccepted: root.submit()
                }
            }

            // Matériel
            Row {
                width: parent.width
                spacing: 10

                LabeledField {
                    id: mac
                    width: 200
                    title: "Adresse MAC"
                    onAccepted: root.submit()
                }
                ActionButton {
                    anchors.bottom: parent.bottom
                    text: "Au hasard"
                    onClicked: mac.text = Nics.randomMac()
                }
                Item {
                    width: 6
                    height: 1
                }
                Column {
                    spacing: 7

                    FormLabel {
                        text: "Modèle de carte"
                    }
                    Choice {
                        // virtio : la plus rapide ; les autres pour les systèmes sans son pilote
                        options: [["virtio", "virtio"], ["e1000e", "e1000e"], ["rtl8139", "rtl8139"]].concat(["virtio", "e1000e", "rtl8139"].includes(root.before.model) || !root.before.model ? [] : [[root.before.model, root.before.model]])
                        value: root.model
                        onChosen: value => root.model = value
                    }
                }
            }
            Row {
                width: parent.width
                spacing: 16
                visible: root.kind !== "user"

                LabeledField {
                    id: down
                    width: (parent.width - 32) / 3
                    title: "Réception maximale (Mbit/s)"
                    placeholder: "sans limite"
                    onAccepted: root.submit()
                }
                LabeledField {
                    id: up
                    width: (parent.width - 32) / 3
                    title: "Envoi maximal (Mbit/s)"
                    placeholder: "sans limite"
                    onAccepted: root.submit()
                }
                LabeledField {
                    id: mtu
                    visible: root.bridged
                    width: (parent.width - 32) / 3
                    title: "Taille des paquets (MTU)"
                    placeholder: "1500"
                    onAccepted: root.submit()
                }
            }
            Row {
                width: parent.width
                spacing: 32

                SettingRow {
                    width: (parent.width - 32) / 2
                    height: 46
                    line: false
                    title: "Câble branché"
                    detail: "Coupé, la machine n’a plus de réseau"
                    on: root.link
                    onToggled: root.link = !root.link
                }
                SettingRow {
                    width: (parent.width - 32) / 2
                    height: 46
                    line: false
                    visible: root.kind === "network" || root.kind === "bridge"
                    title: "Isolée"
                    detail: "Ne voit pas les autres machines isolées"
                    on: root.isolated
                    onToggled: root.isolated = !root.isolated
                }
            }
        }
    }
    ScrollMark {
        x: parent.width - 3
        offset: flick.y
        page: flick
    }

    FormFooter {
        id: footer
        anchors.bottom: parent.bottom
        width: parent.width
        text: root.busy ? Virt.busy[root.machine.key] : root.problem !== "" ? root.problem : Virt.message !== "" ? Virt.message : !root.changed ? (root.waiting ? "Certains réglages attendent une extinction complète de la machine." : "Rien n’est encore modifié")
            : root.disturbed > 0 ? "Le DNS demande de redémarrer le réseau : coupure de quelques secondes pour " + (root.disturbed > 1 ? "les " + root.disturbed + " machines allumées" : "la machine allumée") + " dessus."
            : root.nic !== null && root.nic.now !== null && root.form.ip !== root.before.ip ? "Ensuite, « Rebrancher » fera prendre la nouvelle adresse." : ""
        tone: root.problem !== "" || Virt.failed && Virt.message !== "" ? Theme.vermilion : (root.changed || root.waiting) && Virt.message === "" ? Theme.gold : Theme.mutedColor
        cancel: "Retour"
        action: root.busy ? "En cours…" : root.nic === null ? "Ajouter" : "Appliquer"
        ready: root.problem === "" && !root.busy && root.changed
        onCancelled: Virt.back()
        onSubmitted: root.submit()
    }
}
