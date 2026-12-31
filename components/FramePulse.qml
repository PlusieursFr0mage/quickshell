import QtQuick
import QtQuick.Shapes
import qs.config

// Signal qui parcourt une fois le contour du cadre
Shape {
    id: root
    property string outline: ""
    property real run: 1                          // 0 départ, 1 arrivé
    readonly property real length: 2 * (width + height)
    readonly property real mark: length * 0.13 * Math.sin(Math.PI * Math.min(1, run))

    function play() {
        if (Irezumi.effects)
            trip.restart()
    }

    visible: trip.running
    preferredRendererType: Shape.CurveRenderer

    NumberAnimation {
        id: trip
        target: root
        property: "run"
        from: 0
        to: 1
        duration: 1150
        easing.type: Easing.InOutCubic
    }

    ShapePath {
        fillColor: "transparent"
        strokeColor: Theme.vermilion
        strokeWidth: 2
        strokeStyle: ShapePath.DashLine
        capStyle: ShapePath.FlatCap
        // En multiples de l'épaisseur du trait
        dashPattern: [Math.max(0.1, root.mark / 2), root.length]
        dashOffset: -root.run * root.length / 2

        PathSvg {
            path: root.visible ? root.outline : ""
        }
    }
}
