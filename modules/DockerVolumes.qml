import QtQuick
import qs.components
import qs.services

// Volumes : les données gardées hors des conteneurs
DockerList {
    values: Docker.volumes
    addHint: "Nom d’un nouveau volume"
    addText: "Créer"
    onAdded: text => Docker.createVolume(text)
    empty: "Aucun volume. Il garde les données d’un conteneur même quand on le supprime."

    delegate: DockerItem {
        id: row
        required property var modelData
        width: ListView.view.width
        sign: "store"
        on: modelData.users.length > 0
        title: modelData.anonymous ? "Sans nom · " + modelData.name.slice(0, 12) : modelData.name
        detail: modelData.users.length > 0 ? "Utilisé par " + modelData.users.join(", ") : "Inutilisé" + (modelData.project !== "" ? "  ·  projet " + modelData.project : "")
        opened: Docker.selectedKey === modelData.key
        onClicked: Docker.selectedKey = opened ? "" : modelData.key

        Flow {
            width: parent.width
            spacing: 6

            Chip {
                text: "Copier le chemin"
                onClicked: Docker.copy(row.modelData.path)
            }
            ConfirmChip {
                visible: row.modelData.users.length === 0
                label: "Supprimer"
                question: "Effacer ses données ?"
                onConfirmed: Docker.removeVolume(row.modelData)
            }
        }
    }
}
