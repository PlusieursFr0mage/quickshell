import QtQuick
import Quickshell.Widgets
import qs.config
import qs.services

// Sceau : icône de l'application si elle existe, sinon dessin. Plein pour l'appareil par défaut
Box {
    id: root
    property var node: null
    readonly property bool main: Mixer.isMain(node)
    readonly property string icon: Mixer.iconOf(node)

    width: 42
    height: 42
    color: main ? Theme.ivory : "transparent"
    border.width: main ? 0 : 1
    border.color: Theme.line

    IconImage {
        anchors.centerIn: parent
        visible: root.icon !== ""
        implicitSize: Math.round(root.width * 0.6)
        source: root.icon
    }
    Sign {
        anchors.centerIn: parent
        visible: root.icon === ""
        text: Mixer.signOf(root.node)
        color: root.main ? Theme.ink : Theme.mutedColor
        font.pixelSize: Math.round(root.width / 2)
    }
}
