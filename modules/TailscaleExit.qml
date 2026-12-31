import QtQuick
import qs.components
import qs.config
import qs.services

// Nœud de sortie : par où passe Internet
Flickable {
    id: root
    contentHeight: column.height
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    Column {
        id: column
        width: root.width
        spacing: 2

        RouteOption {
            width: parent.width
            text: "Aucun"
            detail: "Internet sort directement par ta connexion"
            selected: Tailscale.exit === null && !Tailscale.exitAuto
            onClicked: Tailscale.useExit("")
        }
        RouteOption {
            width: parent.width
            visible: Tailscale.exits.length > 0
            text: "Automatique"
            detail: Tailscale.exitAuto && Tailscale.exit ? "En ce moment : " + Tailscale.exitName(Tailscale.exit) : "Le meilleur nœud disponible"
            selected: Tailscale.exitAuto
            onClicked: Tailscale.useExit("auto:any")
        }
        Repeater {
            model: Tailscale.exits

            RouteOption {
                required property var modelData
                width: column.width
                text: Tailscale.exitName(modelData)
                detail: modelData.location ? "" : modelData.online ? "Ton réseau" : "Hors ligne"
                selected: modelData.exit && !Tailscale.exitAuto
                opacity: modelData.online ? 1 : 0.5
                onClicked: Tailscale.useExit(modelData.ip)
            }
        }
        Text {
            visible: Tailscale.exits.length === 0
            width: parent.width
            topPadding: 6
            leftPadding: 34
            rightPadding: 12
            wrapMode: Text.WordWrap
            text: "Aucun appareil ne propose de sortie. Active l’option sur l’un d’eux, puis approuve-la dans la console d’administration."
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.smallFontSize
        }

        Item {
            width: 1
            height: 10
        }
        SettingRow {
            width: parent.width
            height: 52
            title: "Garder le réseau local"
            detail: "Imprimante, box… restent joignables"
            on: Tailscale.prefs.ExitNodeAllowLANAccess === true
            onToggled: Tailscale.set("exit-node-allow-lan-access", !on, "")
        }
        SettingRow {
            width: parent.width
            height: 52
            line: false
            title: "Servir de sortie"
            detail: "À approuver ensuite dans la console"
            on: Tailscale.servesExit
            onToggled: Tailscale.set("advertise-exit-node", !on, "")
        }
    }
}
