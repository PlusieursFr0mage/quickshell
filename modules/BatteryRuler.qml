import QtQuick
import qs.components
import qs.config

// Style « réglette » : une graduation par pour cent, plus longue tous les 5 et tous les 10
Item {
    id: root
    required property var host                                      // BatteryLine
    readonly property real step: width / 100
    readonly property real tip: width * host.level
    readonly property real shore: Viseur.workspaces * 12 + 6        // demi-largeur occupée par les bureaux
    readonly property bool over: Math.abs(tip - width / 2) < shore  // la pointe est au-dessus d'eux

    Repeater {
        model: 101

        Rectangle {
            required property int index
            readonly property bool lit: index < root.host.percent || root.host.percent === 100
            // En charge, un éclat passe de graduation en graduation
            readonly property bool flash: lit && root.host.reach > 0 && root.host.reach < 1 && Math.abs(index - root.host.percent * root.host.reach) < 2.5
            x: index === 100 ? root.width - width : Math.round(index * root.step)
            width: 2
            height: index % 10 === 0 ? 10 : index % 5 === 0 ? 7 : 4
            color: flash ? root.host.spark : lit ? root.host.tone : Qt.alpha(Theme.ivory, 0.3)
        }
    }
    // La pointe ; plus courte au-dessus des bureaux
    Rectangle {
        x: Math.round(Math.max(0, Math.min(root.width - width, root.tip - 1)))
        width: root.host.thick
        height: root.over ? 11 : 18
        color: root.host.tone
    }
    // Le nombre se range à côté de la pointe, jamais sur les bureaux
    DotText {
        id: number
        readonly property real after: root.tip + root.host.thick + 5
        readonly property real before: root.tip - 8 - implicitWidth
        visible: Viseur.batteryNumber
        x: {
            const middle = root.width / 2
            let at = after + implicitWidth > root.width - 8 ? before : after
            if (at + implicitWidth > middle - root.shore - 8 && at < middle + root.shore + 8)
                at = root.tip < middle ? middle - root.shore - 8 - implicitWidth : middle + root.shore + 8
            return Math.round(at)
        }
        y: 13
        text: String(root.host.percent)
        color: root.host.ink
        dot: 1.5
        gap: 0.5
    }
}
