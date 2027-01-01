import QtQuick
import QtQuick.Shapes
import qs.config

// Pictogramme au trait. S'emploie comme un Text : text = nom du dessin (Signs.qml), font.pixelSize = taille
Item {
    id: root
    property string text: ""
    property color color: Theme.textColor
    property font font
    readonly property real size: font.pixelSize > 0 ? font.pixelSize : 16

    implicitWidth: size
    implicitHeight: size

    Shape {
        x: (root.width - root.size) / 2
        width: root.size
        height: root.size
        visible: root.text !== ""
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeColor: root.color
            // Les grands dessins restent fins
            strokeWidth: 1.6 * Math.sqrt(20 / root.size)
            capStyle: ShapePath.SquareCap
            joinStyle: ShapePath.MiterJoin
            scale: Qt.size(root.size / 20, root.size / 20)
            PathSvg { path: Signs.path[root.text] || Signs.path.empty }
        }
    }
}
