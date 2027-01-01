import QtQuick
import qs.config
import qs.services

// Port publié : clic pour l'ouvrir dans le navigateur (ou le copier si ce n'est pas un site)
Box {
    id: root
    required property var port
    property bool live: true

    implicitWidth: label.implicitWidth + 16
    implicitHeight: 22
    opacity: live ? 1 : 0.5
    color: mouse.containsMouse ? Theme.hover : "transparent"
    border.width: 1
    border.color: live && Docker.isWeb(port) ? Qt.darker(Theme.textColor, 2) : Theme.line

    Text {
        id: label
        anchors.centerIn: parent
        text: (root.port.host === "" ? "auto" : root.port.host) + " → " + root.port.port + (root.port.proto === "tcp" ? "" : "/" + root.port.proto)
        color: root.live && Docker.isWeb(root.port) ? Theme.textColor : Theme.mutedColor
        font.family: Theme.monoFont
        font.pixelSize: 11
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.live
        cursorShape: Qt.PointingHandCursor
        onClicked: Docker.openPort(root.port)
    }
}
