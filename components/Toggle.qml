import QtQuick
import qs.config

// Interrupteur : rail fin et curseur lumineux ; arrondi sans la touche sci-fi
Rectangle {
    id: root
    property bool on: false
    signal clicked()

    implicitWidth: 40
    implicitHeight: Irezumi.cut ? 18 : 22
    radius: Irezumi.cut ? 2 : 11
    opacity: enabled ? 1 : 0.35
    color: Irezumi.cut ? Qt.alpha(Theme.vermilion, on ? 0.16 : 0) : on ? Theme.vermilion : Theme.hover
    border.width: 1
    border.color: on ? Theme.vermilion : Qt.lighter(Theme.line, 1.5)

    Rectangle {
        x: root.on ? parent.width - width - 4 : 4
        anchors.verticalCenter: parent.verticalCenter
        width: 14
        height: Irezumi.cut ? 10 : 14
        radius: Irezumi.cut ? 1 : 7
        color: !root.on ? Theme.mutedColor : Irezumi.cut ? Theme.vermilion : Theme.accentText

        Behavior on x {
            NumberAnimation {
                duration: 160
                easing.type: Easing.OutCubic
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
