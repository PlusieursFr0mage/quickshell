import QtQuick
import qs.components
import qs.config
import qs.services

// Météo en bas du dock : dessin et température ; un clic sort (ou rentre) le panneau du cadre
CutRect {
    id: root
    required property string screenName
    readonly property bool open: DockPanel.isOpen("weather", screenName)

    width: Theme.dockItemSize
    height: 56
    radius: Theme.dockItemRadius
    color: mouse.containsMouse || open ? Theme.hover : "transparent"
    border.width: 1
    border.color: open ? Theme.vermilion : "transparent"

    Behavior on color {
        ColorAnimation {
            duration: 200
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 3
        opacity: Weather.available ? 1 : 0.5

        WeatherIcon {
            anchors.horizontalCenter: parent.horizontalCenter
            size: 24
            kind: Weather.kind
            day: Weather.day
            color: Theme.textColor
            accent: Weather.kind === "clear" || Weather.kind === "partly" ? Theme.gold : Theme.vermilion
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            // Le signe ° ne décentre pas le nombre
            leftPadding: 4
            text: Weather.temperature
            color: Theme.textColor
            font.family: Theme.monoFont
            font.pixelSize: 12
            font.weight: Font.Medium
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: DockPanel.toggle("weather", root.screenName)
    }
}
