import QtQuick
import QtQuick.Shapes
import qs.config

// Coupe ou remet le son ; haut-parleur ou micro, barré quand il est coupé
Box {
    id: root
    property bool muted: false
    property bool microphone: false
    readonly property color tint: muted ? Theme.vermilion : Theme.textColor
    signal clicked()

    implicitWidth: 34
    implicitHeight: 34
    color: mouse.containsMouse ? Theme.line : "transparent"
    border.width: 1
    border.color: muted ? Theme.vermilion : Theme.line

    Shape {
        anchors.centerIn: parent
        width: 16
        height: 16
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.tint
            strokeWidth: 1.5
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg {
                path: root.microphone
                    ? "M8 1.5 a2.5 2.5 0 0 1 2.5 2.5 v3.5 a2.5 2.5 0 0 1 -5 0 v-3.5 a2.5 2.5 0 0 1 2.5 -2.5 Z M3 7.5 a5 5 0 0 0 10 0 M8 12.5 v2.5"
                    : "M1.5 6 h2.5 l3.5 -3.5 v11 l-3.5 -3.5 h-2.5 Z" + (root.muted ? "" : " M10.5 5.5 a3.5 3.5 0 0 1 0 5 M12.5 3.5 a6.4 6.4 0 0 1 0 9")
            }
        }
        ShapePath {
            strokeColor: root.muted ? root.tint : "transparent"
            strokeWidth: 1.5
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathSvg {
                path: root.microphone ? "M2 2 L14 14" : "M10.5 6 L14.5 10 M14.5 6 L10.5 10"
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
