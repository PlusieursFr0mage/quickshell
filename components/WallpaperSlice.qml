import QtQuick
import QtQuick.Shapes
import QtQuick.Window
import qs.config

// Tranche d'un fond d'écran : étroite au repos, large quand elle est sélectionnée
Item {
    id: root
    property string path: ""
    property string name: ""
    property bool selected: false
    property bool displayed: false       // affiché en ce moment par awww
    property real expandedWidth: 600

    signal clicked()

    readonly property real slant: 0            // tranches droites
    readonly property real ratio: height > 0 ? slant / height : 0

    // Largeur hors inclinaison : les tranches voisines s'emboîtent
    width: selected ? expandedWidth : WallpaperConfig.sliceWidth

    Behavior on width {
        NumberAnimation {
            duration: 320
            easing.type: Easing.OutCubic
        }
    }

    // Le conteneur est cisaillé et découpé, l'image est redressée à l'intérieur
    Item {
        id: sheared
        x: 1                       // un pixel sous le contour, qui lisse le bord
        width: root.width - 2
        height: root.height
        clip: true
        transform: Matrix4x4 {
            matrix: Qt.matrix4x4(1, -root.ratio, 0, root.slant, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
        }

        Rectangle {
            anchors.fill: parent
            color: Theme.hover
        }

        Image {
            id: picture
            x: -1
            width: root.width + root.slant
            height: root.height
            transform: Matrix4x4 {
                matrix: Qt.matrix4x4(1, root.ratio, 0, -root.slant, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
            }
            source: root.path === "" ? "" : "file://" + root.path.split("/").map(encodeURIComponent).join("/")
            // Décodée à la taille de la tranche ouverte, pas en pleine résolution
            sourceSize: Qt.size(Math.round((root.expandedWidth + root.slant) * Screen.devicePixelRatio),
                Math.round(root.height * Screen.devicePixelRatio))
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            opacity: status === Image.Ready ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 200
                }
            }
        }

        // Tranches au repos assombries
        Rectangle {
            anchors.fill: parent
            color: Theme.ink
            opacity: root.selected ? 0 : mouse.containsMouse ? 0.15 : 0.45

            Behavior on opacity {
                NumberAnimation {
                    duration: 200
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

    Text {
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: root.slant / 2
        visible: picture.status === Image.Error
        text: "×"
        color: Theme.mutedColor
        font.pixelSize: 24
    }

    // Contour, qui lisse aussi les bords inclinés
    Shape {
        width: root.width + root.slant
        height: root.height
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeColor: root.selected ? Theme.vermilion : Theme.lacquer
            strokeWidth: 3
            joinStyle: ShapePath.MiterJoin
            startX: root.slant
            startY: 1

            PathLine {
                x: root.width + root.slant - 1
                y: 1
            }
            PathLine {
                x: root.width - 1
                y: root.height - 1
            }
            PathLine {
                x: 1
                y: root.height - 1
            }
            PathLine {
                x: root.slant
                y: 1
            }
        }
    }

    // Coche sur l’image affichée
    Box {
        visible: root.displayed
        x: root.slant * 0.9 + 12
        y: 12
        width: 24
        height: 24
        color: Theme.vermilion

        Sign {
            anchors.centerIn: parent
            text: "check"
            color: Theme.accentText
            font.pixelSize: 17
        }
    }
}
