import QtQuick
import qs.components
import qs.config
import qs.services

// Réglages de cet ordinateur dans le réseau, et diagnostic
Flickable {
    id: root
    contentHeight: column.height
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    readonly property var net: Tailscale.network
    // Le résultat s'affiche en bas : on y descend
    onNetChanged: if (net !== null) settle.restart()
    Timer {
        id: settle
        interval: 60
        onTriggered: down.restart()
    }
    NumberAnimation {
        id: down
        target: root
        property: "contentY"
        to: Math.max(0, root.contentHeight - root.height)
        duration: 400
        easing.type: Easing.OutCubic
    }

    Column {
        id: column
        width: root.width

        SettingRow {
            width: parent.width
            height: 50
            title: "DNS de Tailscale"
            detail: "Joindre les appareils par leur nom"
            on: Tailscale.prefs.CorpDNS === true
            onToggled: Tailscale.set("accept-dns", !on, "")
        }
        SettingRow {
            width: parent.width
            height: 50
            title: "Accepter les routes"
            detail: "Accès aux réseaux partagés par les autres"
            on: Tailscale.prefs.RouteAll === true
            onToggled: Tailscale.set("accept-routes", !on, "")
        }
        SettingRow {
            width: parent.width
            height: 50
            title: "Bloquer les connexions entrantes"
            detail: "Personne ne peut joindre cet ordinateur"
            on: Tailscale.prefs.ShieldsUp === true
            onToggled: Tailscale.set("shields-up", !on, "")
        }
        SettingRow {
            width: parent.width
            height: 50
            title: "Serveur SSH de Tailscale"
            detail: "Accès par SSH selon les règles du réseau"
            on: Tailscale.prefs.RunSSH === true
            onToggled: Tailscale.set("ssh", !on, "")
        }
        SettingRow {
            width: parent.width
            height: 50
            title: "Interface web"
            detail: "Réglages à distance, sur le port 5252"
            on: Tailscale.prefs.RunWebClient === true
            onToggled: Tailscale.set("webclient", !on, "")
        }
        SettingRow {
            width: parent.width
            height: 50
            line: false
            title: "Mises à jour automatiques"
            detail: "Selon ta façon d’installer Tailscale"
            on: Tailscale.autoUpdate
            onToggled: Tailscale.set("auto-update", !on, "")
        }

        Item {
            width: 1
            height: 8
        }
        LabeledField {
            id: hostname
            width: parent.width
            title: "Nom de cet ordinateur (Entrée pour valider)"
            placeholder: Tailscale.self ? Tailscale.self.HostName : ""
            onAccepted: Tailscale.setHostname(text)
            Component.onCompleted: text = Tailscale.prefs.Hostname || ""
        }
        Item {
            width: 1
            height: 10
        }
        LabeledField {
            id: shared
            readonly property bool valid: text.split(/[\s,;]+/).filter(t => t !== "").every(t => /^[0-9a-fA-F.:]+\/\d{1,3}$/.test(t))
            width: parent.width
            title: "Réseaux locaux à partager (Entrée pour valider)"
            placeholder: "192.168.1.0/24"
            wrong: !valid
            onAccepted: if (valid) Tailscale.setRoutes(text)
            Component.onCompleted: text = Tailscale.sharedRoutes
        }

        // ── Diagnostic ──
        Item {
            width: parent.width
            height: 50

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Diagnostic du réseau"
                color: Theme.textColor
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                font.weight: Font.Medium
            }
            Chip {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: Tailscale.checking ? "Analyse…" : "Analyser"
                enabled: !Tailscale.checking
                onClicked: Tailscale.check()
            }
        }
        InfoRow {
            width: parent.width
            title: "Connexion directe (UDP)"
            value: root.net ? (root.net.UDP ? "Possible" : "Bloquée : tout passe par les relais") : ""
        }
        InfoRow {
            width: parent.width
            title: "IPv6"
            value: root.net ? (root.net.IPv6 ? "Oui" : "Non") : ""
        }
        InfoRow {
            width: parent.width
            title: "Relais le plus proche"
            value: {
                if (!root.net || !root.net.PreferredDERP)
                    return ""
                const latency = (root.net.RegionLatency || {})[root.net.PreferredDERP]
                return (Tailscale.self && Tailscale.self.Relay ? Tailscale.self.Relay : "n° " + root.net.PreferredDERP)
                    + (latency ? " · " + Math.round(latency / 1e6) + " ms" : "")
            }
        }
        InfoRow {
            width: parent.width
            title: "Adresse publique"
            value: root.net ? (root.net.GlobalV4 || "").replace(/:\d+$/, "") : ""
        }
        Item {
            width: 1
            height: 8
        }
    }
}
