import QtQuick
import qs.components
import qs.config

// Style « cadre » : le trait part du centre et finit par deux crochets.
// Pleine, ils touchent les coins ; vide, ils se referment autour des bureaux
Item {
    id: root
    required property var host                                      // BatteryLine
    readonly property real closed: Viseur.workspaces * 12 + 8       // demi-largeur à 0 %
    readonly property real half: closed + (root.host.width / 2 - closed) * root.host.level

    // Ce qui manque
    Rectangle {
        width: parent.width
        height: 1
        color: Qt.alpha(Theme.ivory, 0.26)
    }

    // Une moitié : le trait, son crochet, et l'éclat qui la parcourt en charge
    component Side: Item {
        id: side
        property bool mirrored: false
        x: mirrored ? root.host.width / 2 : root.host.width / 2 - root.half
        width: root.half
        height: 16

        Rectangle {
            width: parent.width
            height: root.host.thick
            color: root.host.tone
        }
        Rectangle {
            x: side.mirrored ? parent.width - width : 0
            width: root.host.thick
            height: parent.height
            color: root.host.tone
        }
        Rectangle {
            readonly property real run: side.width * root.host.reach
            visible: root.host.reach > 0 && root.host.reach < 1
            width: Math.min(56, run)
            height: root.host.thick
            x: side.mirrored ? run - width : side.width - run
            color: root.host.spark
        }
    }
    Side {}
    Side {
        mirrored: true
    }

    // Pourcentage, dans le crochet de gauche ; dehors quand il n'y a plus la place à côté des bureaux
    DotText {
        readonly property real edge: root.host.width / 2 - root.half
        visible: Viseur.batteryNumber
        x: Math.round(root.half - root.closed > implicitWidth + 20 ? edge + root.host.thick + 6 : edge - 6 - implicitWidth)
        y: 8
        text: String(root.host.percent)
        color: root.host.ink
        dot: 1.5
        gap: 0.5
    }
}
