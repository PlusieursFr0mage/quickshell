import QtQuick
import QtQuick.Shapes
import qs.config

// Éclair (en charge) + pourcentage
Row {
    id: root
    property color tint: "white"
    property bool charging: false
    property int percent: 0

    spacing: 1

    Shape {
        anchors.verticalCenter: parent.verticalCenter
        visible: root.charging
        width: 5
        height: 7
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeColor: "transparent"

            PathSvg {
                path: "M3.4,0 L0.5,3.8 L2.2,3.8 L1.5,7 L4.6,3.1 L2.9,3.1 Z"
            }
        }
    }

    Text {
        text: root.percent
        color: "transparent"
        font.family: Theme.fontFamily
        font.pixelSize: 9
        font.weight: 600
    }
}
