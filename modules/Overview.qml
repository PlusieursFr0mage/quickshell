import QtQuick
import qs.components
import qs.config
import qs.services

// Aperçu des bureaux, avec les fenêtres de chacun, disposées pour être lisibles et non à leur
// place exacte. Clic : y aller ; en haut, retour au panneau
Item {
    id: root
    required property string screenName
    readonly property var list: Umbriel.forOutput(screenName)
    readonly property real cell: Math.min(278, (width - 120) / 4)

    // Partage une case entre n fenêtres : à droite, puis en dessous
    function tiles(n, w, h) {
        const out = []
        let x = 6, y = 6
        w -= 12
        h -= 12
        for (let i = 0; i < n; i++) {
            if (i === n - 1) {
                out.push([x, y, w, h])
            } else if (w > h * 1.1) {
                const c = (w - 4) / 2
                out.push([x, y, c, h])
                x += c + 4
                w = c
            } else {
                const c = (h - 4) / 2
                out.push([x, y, w, c])
                y += c + 4
                h = c
            }
        }
        return out
    }

    Column {
        anchors.centerIn: parent
        spacing: 34

        // Comme les outils : l'horloge ramène au panneau central, puis le titre
        Column {
            anchors.horizontalCenter: parent.horizontalCenter

            ToolHead {
                anchors.horizontalCenter: parent.horizontalCenter
                onClicked: Hub.toggle("hub", root.screenName)
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 2
                height: 24
                color: Theme.vermilion
            }
            Box {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 440
                height: 64
                color: Theme.ink
                border.width: 1
                border.color: Theme.line

                Column {
                    x: 16
                    anchors.verticalCenter: parent.verticalCenter

                    Text {
                        text: "Aperçu"
                        color: Theme.mutedColor
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                    }
                    Text {
                        width: 260
                        elide: Text.ElideRight
                        text: Umbriel.focusedWindow ? Umbriel.focusedWindow.title || Umbriel.focusedWindow.app_id : "Bureau vide"
                        color: Theme.textColor
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                        font.weight: Font.Medium
                    }
                }
                Label {
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    text: Object.keys(Umbriel.windows).length + " FENÊTRES"
                }
                Brackets {}
            }
        }

        Grid {
            anchors.horizontalCenter: parent.horizontalCenter
            columns: 4
            columnSpacing: 22
            rowSpacing: 46

            Repeater {
                model: Viseur.workspaces

                Item {
                    id: slot
                    required property int index
                    readonly property var workspace: root.list.find(w => w.idx === index + 1) || null
                    readonly property var windows: Umbriel.windowsOf(workspace)
                    readonly property bool current: workspace !== null && workspace.is_active
                    readonly property var places: root.tiles(windows.length, width, height)
                    readonly property int column: index % 4
                    width: root.cell
                    height: Math.round(width * 9 / 16)

                    // Arborescence au-dessus des cases
                    Rectangle {
                        x: parent.width / 2
                        y: -34
                        width: 1
                        height: 32
                        color: Viseur.half
                    }
                    Rectangle {
                        x: slot.column === 0 ? parent.width / 2 : 0
                        y: -34
                        width: slot.column === 0 ? parent.width / 2 + 22 : slot.column === 3 ? parent.width / 2 : parent.width + 22
                        height: 1
                        color: Viseur.half
                    }
                    Label {
                        y: -23
                        text: String(slot.index + 1).padStart(2, "0") + (slot.windows.length > 0 ? " · " + slot.windows.length : "")
                        color: slot.current ? Theme.vermilion : Theme.mutedColor
                    }

                    Box {
                        readonly property bool aim: true
                        anchors.fill: parent
                        color: Theme.ink
                        border.width: 1
                        border.color: Theme.line

                        DotText {
                            anchors.centerIn: parent
                            visible: slot.windows.length === 0
                            opacity: 0.3
                            text: String(slot.index + 1).padStart(2, "0")
                            dot: 4
                            gap: 1.5
                        }
                        Repeater {
                            model: slot.windows

                            Box {
                                id: mini
                                required property var modelData
                                required property int index
                                readonly property var place: slot.places[index] || [0, 0, 0, 0]
                                x: place[0]
                                y: place[1]
                                width: place[2]
                                height: place[3]
                                clip: true
                                color: Theme.hover
                                border.width: 1
                                border.color: Viseur.half

                                AppSign {
                                    anchors.centerIn: parent
                                    anchors.verticalCenterOffset: mini.height > 56 ? -9 : 0
                                    program: mini.modelData.app_id
                                    size: Math.min(20, mini.height - 8)
                                }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.bottom
                                    anchors.bottomMargin: Math.max(4, mini.height / 2 - 26)
                                    visible: mini.height > 56
                                    width: Math.min(implicitWidth, mini.width - 10)
                                    elide: Text.ElideRight
                                    text: mini.modelData.title || mini.modelData.app_id
                                    color: Theme.textColor
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12
                                }
                            }
                        }
                        MouseArea {
                            id: over
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Umbriel.focusWorkspace(root.screenName, slot.index + 1)
                                Hub.clear()
                            }
                        }
                        Brackets {
                            lit: slot.current || over.containsMouse
                        }
                    }
                }
            }
        }
    }
}
