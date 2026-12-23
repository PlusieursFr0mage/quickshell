import QtQuick
import qs.components
import qs.config
import qs.services

// Mini moniteur : kanji 計, courbes CPU (vermillon) et RAM (or) superposées, valeurs en JetBrains Mono
Cartouche {
    anchors.verticalCenter: parent.verticalCenter
    hoverFrame: false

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

            series: [
                { values: SystemStats.ramHistory, color: Theme.ramColor },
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
                color: Theme.ramColor
                font.family: Theme.monoFont
                font.pixelSize: 10
            }
        }
    }
}
