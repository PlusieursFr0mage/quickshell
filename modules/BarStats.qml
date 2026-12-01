import QtQuick
import qs.components
import qs.config
import qs.services

// Mini moniteur pour la barre : courbes CPU et RAM superposées + noms et pourcentages
Row {
    spacing: 8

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

    Grid {
        anchors.verticalCenter: parent.verticalCenter
        columns: 2
        columnSpacing: 6
        rowSpacing: 0
       
	Text {
            width: 30
            horizontalAlignment: Text.AlignRight
            text: Math.round(SystemStats.cpu) + "%"
            color: Theme.cpuColor
            font.family: Theme.fontFamily
            font.pixelSize: 11
            font.weight: Font.Medium
        }

        Text {
            text: "CPU"
            color: Theme.cpuColor
            opacity: 1
            font.family: Theme.fontFamily
            font.pixelSize: 10
            font.weight: Font.Medium
            font.letterSpacing: 1
        }
       
        Text {
            width: 30
            horizontalAlignment: Text.AlignRight
            text: Math.round(SystemStats.ram) + "%"
            color: Theme.ramColor
            font.family: Theme.fontFamily
            font.pixelSize: 11
            font.weight: Font.Medium
    	}

	Text {
            text: "RAM"
            color: Theme.ramColor
            opacity: 1
            font.family: Theme.fontFamily
            font.pixelSize: 10
            font.weight: Font.Medium
            font.letterSpacing: 1
        }

    }
}
