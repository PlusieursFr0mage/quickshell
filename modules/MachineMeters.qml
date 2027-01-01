import QtQuick
import qs.components
import qs.config
import qs.services

// Une jauge par cœur, puis la mémoire et l'échange. Blanc : programmes ; orange : système ; gris : cache
Column {
    id: root
    readonly property int columns: Processes.cores.length > 12 ? 4 : 2
    readonly property int rows: Math.ceil(Processes.cores.length / columns)
    property real gap: 18
    spacing: 8

    Row {
        spacing: root.gap

        Repeater {
            model: root.columns

            // De haut en bas, puis colonne suivante, comme htop
            Column {
                id: column
                required property int index

                Repeater {
                    model: Math.max(0, Math.min(root.rows, Processes.cores.length - column.index * root.rows))

                    MeterBar {
                        required property int index
                        readonly property int core: column.index * root.rows + index
                        readonly property var use: Processes.cores[core] || ({ user: 0, system: 0 })
                        width: (root.width - root.gap * (root.columns - 1)) / root.columns
                        label: String(core)
                        labelWidth: 20
                        valueWidth: root.columns > 2 ? 28 : 40
                        first: use.user
                        second: use.system
                        value: Math.round((use.user + use.system) * 100) + (root.columns > 2 ? "" : " %")
                    }
                }
            }
        }
    }
    Column {
        width: parent.width

        MeterBar {
            width: parent.width
            label: "MEM"
            labelWidth: 32
            valueWidth: 88
            first: Processes.memory.total > 0 ? Processes.memory.used / Processes.memory.total : 0
            second: Processes.memory.total > 0 ? Processes.memory.cache / Processes.memory.total : 0
            secondColor: Viseur.half
            value: Processes.size(Processes.memory.used) + " / " + Processes.size(Processes.memory.total)
        }
        MeterBar {
            width: parent.width
            label: "SWP"
            labelWidth: 32
            valueWidth: 88
            first: Processes.memory.swapTotal > 0 ? Processes.memory.swapUsed / Processes.memory.swapTotal : 0
            value: Processes.size(Processes.memory.swapUsed) + " / " + Processes.size(Processes.memory.swapTotal)
        }
    }
}
