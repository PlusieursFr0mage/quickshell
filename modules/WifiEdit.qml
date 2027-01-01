import QtQuick
import qs.components
import qs.config
import qs.services

// Configuration d'un réseau : adresse IPv4 et IPv6, DNS, carte Wi-Fi
Item {
    id: root
    readonly property var config: Wifi.config
    readonly property var live: config ? Wifi.interfaces.find(i => i.uuid === config.uuid) || null : null

    property string method4: "auto"
    property string method6: "auto"
    property string mac: ""
    property string power: "default"

    readonly property var presets: ({
        auto: ["", ""],
        cloudflare: ["1.1.1.1, 1.0.0.1", "2606:4700:4700::1111, 2606:4700:4700::1001"],
        quad9: ["9.9.9.9, 149.112.112.112", "2620:fe::fe, 2620:fe::9"],
        google: ["8.8.8.8, 8.8.4.4", "2001:4860:4860::8888, 2001:4860:4860::8844"]
    })
    readonly property string preset: Object.keys(presets).find(k => presets[k][0] === dns4.text.trim()
        && (presets[k][1] === dns6.text.trim() || method6 === "disabled")) || ""

    // Premier problème trouvé ; vide si tout est bon
    readonly property string problem: {
        if (method4 === "manual") {
            if (!Address.isV4(ip4.text.trim()))
                return "Adresse IPv4 invalide"
            if (Address.prefix(mask4.text, 32) < 0)
                return "Masque invalide : 24 ou 255.255.255.0"
            if (gate4.text.trim() !== "" && !Address.isV4(gate4.text.trim()))
                return "Passerelle IPv4 invalide"
        }
        if (method6 === "manual") {
            if (!Address.isV6(ip6.text.trim()))
                return "Adresse IPv6 invalide"
            if (Address.prefix(mask6.text, 128) < 0)
                return "Préfixe IPv6 invalide : 1 à 128"
            if (gate6.text.trim() !== "" && !Address.isV6(gate6.text.trim()))
                return "Passerelle IPv6 invalide"
        }
        if (!Address.list(dns4.text).every(a => Address.isV4(a)))
            return "DNS IPv4 invalide"
        if (!Address.list(dns6.text).every(a => Address.isV6(a)))
            return "DNS IPv6 invalide"
        return ""
    }
    // Accepté, mais sans doute une erreur
    readonly property string warning: {
        if (problem !== "" || method4 !== "manual")
            return ""
        const gate = gate4.text.trim()
        if (gate === "")
            return "Sans passerelle, pas d’accès à Internet"
        if (!Address.sameNetwork(ip4.text.trim(), gate, Address.prefix(mask4.text, 32)))
            return "La passerelle n’est pas dans le même réseau que l’adresse"
        return Address.list(dns4.text).length === 0 && Address.list(dns6.text).length === 0 ? "Sans DNS, les sites ne s’ouvriront pas" : ""
    }

    onConfigChanged: if (config) load(config.values)

    function first(list) {
        return (list || "").split(",")[0].trim()
    }
    function commas(list) {
        return (list || "").split(",").map(t => t.trim()).filter(t => t !== "").join(", ")
    }

    function load(v) {
        method4 = v["ipv4.method"]
        method6 = v["ipv6.method"]
        ip4.text = first(v["ipv4.addresses"]).split("/")[0]
        mask4.text = first(v["ipv4.addresses"]).split("/")[1] || ""
        gate4.text = v["ipv4.gateway"] || ""
        ip6.text = first(v["ipv6.addresses"]).split("/")[0]
        mask6.text = first(v["ipv6.addresses"]).split("/")[1] || ""
        gate6.text = v["ipv6.gateway"] || ""
        dns4.text = commas(v["ipv4.dns"])
        dns6.text = commas(v["ipv6.dns"])
        mac = v["802-11-wireless.cloned-mac-address"] || ""
        power = v["802-11-wireless.powersave"] || "default"
        flick.contentY = 0
    }

    // Passage en manuel : part des valeurs actuelles
    function setMethod4(value) {
        // Retour en automatique : les DNS recopiés à la main repartent aussi
        if (method4 === "manual" && value === "auto" && preset === "")
            dns4.text = ""
        method4 = value
        if (value !== "manual" || !live)
            return
        if (ip4.text === "") {
            ip4.text = live.cidr.split("/")[0]
            mask4.text = live.cidr.split("/")[1] || "24"
        }
        if (gate4.text === "")
            gate4.text = live.gateway
        if (dns4.text === "")
            dns4.text = live.dns.split(", ").filter(a => Address.isV4(a)).join(", ")
    }
    function setMethod6(value) {
        method6 = value
        if (value !== "manual" || !live)
            return
        if (ip6.text === "") {
            ip6.text = live.ip6.split("/")[0]
            mask6.text = live.ip6.split("/")[1] || "64"
        }
        if (gate6.text === "")
            gate6.text = live.gateway6
    }

    // Remplace la première adresse, garde les suivantes s'il y en a
    function addresses(old, ip, bits) {
        return [ip.trim() + "/" + bits].concat((old || "").split(",").slice(1).map(t => t.trim())).join(",")
    }

    function save() {
        if (problem !== "" || Wifi.applying)
            return
        const old = config.values
        const wanted = {}
        const put = (key, value) => {
            // « a, b » et « a,b » sont la même liste
            wanted[key] = commas(old[key]) === commas(value) ? old[key] || "" : value
        }
        for (const v of [["ipv4", method4, ip4, mask4, gate4, dns4, 32], ["ipv6", method6, ip6, mask6, gate6, dns6, 128]]) {
            const manual = v[1] === "manual"
            const dns = v[1] === "disabled" ? "" : Address.list(v[5].text).join(",")
            put(v[0] + ".method", v[1])
            put(v[0] + ".gateway", manual ? v[4].text.trim() : "")
            put(v[0] + ".addresses", manual ? addresses(old[v[0] + ".addresses"], v[2].text, Address.prefix(v[3].text, v[6])) : "")
            put(v[0] + ".dns", dns)
            put(v[0] + ".ignore-auto-dns", dns !== "" ? "yes" : "no")
        }
        put("802-11-wireless.cloned-mac-address", mac)
        put("802-11-wireless.powersave", power)
        for (const key of Object.keys(wanted))
            if (old[key] === undefined)
                old[key] = ""
        Wifi.saveConfig(wanted)
    }

    Flickable {
        id: flick
        anchors.top: parent.top
        anchors.bottom: footer.top
        anchors.bottomMargin: 12
        width: parent.width
        contentHeight: form.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: form
            width: flick.width
            spacing: 22

            // ── Adresses ──
            Row {
                width: parent.width
                spacing: 32

                Column {
                    width: (parent.width - 32) / 2
                    spacing: 12

                    SectionTitle { sign: "address"; text: "IPv4" }
                    Choice {
                        options: [["auto", "Automatique"], ["manual", "Manuelle"]]
                        value: root.method4
                        onChosen: value => root.setMethod4(value)
                    }
                    Row {
                        width: parent.width
                        spacing: 10
                        visible: root.method4 === "manual"

                        LabeledField {
                            id: ip4
                            width: parent.width - 130
                            title: "Adresse"
                            placeholder: "192.168.1.50"
                            wrong: text !== "" && !Address.isV4(text.trim())
                            onAccepted: root.save()
                        }
                        LabeledField {
                            id: mask4
                            width: 120
                            title: "Masque"
                            placeholder: "24"
                            wrong: text !== "" && Address.prefix(text, 32) < 0
                            onAccepted: root.save()
                        }
                    }
                    LabeledField {
                        id: gate4
                        width: parent.width
                        visible: root.method4 === "manual"
                        title: "Passerelle"
                        placeholder: "192.168.1.1"
                        wrong: text !== "" && !Address.isV4(text.trim())
                        onAccepted: root.save()
                    }
                    Column {
                        width: parent.width
                        visible: root.method4 !== "manual"

                        InfoRow { width: parent.width; title: "Adresse actuelle"; value: root.live ? root.live.cidr : "Donnée par le réseau" }
                        InfoRow { width: parent.width; title: "Passerelle"; value: root.live ? root.live.gateway : "" }
                    }
                }

                Column {
                    width: (parent.width - 32) / 2
                    spacing: 12

                    SectionTitle { sign: "address"; text: "IPv6" }
                    Choice {
                        options: [["auto", "Automatique"], ["manual", "Manuelle"], ["disabled", "Désactivée"]]
                        value: root.method6
                        onChosen: value => root.setMethod6(value)
                    }
                    Row {
                        width: parent.width
                        spacing: 10
                        visible: root.method6 === "manual"

                        LabeledField {
                            id: ip6
                            width: parent.width - 90
                            title: "Adresse"
                            placeholder: "2001:db8::50"
                            wrong: text !== "" && !Address.isV6(text.trim())
                            onAccepted: root.save()
                        }
                        LabeledField {
                            id: mask6
                            width: 80
                            title: "Préfixe"
                            placeholder: "64"
                            wrong: text !== "" && Address.prefix(text, 128) < 0
                            onAccepted: root.save()
                        }
                    }
                    LabeledField {
                        id: gate6
                        width: parent.width
                        visible: root.method6 === "manual"
                        title: "Passerelle"
                        placeholder: "fe80::1"
                        wrong: text !== "" && !Address.isV6(text.trim())
                        onAccepted: root.save()
                    }
                    InfoRow {
                        width: parent.width
                        visible: root.method6 === "auto" && value !== ""
                        title: "Adresse actuelle"
                        value: root.live ? root.live.ip6 : ""
                    }
                }
            }

            // ── DNS ──
            Column {
                width: parent.width
                spacing: 12

                SectionTitle { sign: "tag"; text: "DNS"; detail: "Vide : ceux donnés par le réseau" }
                Choice {
                    options: [["auto", "Automatique"], ["cloudflare", "Cloudflare"], ["quad9", "Quad9"], ["google", "Google"]]
                    value: root.preset
                    onChosen: value => {
                        dns4.text = root.presets[value][0]
                        dns6.text = root.presets[value][1]
                    }
                }
                Row {
                    width: parent.width
                    spacing: 32

                    LabeledField {
                        id: dns4
                        width: (parent.width - 32) / 2
                        title: "Serveurs IPv4, séparés par une virgule"
                        placeholder: "Automatique"
                        wrong: !Address.list(text).every(a => Address.isV4(a))
                        onAccepted: root.save()
                    }
                    LabeledField {
                        id: dns6
                        width: (parent.width - 32) / 2
                        visible: root.method6 !== "disabled"
                        title: "Serveurs IPv6"
                        placeholder: "Automatique"
                        wrong: !Address.list(text).every(a => Address.isV6(a))
                        onAccepted: root.save()
                    }
                }
            }

            // ── Carte ──
            Row {
                width: parent.width
                spacing: 32

                Column {
                    width: (parent.width - 32) / 2
                    spacing: 12

                    SectionTitle { sign: "cpu"; text: "Adresse MAC" }
                    Choice {
                        options: [["", "Défaut"], ["permanent", "Réelle"], ["stable", "Fixe par réseau"], ["random", "Aléatoire"]]
                        value: root.mac
                        onChosen: value => root.mac = value
                    }
                }
                Column {
                    width: (parent.width - 32) / 2
                    spacing: 12

                    SectionTitle { sign: "power"; text: "Économie d’énergie" }
                    Choice {
                        options: [["default", "Défaut"], ["enable", "Activée"], ["disable", "Désactivée"]]
                        value: root.power
                        onChosen: value => root.power = value
                    }
                }
            }
        }
    }

    Item {
        id: footer
        anchors.bottom: parent.bottom
        width: parent.width
        height: 38

        Text {
            anchors.left: parent.left
            anchors.right: cancel.left
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            readonly property bool refused: Wifi.failed && Wifi.message !== ""
            text: Wifi.applying ? "Application des réglages…" : refused ? Wifi.message : root.problem !== "" ? root.problem : root.warning
            color: Wifi.applying ? Theme.mutedColor : refused || root.problem !== "" ? Viseur.alert : root.warning !== "" ? Theme.gold : Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: 12
        }
        ActionButton {
            id: cancel
            anchors.right: apply.left
            anchors.rightMargin: 8
            width: 110
            height: 38
            text: "Annuler"
            enabled: !Wifi.applying
            onClicked: Wifi.config = null
        }
        ActionButton {
            id: apply
            anchors.right: parent.right
            width: 130
            height: 38
            primary: true
            text: root.live ? "Appliquer" : "Enregistrer"
            enabled: root.problem === "" && !Wifi.applying
            onClicked: root.save()
        }
    }
}
