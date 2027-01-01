import QtQuick
import qs.components
import qs.config
import qs.services

// Machine en direct : cœurs, mémoire, tâches, charge. S'ouvre et se replie avec « Système »
HubModule {
    id: root
    title: "Machine"
    tag: "CHARGE " + Processes.load.map(l => l.toFixed(2)).join("  ")
    shown: Hub.open.includes("system")

    MachineMeters {
        anchors.top: root.heading.bottom
        width: parent.width
    }
    Row {
        anchors.bottom: parent.bottom
        width: parent.width

        Label {
            width: parent.width / 2
            text: Processes.tasks + " TÂCHES · " + Processes.running + (Processes.running > 1 ? " ACTIVES" : " ACTIVE")
            font.pixelSize: 12
            color: Theme.mutedColor
        }
        Label {
            width: parent.width / 2
            horizontalAlignment: Text.AlignRight
            text: "ALLUMÉ " + Processes.since(Processes.uptime).toUpperCase()
            font.pixelSize: 12
            color: Theme.mutedColor
        }
    }
}
