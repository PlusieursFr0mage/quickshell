import QtQuick
import QtQuick.Shapes
import qs.config

// Pile fine : contour de 1 px, jauge en quatre segments (pleine sans la touche sci-fi), éclair en charge
Item {
    id: root
    property real level: 0           // 0 à 1
    property bool charging: false
    property color color: Theme.textColor

    readonly property int bodyWidth: 22
    readonly property int bodyHeight: 11
    readonly property int pad: 2

    implicitWidth: bodyWidth + 3
    implicitHeight: bodyHeight

    // Corps
    Rectangle {
        width: root.bodyWidth
        height: root.bodyHeight
        radius: Irezumi.cut ? 0 : 3
        color: "transparent"
        border.width: 1
        border.color: root.color
    }

    // Borne
    Rectangle {
        x: root.bodyWidth + 1
        y: (root.bodyHeight - height) / 2
        width: 2
        height: 4
        radius: 1
        color: root.color
    }

    // Jauge : quatre segments
    Row {
        visible: Irezumi.cut
        x: 3
        y: 3
        spacing: 1

        Repeater {
            model: 4

            Rectangle {
                required property int index
                width: 3.25
                height: root.bodyHeight - 6
                color: root.level > index * 0.25 ? root.color : Theme.line
            }
        }
    }
    // Jauge pleine
    Rectangle {
        visible: !Irezumi.cut
        x: root.pad
        y: root.pad
        width: Math.round((root.bodyWidth - root.pad * 2) * Math.min(1, Math.max(0, root.level)))
        height: root.bodyHeight - root.pad * 2
        radius: 1
        color: root.color

        Behavior on width {
            NumberAnimation {
                duration: 300
                easing.type: Easing.OutCubic
            }
        }
    }

    // Éclair, cerné de noir pour rester lisible sur la jauge
    Shape {
        visible: root.charging
        x: (root.bodyWidth - width) / 2
        y: (root.bodyHeight - height) / 2
        width: 7
        height: 9
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: Theme.batteryCharging
            strokeColor: "#000000"
            strokeWidth: 1

            PathSvg {
                path: "M4.5,0 L0.6,5 L3.2,5 L2.4,9 L6.4,3.8 L3.8,3.8 Z"
            }
        }
    }
}
