import QtQuick
import qs.components
import qs.config
import qs.services

// Disques et images ISO des réserves de libvirt
DockerList {
    id: root
    owner: Virt
    actions: [["Nouveau disque", () => Virt.show("volume", { mode: "create" })], ["Importer un fichier", () => Virt.show("volume", { mode: "import" })]]
    values: Virt.disks
    empty: "Aucun disque. Ils apparaissent ici quand tu crées une machine."

    delegate: DockerItem {
        id: row
        required property var modelData
        readonly property bool free: modelData.users.length === 0 && modelData.children.length === 0
        // Éteint et dans un format qui sait se vérifier
        readonly property bool checkable: modelData.format === "qcow2" && !Virt.machines.some(m => m.running && modelData.users.includes(m.name))
        width: ListView.view.width
        sign: modelData.iso ? "disk" : "store"
        on: !free
        busy: Virt.busy[modelData.key] !== undefined
        title: modelData.name
        detail: modelData.users.length > 0 ? "Utilisé par " + modelData.users.join(", ") : modelData.children.length > 0 ? "Base de " + modelData.children.join(", ") : modelData.iso ? "Image d’installation" : "Inutilisé"
        opened: Virt.selectedKey === modelData.key
        onClicked: Virt.selectedKey = opened ? "" : modelData.key

        side: Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Virt.size(row.modelData.used) + (row.modelData.iso ? "" : " / " + Virt.size(row.modelData.capacity))
            color: Theme.textColor
            font.family: Theme.monoFont
            font.pixelSize: 11
        }

        Text {
            width: parent.width
            elide: Text.ElideMiddle
            text: (row.modelData.format !== "" ? row.modelData.format + "   " : "") + row.modelData.key
            color: Theme.mutedColor
            font.family: Theme.monoFont
            font.pixelSize: 10
        }
        Flow {
            width: parent.width
            spacing: 6
            enabled: !row.busy

            Chip {
                visible: !row.modelData.iso
                text: "Copier ou convertir"
                onClicked: Virt.show("volume", { mode: "copy", disk: row.modelData })
            }
            Chip {
                visible: !row.modelData.iso
                text: "Disque léger"
                onClicked: Virt.show("volume", { mode: "create", disk: row.modelData })
            }
            Chip {
                visible: !row.modelData.iso
                text: "Exporter"
                onClicked: Virt.show("volume", { mode: "export", disk: row.modelData })
            }
            Chip {
                visible: row.checkable
                text: "Vérifier"
                onClicked: Virt.checkDisk(row.modelData, false)
            }
            ConfirmChip {
                visible: row.checkable
                label: "Réparer"
                question: "Corriger le fichier ?"
                onConfirmed: Virt.checkDisk(row.modelData, true)
            }
            Chip {
                text: "Copier le chemin"
                onClicked: Virt.copy(row.modelData.key)
            }
            ConfirmChip {
                visible: row.free
                label: "Supprimer"
                question: "Effacer pour de bon ?"
                onConfirmed: Virt.removeDisk(row.modelData)
            }
        }
    }

    footer: Column {
        id: stores
        width: ListView.view.width
        topPadding: 14
        visible: Virt.stores.length > 0

        Text {
            x: 10
            bottomPadding: 6
            text: "Réserves"
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.smallFontSize
        }
        Repeater {
            model: Virt.stores

            DockerItem {
                id: store
                required property var modelData
                width: stores.width
                sign: "store"
                on: modelData.active
                title: modelData.name
                detail: modelData.active ? modelData.free + " libres" : "Arrêtée : ses disques sont indisponibles"

                side: Toggle {
                    anchors.verticalCenter: parent.verticalCenter
                    on: store.modelData.active
                    onClicked: Virt.toggleStore(store.modelData)
                }
            }
        }
    }
}
