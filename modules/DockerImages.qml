import QtQuick
import qs.components
import qs.config
import qs.services

// Images présentes : lancer, actualiser, supprimer
DockerList {
    values: Docker.images
    addHint: "nginx:alpine"
    addText: "Télécharger"
    adding: Docker.busy.pull !== undefined
    onAdded: text => Docker.pull(text, "pull")
    empty: "Aucune image. Télécharge-en une par son nom : elle servira de modèle à tes conteneurs."

    delegate: DockerItem {
        id: row
        required property var modelData
        width: ListView.view.width
        sign: "layers"
        on: modelData.users.length > 0
        busy: Docker.busy[modelData.key] !== undefined
        title: modelData.name
        detail: busy ? Docker.busy[modelData.key] : modelData.users.length > 0 ? "Utilisée par " + modelData.users.join(", ") : "Inutilisée"
        opened: Docker.selectedKey === modelData.key
        onClicked: Docker.selectedKey = opened ? "" : modelData.key

        side: Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Docker.size(row.modelData.size)
            color: Theme.textColor
            font.family: Theme.monoFont
            font.pixelSize: 11
        }

        InfoRow {
            width: parent.width
            title: "Aussi nommée"
            value: row.modelData.tags.slice(1).join(", ")
        }
        Flow {
            width: parent.width
            spacing: 6
            enabled: !row.busy

            Chip {
                visible: !row.modelData.unnamed
                text: "Lancer"
                onClicked: Docker.show("edit", { image: row.modelData.name, ports: row.modelData.ports })
            }
            Chip {
                visible: !row.modelData.unnamed
                text: "Actualiser"
                onClicked: Docker.pull(row.modelData.name, row.modelData.key)
            }
            ConfirmChip {
                visible: row.modelData.users.length === 0
                label: "Supprimer"
                question: "Supprimer ?"
                onConfirmed: Docker.removeImage(row.modelData)
            }
        }
    }
}
