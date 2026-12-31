import QtQuick
import qs.components
import qs.config
import qs.services

// Comptes, fichiers reçus et console d'administration
Flickable {
    id: root
    contentHeight: column.height
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    property bool confirming: false     // la déconnexion du compte demande confirmation

    Column {
        id: column
        width: root.width
        spacing: 2

        Repeater {
            model: Tailscale.accounts

            RouteOption {
                required property var modelData
                width: column.width
                text: modelData.name
                detail: modelData.tailnet
                selected: modelData.current
                onClicked: if (!modelData.current) Tailscale.switchTo(modelData.key)
            }
        }

        Item {
            width: 1
            height: 8
        }
        Column {
            width: parent.width
            spacing: 1

            InfoRow { width: parent.width; title: "Nom complet"; value: Tailscale.self ? (Tailscale.self.DNSName || "").replace(/\.$/, "") : "" }
            InfoRow { width: parent.width; title: "IPv6"; value: Tailscale.self ? (Tailscale.self.TailscaleIPs || [])[1] || "" : "" }
            InfoRow {
                width: parent.width
                title: "Clé valable jusqu’au"
                value: Tailscale.self && Tailscale.self.KeyExpiry ? new Date(Tailscale.self.KeyExpiry).toLocaleDateString(Qt.locale("fr_FR"), "d MMMM yyyy") : ""
            }
            InfoRow { width: parent.width; title: "Version"; value: (Tailscale.status.Version || "").split("-")[0] }
        }

        Item {
            width: 1
            height: 12
        }
        Flow {
            width: parent.width
            spacing: 8

            ActionButton {
                text: "Récupérer les fichiers reçus"
                onClicked: Tailscale.receive()
            }
            ActionButton {
                text: "Console d’administration"
                onClicked: Tailscale.openUrl("https://login.tailscale.com/admin/machines")
            }
            ActionButton {
                text: Tailscale.loggingIn ? "Annuler l’ajout" : "Ajouter un compte"
                onClicked: Tailscale.loggingIn ? Tailscale.cancelLogin() : Tailscale.login()
            }
            ActionButton {
                text: root.confirming ? "Vraiment quitter ce compte ?" : "Quitter ce compte"
                primary: root.confirming
                onClicked: {
                    if (root.confirming)
                        Tailscale.logout()
                    root.confirming = !root.confirming
                }
            }
        }
    }

    Timer {
        running: root.confirming
        interval: 4000
        onTriggered: root.confirming = false
    }
}
