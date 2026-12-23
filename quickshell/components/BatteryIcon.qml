import QtQuick
import QtQuick.Shapes
import qs.config

// Pile fine façon Ryoku : contour de 1 px, jauge pleine, éclair en charge
Item {
    id: root
    property real level: 0           // 0 à 1
    property bool charging: false
    property color color: Theme.ivory

    readonly property int bodyWidth: 22
    readonly property int bodyHeight: 11
    readonly property int pad: 2

    implicitWidth: bodyWidth + 3
    implicitHeight: bodyHeight

    // Corps
    Rectangle {
        id: body
        width: root.bodyWidth
        height: root.bodyHeight
        radius: 3
        color: "transparent"
        border.width: 1
        border.color: root.color
    }

    // Borne
    Rectangle {
        x: root.bodyWidth + 1
        anchors.verticalCenter: body.verticalCenter
        width: 2
        height: 4
        radius: 1
        color: root.color
    }

    // Jauge
    Rectangle {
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
            fillColor: Theme.gold
            strokeColor: Theme.ink
            strokeWidth: 1

            PathSvg {
                path: "M4.5,0 L0.6,5 L3.2,5 L2.4,9 L6.4,3.8 L3.8,3.8 Z"
            }
        }
    }
}
