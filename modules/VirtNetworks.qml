import QtQuick
import qs.components
import qs.config
import qs.services

// Réseaux virtuels
DockerList {
    owner: Virt
    values: Virt.networks
    addHint: "Nom d’un nouveau réseau"
    addText: "Créer"
    onAdded: text => Virt.createNetwork(text)
    empty: "Aucun réseau. Crée-en un pour relier tes machines à Internet."

    delegate: DockerItem {
        id: row
        required property var modelData
        width: ListView.view.width
        sign: "net"
        on: modelData.active
        alert: modelData.pending
        busy: Virt.busy[modelData.key] !== undefined
        title: modelData.name
        detail: (modelData.pending ? "Réglages en attente" : Nics.modes[modelData.mode] || modelData.mode) + (modelData.address !== "" ? "  ·  " + modelData.address + "/" + modelData.prefix : "") + (modelData.users.length > 0 ? "  ·  " + modelData.users.join(", ") : "")
        opened: Virt.selectedKey === modelData.key
        onClicked: Virt.selectedKey = opened ? "" : modelData.key

        side: Toggle {
            anchors.verticalCenter: parent.verticalCenter
            enabled: !row.busy
            on: row.modelData.active
            onClicked: Virt.toggleNetwork(row.modelData)
        }

        Column {
            width: parent.width

            InfoRow {
                width: parent.width
                title: "Adresses distribuées"
                value: row.modelData.dhcp ? row.modelData.first + " → " + row.modelData.last : "aucune"
            }
            InfoRow {
                width: parent.width
                title: "Serveurs DNS"
                value: row.modelData.dns || "ceux de l’ordinateur"
            }
            Repeater {
                model: row.modelData.hosts

                InfoRow {
                    required property var modelData
                    width: parent.width
                    title: "Réservée à " + (modelData.name || modelData.mac)
                    value: modelData.ip
                }
            }
        }
        Flow {
            width: parent.width
            spacing: 6
            enabled: !row.busy

            Chip {
                text: "Modifier"
                onClicked: Virt.show("net", row.modelData)
            }
            Chip {
                visible: row.modelData.pending
                text: "Appliquer"
                selected: true
                onClicked: Virt.applyNetwork(row.modelData)
            }

            Chip {
                text: "Démarrage automatique"
                selected: row.modelData.autostart
                onClicked: Virt.autostartNetwork(row.modelData)
            }
            ConfirmChip {
                visible: row.modelData.users.length === 0
                label: "Supprimer"
                question: "Confirmer"
                onConfirmed: Virt.removeNetwork(row.modelData)
            }
        }
    }
}
