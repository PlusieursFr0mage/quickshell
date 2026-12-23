import QtQuick
import qs.config

// Entrée de menu, style Ryoku : texte à gauche, fond vermillon au survol
Rectangle {
    id: root
    property string text: ""
    property color accent: Theme.textColor   // conservé pour compatibilité
    signal clicked()

    readonly property bool lit: mouse.containsMouse && enabled

    implicitWidth: label.implicitWidth + 20
    implicitHeight: 34
    radius: Theme.menuItemRadius
    opacity: enabled ? 1 : 0.4
    color: lit ? Theme.launcherSelection : "transparent"

    Text {
        id: label
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        text: root.text
        color: root.lit ? Theme.accentText : Theme.textColor
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.enabled
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
