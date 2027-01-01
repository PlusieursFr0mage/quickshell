import QtQuick
import qs.config

// Force du signal : quatre barres, alerte sous 30 %
Row {
    id: root
    property int level: 0           // 0 à 100
    property bool percent: false
    readonly property color tint: level < 30 ? Viseur.alert : Theme.textColor

    spacing: 2

    Item {
        width: 18
        height: 13

        Repeater {
            model: 4

            Rectangle {
                required property int index
                x: index * 5
                anchors.bottom: parent.bottom
                width: 3
                height: 4 + index * 3
                color: index < Math.max(1, Math.ceil(root.level / 25)) ? root.tint : Theme.line
            }
        }
    }

    Text {
        visible: root.percent
        leftPadding: 8
        anchors.verticalCenter: parent.verticalCenter
        text: root.level + " %"
        color: root.tint
        font.family: Theme.monoFont
        font.pixelSize: Theme.smallFontSize
    }
}
