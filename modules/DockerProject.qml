import QtQuick
import qs.components
import qs.config
import qs.services

// Projet Compose : interrupteur pour tout démarrer ou arrêter, actions dépliables
DockerItem {
    id: root
    required property var project
    readonly property bool gone: project.members.length === 0

    sign: "group"
    on: project.running > 0
    busy: Docker.busy[project.key] !== undefined
    title: project.name
    detail: busy ? Docker.busy[project.key] : gone ? "Projet retiré, fichier gardé" : "Projet  ·  " + project.running + " / " + project.members.length + (project.running > 1 ? " actifs" : " actif")
    opened: Docker.selectedKey === project.key
    onClicked: Docker.selectedKey = opened ? "" : project.key

    side: Toggle {
        anchors.verticalCenter: parent.verticalCenter
        enabled: !root.busy
        on: root.project.running > 0
        onClicked: on ? Projects.stop(root.project) : Projects.up(root.project)
    }

    Text {
        width: parent.width
        elide: Text.ElideMiddle
        text: root.project.files[0] || ""
        color: Theme.mutedColor
        font.family: Theme.monoFont
        font.pixelSize: 10
    }
    Flow {
        width: parent.width
        spacing: 6
        enabled: !root.busy
        opacity: enabled ? 1 : 0.4

        Chip {
            visible: root.project.running > 0 && root.project.running < root.project.members.length
            text: "Tout démarrer"
            onClicked: Projects.up(root.project)
        }
        Chip {
            visible: root.project.running > 0
            text: "Relancer"
            onClicked: Projects.restart(root.project)
        }
        Chip {
            text: "Modifier"
            onClicked: Docker.show("compose", root.project)
        }
        Chip {
            visible: !root.gone
            text: "Mettre à jour"
            onClicked: Projects.upgrade(root.project)
        }
        ConfirmChip {
            label: root.gone ? "Oublier" : "Retirer"
            question: root.gone ? "Confirmer" : "Confirmer"
            onConfirmed: root.gone ? Projects.forget(root.project) : Projects.down(root.project)
        }
    }
}
