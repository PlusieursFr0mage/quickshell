import QtQuick
import qs.components
import qs.config
import qs.services

// Mini moniteur : courbes CPU (vermillon) et RAM (or) superposées, valeurs à droite
Row {
    spacing: 6

    LineGraph {
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.barGraphWidth
        height: Theme.barGraphHeight
        showAxes: false
        lineWidth: 1.5

        series: [
            { values: SystemStats.ramHistory, color: Theme.ramColor },
            { values: SystemStats.cpuHistory, color: Theme.cpuColor }
        ]
    }

    Column {
        anchors.verticalCenter: parent.verticalCenter

        BarText {
            text: "CPU " + String(Math.round(SystemStats.cpu)).padStart(2, " ") + " %"
            color: Theme.cpuColor
            font.pixelSize: 10
        }
        BarText {
            text: "RAM " + String(Math.round(SystemStats.ram)).padStart(2, " ") + " %"
            color: Theme.ramColor
            font.pixelSize: 10
        }
    }
}
