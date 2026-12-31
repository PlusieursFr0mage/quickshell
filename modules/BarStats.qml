import QtQuick
import qs.components
import qs.config
import qs.services

// Mini moniteur : kanji 計, courbes CPU (rouge) et RAM (indigo) superposées, valeurs en JetBrains Mono
Cartouche {
    anchors.verticalCenter: parent.verticalCenter

    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        KanjiTag {
            anchors.verticalCenter: parent.verticalCenter
            text: "計"
            color: Theme.vermilion
        }

        LineGraph {
            anchors.verticalCenter: parent.verticalCenter
            width: Theme.barGraphWidth
            height: Theme.barGraphHeight
            showAxes: false
            area: false
            lineWidth: 1.5
            marks: Irezumi.cut ? 12 : 0

            series: [
                { values: SystemStats.ramHistory, color: Irezumi.indigo },
                { values: SystemStats.cpuHistory, color: Theme.cpuColor }
            ]
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter

            Text {
                text: "CPU " + String(Math.round(SystemStats.cpu)).padStart(3, " ") + " %"
                color: Theme.cpuColor
                font.family: Theme.monoFont
                font.pixelSize: 10
            }
            Text {
                text: "RAM " + String(Math.round(SystemStats.ram)).padStart(3, " ") + " %"
                color: Irezumi.indigo
                font.family: Theme.monoFont
                font.pixelSize: 10
            }
        }
    }
}
