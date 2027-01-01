import QtQuick
import qs.components
import qs.config
import qs.services

// Génère un thème à partir d'une image du dossier de fonds d'écran
Item {
    id: root

    Column {
        id: options
        width: parent.width
        spacing: 12

        Flow {
            width: parent.width
            spacing: 6

            Repeater {
                model: Themes.schemes

                Chip {
                    required property var modelData
                    text: modelData[1]
                    selected: Themes.scheme === modelData[0]
                    onClicked: Themes.setScheme(modelData[0])
                }
            }
        }

        Row {
            spacing: 6

            Chip {
                text: "Sombre"
                selected: Themes.mode === "dark"
                onClicked: Themes.setMode("dark")
            }
            Chip {
                text: "Clair"
                selected: Themes.mode === "light"
                onClicked: Themes.setMode("light")
            }

            Item {
                width: 14
                height: 1
            }

            Text {
                height: 28
                visible: Themes.generated.length > 1
                verticalAlignment: Text.AlignVCenter
                text: "Couleur source"
                rightPadding: 6
                color: Theme.mutedColor
                font.family: Theme.fontFamily
                font.pixelSize: 12
            }

            // Les couleurs dominantes trouvées par matugen
            Repeater {
                model: Themes.generated.length > 1 ? Themes.generated : []

                Box {
                    required property var modelData
                    required property int index
                    width: 28
                    height: 28
                    color: {
                        const s = modelData.colors.source_color.dark
                        return typeof s === "string" ? s : s.color
                    }
                    border.width: Themes.source === index ? 3 : 1
                    border.color: Themes.source === index ? Theme.ivory : Theme.line

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Themes.setSource(parent.index)
                    }
                }
            }
        }
    }

    GridView {
        id: grid
        anchors.top: options.bottom
        anchors.topMargin: 16
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.rightMargin: -10
        anchors.bottom: parent.bottom
        clip: true
        cellWidth: Math.floor(width / 3)
        cellHeight: Math.round((cellWidth - 10) * 0.625) + 10
        cacheBuffer: 400
        model: Gallery.all

        delegate: Item {
            id: cell
            required property var modelData
            readonly property bool selected: Themes.image === modelData.path
            width: grid.cellWidth
            height: grid.cellHeight

            Rectangle {
                width: parent.width - 10
                height: parent.height - 10
                color: Theme.hover

                Image {
                    anchors.fill: parent
                    source: "file://" + cell.modelData.path.split("/").map(encodeURIComponent).join("/")
                    sourceSize: Qt.size(480, 300)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    opacity: status === Image.Ready ? 1 : 0

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 200
                        }
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    color: "transparent"
                    border.width: cell.selected ? 3 : 1
                    border.color: cell.selected ? Theme.vermilion : mouse.containsMouse ? Theme.ivory : "transparent"
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Themes.pickImage(cell.modelData.path)
                }
            }
        }
    }

    Text {
        anchors.centerIn: grid
        visible: Gallery.scanned && Gallery.all.length === 0
        text: "Aucune image dans " + Gallery.folder
        color: Theme.mutedColor
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }
}
