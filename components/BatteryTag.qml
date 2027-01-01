import QtQuick
import qs.config

// Jauge de batterie en dix traits, alerte sous 20 %
Row {
    id: root
    property real level: 0
    readonly property color tint: level < 0.2 ? Viseur.alert : Theme.textColor

    spacing: 3

    Repeater {
        model: 10

        Rectangle {
            required property int index
            width: 4
            height: 12
            anchors.verticalCenter: parent.verticalCenter
            color: index < Math.ceil(root.level * 10) ? root.tint : Theme.line
        }
    }

    Text {
        leftPadding: 6
        anchors.verticalCenter: parent.verticalCenter
        text: Math.round(root.level * 100) + " %"
        color: root.tint
        font.family: Theme.monoFont
        font.pixelSize: Theme.smallFontSize
    }
}
