import QtQuick
import qs.components
import qs.config
import qs.services

// Conteneur : état, port, interrupteur ; déplié, ses mesures et ses actions
DockerItem {
    id: root
    required property var container
    readonly property var stat: container.running ? Docker.stats[container.key] : undefined

    // Compose recrée ses conteneurs d'après son fichier : c'est lui qu'il faut modifier
    function edit() {
        const project = Projects.list.find(p => p.name === container.project)
        if (project)
            Docker.show("compose", project)
        else
            Docker.show("edit", container)
    }

    kanji: Docker.kanji(container)
    on: container.running && !container.paused
    alert: Docker.crashed(container) || container.health === "unhealthy"
    busy: Docker.busy[container.key] !== undefined
    title: container.name
    detail: Docker.stateText(container)
    opened: Docker.selectedKey === container.key
    onClicked: Docker.selectedKey = opened ? "" : container.key

    side: [
        PortChip {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.container.ports.length > 0
            port: root.container.ports[0] || { host: "", port: "", proto: "tcp" }
            live: root.container.running
        },
        Toggle {
            anchors.verticalCenter: parent.verticalCenter
            enabled: !root.busy
            on: root.container.running && !root.container.paused
            onClicked: Docker.toggle(root.container)
        }
    ]

    Text {
        width: parent.width
        elide: Text.ElideMiddle
        text: root.container.image
        color: Theme.mutedColor
        font.family: Theme.monoFont
        font.pixelSize: 10
    }
    CpuGraph {
        width: parent.width
        height: 28
        visible: root.stat !== undefined
        values: root.stat && root.opened ? root.stat.history : []
    }
    Text {
        width: parent.width
        visible: root.stat !== undefined
        elide: Text.ElideRight
        text: root.stat ? root.stat.cpu.toFixed(1).replace(".", ",") + " %   " + root.stat.memory + (root.container.memory > 0 ? " / " + root.stat.limit : "") + "   ↓ " + root.stat.net[0] + "   ↑ " + root.stat.net[1] : ""
        color: Theme.textColor
        font.family: Theme.monoFont
        font.pixelSize: 10
    }
    Flow {
        width: parent.width
        spacing: 6
        visible: root.container.ports.length > 1

        Repeater {
            model: root.container.ports

            PortChip {
                required property var modelData
                port: modelData
                live: root.container.running
            }
        }
    }
    Column {
        width: parent.width

        InfoRow {
            width: parent.width
            title: "Ports"
            value: root.container.hostNetwork ? "ceux de l’ordinateur" : root.container.inner.length > 0 ? root.container.inner.join(", ") + " entre conteneurs" : root.container.ports.length === 0 ? "aucun" : ""
        }
        Repeater {
            model: root.container.mounts.filter(m => !m.anonymous)

            InfoRow {
                required property var modelData
                width: parent.width
                title: modelData.path
                value: modelData.source || modelData.type
            }
        }
        Repeater {
            model: root.container.networks.filter(n => n.ip !== "")

            InfoRow {
                required property var modelData
                width: parent.width
                title: "Réseau " + modelData.name
                value: modelData.ip
            }
        }
        InfoRow {
            width: parent.width
            title: "Redémarrage"
            value: ({ no: "jamais", always: "toujours", "unless-stopped": "sauf si arrêté", "on-failure": "après un plantage" })[root.container.restart] || root.container.restart
        }
    }
    Text {
        width: parent.width
        visible: root.container.error !== ""
        wrapMode: Text.Wrap
        text: root.container.error
        color: Theme.gold
        font.family: Theme.monoFont
        font.pixelSize: 10
    }
    Flow {
        width: parent.width
        spacing: 6
        enabled: !root.busy
        opacity: enabled ? 1 : 0.4

        Chip {
            text: "Journaux"
            onClicked: Docker.show("logs", root.container)
        }
        Chip {
            visible: !root.container.disposable
            text: "Modifier"
            onClicked: root.edit()
        }
        Chip {
            visible: root.container.running && !root.container.paused
            text: "Terminal"
            onClicked: Docker.shell(root.container)
        }
        Chip {
            visible: root.container.running
            text: "Relancer"
            onClicked: Docker.restart(root.container)
        }
        Chip {
            visible: root.container.running && !root.container.paused
            text: "Pause"
            onClicked: Docker.pause(root.container)
        }
        Chip {
            visible: root.container.project === "" && !root.container.disposable
            text: "Mettre à jour"
            onClicked: Docker.upgrade(root.container)
        }
        ConfirmChip {
            visible: root.container.running
            label: "Forcer l’arrêt"
            question: "Confirmer"
            onConfirmed: Docker.kill(root.container)
        }
        ConfirmChip {
            label: "Supprimer"
            question: "Confirmer"
            onConfirmed: Docker.remove(root.container, false)
        }
    }
}
