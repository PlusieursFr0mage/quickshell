import QtQuick
import qs.components
import qs.config
import qs.services

// Réglages d'un réseau virtuel : accès, plage d'adresses, DNS, réservations
Item {
    id: root
    readonly property var network: Virt.view === "net" && Virt.target ? Virt.networks.find(n => n.key === Virt.target.key) || Virt.target : null
    readonly property bool busy: network !== null && Virt.busy[network.key] !== undefined
    property var before: ({})
    property string mode: "nat"
    property string out: ""
    property bool dhcp: true
    // Réseau posé sur un pont de l'ordinateur : tout se règle ailleurs
    readonly property bool foreign: !["nat", "route", "none", "open"].includes(mode)

    readonly property var form: ({
            mode: mode, out: mode === "none" ? "" : out, address: address.text.trim().split("/")[0], prefix: address.text.trim().split("/")[1] || (address.text.trim() === "" ? "" : "24"),
            dhcp: dhcp && address.text.trim() !== "", first: first.text.trim(), last: last.text.trim(), dns: Nics.list(dns.text).join(", "), domain: domain.text.trim(),
            hosts: Nics.lines(hosts.text).join("\n"), records: Nics.lines(records.text).join("\n")
        })
    readonly property bool changed: Object.keys(form).some(k => form[k] !== before[k])
    readonly property string problem: {
        const f = form
        if (network === null)
            return ""
        if (f.address === "")
            return f.mode === "none" ? "" : "Donne l’adresse de l’ordinateur dans ce réseau : 192.168.123.1/24"
        const size = Number(f.prefix)
        if (Nics.number(f.address) < 0 || !(size >= 8 && size <= 30) || !Nics.within(f.address, f.address, size))
            return "Adresse invalide : 192.168.123.1/24 par exemple"
        const inside = ip => Nics.number(ip) >= 0 && Nics.within(ip, f.address, size)
        const clash = Virt.networks.find(n => n.key !== network.key && n.address !== "" && (Nics.within(n.address, f.address, size) || Nics.within(f.address, n.address, Number(n.prefix))))
        if (clash)
            return "Cette plage est déjà celle du réseau " + clash.name
        if (f.dhcp && (!inside(f.first) || !inside(f.last) || Nics.number(f.first) > Nics.number(f.last)))
            return "La plage distribuée doit être dans " + f.address + "/" + f.prefix
        if (Nics.list(f.dns).some(d => !Nics.isIp(d)))
            return "DNS : des adresses IP, par exemple 1.1.1.1, 9.9.9.9"
        if (f.domain !== "" && !/^[a-zA-Z0-9.-]+$/.test(f.domain))
            return "Domaine invalide : labo.lan par exemple"
        const seen = []
        if (f.dhcp) for (const l of Nics.lines(f.hosts)) {
            const h = l.split(/\s+/)
            if (!/^([0-9a-f]{2}:){5}[0-9a-f]{2}$/i.test(h[0]) || h.length < 2 || h.length > 3 || !inside(h[1]))
                return "Réservation illisible : « " + l + " »"
            if (seen.includes(h[0].toLowerCase()) || seen.includes(h[1]))
                return "Réservée deux fois : « " + l + " »"
            seen.push(h[0].toLowerCase(), h[1])
        }
        const wrong = Nics.lines(f.records).find(l => l.split(/\s+/).length < 2 || !Nics.isIp(l.split(/\s+/)[0]))
        return wrong !== undefined ? "Nom illisible : « " + wrong + " ». Exemple : 192.168.123.10 nas.lan" : ""
    }

    function load() {
        const n = network
        if (n === null)
            return
        before = {
            mode: n.mode, out: n.out, address: n.address, prefix: n.prefix, dhcp: n.dhcp, first: n.first, last: n.last, dns: n.dns, domain: n.domain,
            hosts: n.hosts.map(h => (h.mac + " " + h.ip + " " + h.name).trim()).join("\n"), records: n.records.join("\n")
        }
        mode = n.mode
        out = n.out
        dhcp = n.dhcp
        address.text = n.address === "" ? "" : n.address + "/" + n.prefix
        first.text = n.first
        last.text = n.last
        dns.text = n.dns
        domain.text = n.domain
        hosts.text = before.hosts
        records.text = before.records
    }
    Component.onCompleted: load()
    Connections {
        target: Virt
        function onViewChanged() {
            if (Virt.view === "net")
                root.load()
        }
    }
    // Nouvelle adresse : propose la plage qui va avec
    function suggest() {
        const size = Number(form.prefix)
        if (Nics.number(form.address) < 0 || !(size >= 8 && size <= 30))
            return
        const b = Nics.bounds(form.address, size)
        first.text = Nics.dotted(Nics.number(form.address) === b[0] ? b[0] + 1 : b[0])
        last.text = Nics.dotted(Nics.number(form.address) === b[1] ? b[1] - 1 : b[1])
    }
    function submit() {
        if (problem === "" && !busy && changed && !foreign)
            Virt.saveNetwork(network, form, Virt.back)
    }

    Flickable {
        id: flick
        anchors.top: parent.top
        anchors.bottom: footer.top
        anchors.bottomMargin: 10
        width: parent.width
        contentHeight: column.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        visible: !root.foreign

        Column {
            id: column
            width: parent.width - 8
            spacing: 16

            Column {
                width: parent.width
                spacing: 7

                FormLabel {
                    text: "Accès"
                }
                Choice {
                    options: [["nat", "Internet partagé"], ["route", "Routé"], ["none", "Isolé"]].concat(root.before.mode === "open" ? [["open", "Ouvert"]] : [])
                    value: root.mode
                    onChosen: value => root.mode = value
                }
                Text {
                    text: root.mode === "nat" ? "Les machines sortent avec l’adresse de l’ordinateur." : root.mode === "none" ? "Les machines se voient entre elles et voient l’ordinateur, rien d’autre."
                        : "Les machines gardent leur adresse ; ta box doit connaître le chemin."
                    color: Theme.mutedColor
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.smallFontSize
                }
            }
            Column {
                width: parent.width
                spacing: 7
                visible: root.mode !== "none" && exits.count > 1

                FormLabel {
                    text: "Sortie par"
                }
                Flow {
                    width: parent.width
                    spacing: 6

                    Repeater {
                        id: exits
                        model: [""].concat(Virt.hostCards.map(c => c.name)).concat(root.before.out && !Virt.hostCards.some(c => c.name === root.before.out) ? [root.before.out] : [])

                        Chip {
                            required property string modelData
                            text: modelData || "Automatique"
                            selected: root.out === modelData
                            onClicked: root.out = modelData
                        }
                    }
                }
            }
            Row {
                width: parent.width
                spacing: 16

                LabeledField {
                    id: address
                    width: (parent.width - 32) / 3
                    title: "Adresse de l’ordinateur"
                    placeholder: "192.168.123.1/24"
                    onAccepted: root.suggest()
                }
                LabeledField {
                    id: first
                    width: (parent.width - 32) / 3
                    enabled: root.dhcp
                    opacity: enabled ? 1 : 0.4
                    title: "Première adresse distribuée"
                }
                LabeledField {
                    id: last
                    width: (parent.width - 32) / 3
                    enabled: root.dhcp
                    opacity: enabled ? 1 : 0.4
                    title: "Dernière adresse distribuée"
                }
            }
            SettingRow {
                width: parent.width
                height: 44
                line: false
                title: "Distribuer les adresses (DHCP)"
                detail: "Sinon, chaque système doit avoir la sienne réglée à la main"
                on: root.dhcp
                onToggled: {
                    root.dhcp = !root.dhcp
                    if (root.dhcp && first.text === "")
                        root.suggest()
                }
            }
            Row {
                width: parent.width
                spacing: 16

                LabeledField {
                    id: dns
                    width: (parent.width - 16) / 2
                    title: "Serveurs DNS"
                    placeholder: "ceux de l’ordinateur"
                    onAccepted: root.submit()
                }
                LabeledField {
                    id: domain
                    width: (parent.width - 16) / 2
                    title: "Domaine"
                    placeholder: "aucun"
                    onAccepted: root.submit()
                }
            }
            Row {
                width: parent.width
                spacing: 16

                Column {
                    width: (parent.width - 16) / 2
                    spacing: 7

                    FormLabel {
                        text: "Adresses réservées  —  MAC adresse nom"
                    }
                    TextBox {
                        id: hosts
                        width: parent.width
                        height: 96
                        placeholder: "52:54:00:12:34:56 192.168.123.10 nas"
                    }
                }
                Column {
                    width: (parent.width - 16) / 2
                    spacing: 7

                    FormLabel {
                        text: "Noms connus du DNS  —  adresse nom"
                    }
                    TextBox {
                        id: records
                        width: parent.width
                        height: 96
                        placeholder: "192.168.123.10 nas.lan"
                    }
                }
            }
        }
    }
    ScrollMark {
        x: parent.width - 3
        offset: flick.y
        page: flick
    }
    Text {
        anchors.centerIn: parent
        visible: root.foreign
        width: 360
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: "Ce réseau repose sur un pont ou une carte de l’ordinateur : ses adresses viennent de ta box et ne se règlent pas ici."
        color: Theme.mutedColor
        font.family: Theme.fontFamily
        font.pixelSize: 12
    }

    FormFooter {
        id: footer
        anchors.bottom: parent.bottom
        width: parent.width
        text: root.busy ? Virt.busy[root.network.key] : root.foreign ? "" : root.problem !== "" ? root.problem : Virt.message !== "" ? Virt.message : !root.changed ? "Rien n’est encore modifié"
            : root.network && root.network.active && root.network.running > 0 ? "Le réseau va redémarrer : coupure de quelques secondes pour " + (root.network.running > 1 ? "ses " + root.network.running + " machines allumées." : "sa machine allumée.") : ""
        tone: root.problem !== "" || Virt.failed && Virt.message !== "" ? Theme.vermilion : root.changed ? Theme.gold : Theme.mutedColor
        action: root.busy ? "En cours…" : "Appliquer"
        ready: root.problem === "" && !root.busy && root.changed && !root.foreign
        onCancelled: Virt.back()
        onSubmitted: root.submit()
    }
}
