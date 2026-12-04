import QtQuick
import QtQuick.Shapes

// Icône de batterie classique : contour, remplissage proportionnel, éclair en charge
Item {
    id: root
    property real level: 0           // 0 à 1
    property bool charging: false
    property color color: "white"

    implicitWidth: 26
    implicitHeight: 12

    // Corps
    Rectangle {
        id: body
        width: 23
        height: parent.height
        radius: 3
        color: "transparent"
        border.width: 1.5
        border.color: root.color
    }

    // Borne
    Rectangle {
        x: body.width + 1
        anchors.verticalCenter: body.verticalCenter
        width: 2
        height: 5
        radius: 1
        color: root.color
    }

    // Remplissage
    Rectangle {
        x: 3
        y: 3
        width: Math.max(0, (body.width - 6) * Math.min(1, Math.max(0, root.level)))
        height: body.height - 6
        radius: 1
        color: root.color

        Behavior on width {
            NumberAnimation {
                duration: 300
                easing.type: Easing.OutCubic
            }
        }
    }

    // Éclair
    Shape {
        visible: root.charging
        x: (body.width - width) / 2
        y: (body.height - height) / 2
        width: 8
        height: 9
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "white"
            strokeColor: "#99000000"
            strokeWidth: 0.8

            PathSvg {
                path: "M5,0 L1,5 L3.5,5 L2.5,9 L7,3.8 L4.5,3.8 Z"
            }
        }
    }
}
