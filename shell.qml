// ~/.config/quickshell/shell.qml
import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Shapes

Variants {
    model: Quickshell.screens

    Scope {
        id: root
        required property var modelData

        readonly property int topSize: 32      // barre
	readonly property int leftSize: 42     // dock
        readonly property int rightSize: 8
        readonly property int bottomSize: 8
        readonly property int radius: 20       // arrondi des coins intérieurs

        // Teinte de la bordure uniquement (#AARRGGBB), le centre reste transparent
        readonly property color tint: "#A0121212"
        readonly property color textColor: "#cdd6f4"

        SystemClock {
            id: clock
            precision: SystemClock.Minutes
        }

        // --- Fenêtre unique : flou + bordure teintée + barre + dock ---
        PanelWindow {
            id: frame
            screen: root.modelData
            color: "transparent"
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "shellframe"

            // Zone floutée : tout l'écran moins un rectangle intérieur aux coins arrondis
            BackgroundEffect.blurRegion: Region {
                x: 0
                y: 0
                width: frame.width
                height: frame.height

                // rectangle intérieur, sans les coins
                Region {
                    x: root.leftSize + root.radius
                    y: root.topSize
                    width: frame.width - root.leftSize - root.rightSize - root.radius * 2
                    height: frame.height - root.topSize - root.bottomSize
                    intersection: Intersection.Subtract
                }
                Region {
                    x: root.leftSize
                    y: root.topSize + root.radius
                    width: frame.width - root.leftSize - root.rightSize
                    height: frame.height - root.topSize - root.bottomSize - root.radius * 2
                    intersection: Intersection.Subtract
                }

                // 4 coins arrondis (cercles)
                Region {
                    shape: RegionShape.Ellipse
                    x: root.leftSize
                    y: root.topSize
                    width: root.radius * 2
                    height: root.radius * 2
                    intersection: Intersection.Subtract
                }
                Region {
                    shape: RegionShape.Ellipse
                    x: frame.width - root.rightSize - root.radius * 2
                    y: root.topSize
                    width: root.radius * 2
                    height: root.radius * 2
                    intersection: Intersection.Subtract
                }
                Region {
                    shape: RegionShape.Ellipse
                    x: root.leftSize
                    y: frame.height - root.bottomSize - root.radius * 2
                    width: root.radius * 2
                    height: root.radius * 2
                    intersection: Intersection.Subtract
                }
                Region {
                    shape: RegionShape.Ellipse
                    x: frame.width - root.rightSize - root.radius * 2
                    y: frame.height - root.bottomSize - root.radius * 2
                    width: root.radius * 2
                    height: root.radius * 2
                    intersection: Intersection.Subtract
                }
            }

            // Seule la bordure capte la souris : le centre est traversé
            mask: Region {
                x: 0
                y: 0
                width: frame.width
                height: frame.height

                Region {
                    x: root.leftSize
                    y: root.topSize
                    width: frame.width - root.leftSize - root.rightSize
                    height: frame.height - root.topSize - root.bottomSize
                    intersection: Intersection.Subtract
                }
            }

            // --- Bordure teintée (anneau aux coins intérieurs arrondis) ---
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    id: ring
                    fillColor: root.tint
                    strokeColor: "transparent"
                    fillRule: ShapePath.OddEvenFill

                    property real l: root.leftSize
                    property real t: root.topSize
                    property real r: frame.width - root.rightSize
                    property real b: frame.height - root.bottomSize
                    property real rad: root.radius

                    // extérieur
                    startX: 0
                    startY: 0
                    PathLine { x: frame.width; y: 0 }
                    PathLine { x: frame.width; y: frame.height }
                    PathLine { x: 0; y: frame.height }
                    PathLine { x: 0; y: 0 }

                    // intérieur arrondi (trou)
                    PathMove { x: ring.l + ring.rad; y: ring.t }
                    PathLine { x: ring.r - ring.rad; y: ring.t }
                    PathArc  { x: ring.r; y: ring.t + ring.rad; radiusX: ring.rad; radiusY: ring.rad }
                    PathLine { x: ring.r; y: ring.b - ring.rad }
                    PathArc  { x: ring.r - ring.rad; y: ring.b; radiusX: ring.rad; radiusY: ring.rad }
                    PathLine { x: ring.l + ring.rad; y: ring.b }
                    PathArc  { x: ring.l; y: ring.b - ring.rad; radiusX: ring.rad; radiusY: ring.rad }
                    PathLine { x: ring.l; y: ring.t + ring.rad }
                    PathArc  { x: ring.l + ring.rad; y: ring.t; radiusX: ring.rad; radiusY: ring.rad }
                }
            }

            // --- Barre (haut) ---
            Item {
                x: 0
                y: 0
                width: frame.width
                height: root.topSize 
            }

            // --- Dock (gauche) ---
            Item {
                x: 0
                y: root.topSize
                width: root.leftSize
                height: frame.height - root.topSize - root.bottomSize
            }
        }

        // --- Zones réservées : invisibles, sans clics ---
        component Edge: PanelWindow {
            screen: root.modelData
            color: "transparent"
            mask: Region {}
            WlrLayershell.namespace: "shellframe-zone"
        }

        Edge {
            anchors {
                top: true
                left: true
                right: true
            }
            implicitHeight: root.topSize
            exclusiveZone: root.topSize
        }
        Edge {
            anchors {
                bottom: true
                left: true
                right: true
            }
            implicitHeight: root.bottomSize
            exclusiveZone: root.bottomSize
        }
        Edge {
            anchors {
                left: true
                top: true
                bottom: true
            }
            implicitWidth: root.leftSize
            exclusiveZone: root.leftSize
        }
        Edge {
            anchors {
                right: true
                top: true
                bottom: true
            }
            implicitWidth: root.rightSize
            exclusiveZone: root.rightSize
        }
    }
}
