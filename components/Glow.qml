import QtQuick
import qs.config

// Lueur autour d'une forme aux angles coupés : des contours de plus en plus larges et pâles.
// Se place dans l'élément à éclairer, avec le même rayon
Item {
    id: root
    property real radius: 0
    property color color: Theme.vermilion

    anchors.fill: parent
    z: -1
    visible: Irezumi.glow

    Repeater {
        model: [[1.5, 0.18], [3, 0.09], [5, 0.045]]

        CutRect {
            required property var modelData
            anchors.fill: parent
            anchors.margins: -modelData[0]
            radius: root.radius + modelData[0] * 0.6
            color: Qt.alpha(root.color, modelData[1])
        }
    }
}
