import QtQuick
import qs.components
import qs.config
import qs.services

// Tailscale dans le dock : maillage coloré quand il est connecté, point d'or quand Internet
// passe par un nœud de sortie. Clic : panneau ; clic droit : connecte ou déconnecte
CutRect {
    id: root
    required property string screenName
    readonly property bool open: DockPanel.isOpen("tailscale", screenName)

    width: Theme.dockItemSize
    height: Theme.dockItemSize
    radius: Theme.dockItemRadius
    color: mouse.containsMouse || open ? Theme.hover : "transparent"
    border.width: 1
    border.color: open ? Theme.vermilion : "transparent"

    Behavior on color {
        ColorAnimation {
            duration: 200
        }
    }

    MeshIcon {
        anchors.centerIn: parent
        size: 24
        active: Tailscale.on
        color: Theme.mutedColor
        accent: Tailscale.on ? Theme.vermilion : Theme.mutedColor
        opacity: Tailscale.on ? 1 : 0.5
    }

    Rectangle {
        visible: Tailscale.on && Tailscale.exit !== null
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 5
        width: 7
        height: 7
        radius: 4
        color: Theme.gold
    }

    // Fichier amené sur le bouton : ouvre le panneau, pour le déposer sur un appareil
    DropArea {
        anchors.fill: parent
        keys: ["text/uri-list"]
        onEntered: if (!root.open) DockPanel.toggle("tailscale", root.screenName)
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: event => {
            if (event.button === Qt.LeftButton)
                DockPanel.toggle("tailscale", root.screenName)
            else if (Tailscale.usable)
                Tailscale.setPower(!Tailscale.on)
        }
    }
}
