import QtQuick
import qs.config

// Quatre crochets aux coins d'une boîte ; plus longs quand elle est active
Item {
    id: root
    property color color: Theme.ivory
    property bool lit: false
    property real length: lit ? 20 : 12

    anchors.fill: parent
    z: 3
    // Ne compte pas pour la souris
    containmentMask: QtObject {
        function contains(point: point): bool {
            return false
        }
    }

    Behavior on length {
        NumberAnimation {
            duration: 160
            easing.type: Easing.OutCubic
        }
    }

    Repeater {
        model: 4

        Item {
            required property int index
            readonly property real side: Math.min(root.length, root.width / 2, root.height / 2)
            x: index % 2 ? root.width - side : 0
            y: index > 1 ? root.height - side : 0
            width: side
            height: side

            Rectangle {
                y: parent.index > 1 ? parent.height - 2 : 0
                width: parent.width
                height: 2
                color: root.color
            }
            Rectangle {
                x: parent.index % 2 ? parent.width - 2 : 0
                width: 2
                height: parent.height
                color: root.color
            }
        }
    }
}
