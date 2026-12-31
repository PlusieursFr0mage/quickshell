import Quickshell
import QtQuick
import qs.components
import qs.config
import qs.services

// OBS : cartouche carré, logo grisé au repos, filet vermillon pendant l'enregistrement ; menu dessous au clic
Item {
    id: root

    property bool menuOpen: false
    readonly property bool hovered: widgetHover.hovered || menuHover.hovered

    readonly property string status: !Obs.connected ? "OBS non connecté"
        : Obs.recording ? (Obs.paused ? "Enregistrement en pause" : "Enregistrement en cours")
        : "OBS prêt"

    implicitWidth: Theme.backgroundSize
    implicitHeight: Theme.backgroundSize

    Cartouche {
        anchors.fill: parent
        padding: 0
        lit: Obs.recording || root.menuOpen
        color: widgetHover.hovered ? Theme.hover : Theme.background
    }

    ObsLogo {
        anchors.centerIn: parent
        recording: Obs.recording
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.menuOpen = !root.menuOpen
    }

    HoverHandler {
        id: widgetHover
    }

    // Referme le menu un instant après que le pointeur l'a quitté
    Timer {
        interval: 800
        running: root.menuOpen && !root.hovered
        onTriggered: root.menuOpen = false
    }

    PopupWindow {
        anchor.item: root
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
        visible: root.menuOpen && BarState.open
        color: "transparent"
        implicitWidth: 240
        implicitHeight: panel.height + 8

        Item {
            anchors.fill: parent

            HoverHandler {
                id: menuHover
            }

            CutRect {
                id: panel
                anchors.top: parent.top
                anchors.topMargin: 8
                anchors.left: parent.left
                anchors.right: parent.right
                height: content.implicitHeight
                radius: Theme.menuRadius
                color: Theme.menuColor
                border.width: 1
                border.color: Theme.glassBorder

                Column {
                    id: content
                    width: parent.width
                    padding: 6
                    spacing: 2

                    // En-tête : kanji 録 (enregistrer) et état
                    Row {
                        leftPadding: 10
                        topPadding: 8
                        bottomPadding: 6
                        spacing: 10

                        KanjiTag {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "録"
                            font.pixelSize: 20
                            font.family: Irezumi.brushFont
                            font.weight: Irezumi.brushWeight
                            color: Obs.recording ? Theme.vermilion : Theme.mutedColor
                        }

                        Column {
                            anchors.verticalCenter: parent.verticalCenter

                            Text {
                                text: root.status
                                color: Theme.textColor
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize
                                font.weight: Font.Medium
                            }
                            Text {
                                visible: Obs.recording
                                text: Obs.timecode
                                color: Theme.vermilion
                                font.family: Theme.monoFont
                                font.pixelSize: Theme.fontSize
                                font.weight: Font.Bold
                            }
                        }
                    }

                    Rectangle {
                        x: 6
                        width: content.width - 24
                        height: 1
                        color: Theme.glassBorder
                    }

                    MenuButton {
                        width: content.width - 12
                        enabled: Obs.connected
                        text: Obs.recording ? "Arrêter l’enregistrement" : "Démarrer l’enregistrement"
                        onClicked: {
                            Obs.toggleRecording()
                            root.menuOpen = false
                        }
                    }

                    Text {
                        visible: !Obs.connected
                        width: content.width - 12
                        leftPadding: 10
                        rightPadding: 10
                        bottomPadding: 6
                        wrapMode: Text.WordWrap
                        text: Obs.authRequired
                            ? "Désactive l’authentification dans Outils → Paramètres du serveur WebSocket d’OBS."
                            : "Lance OBS et active le serveur WebSocket (Outils → Paramètres du serveur WebSocket)."
                        color: Theme.mutedColor
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.smallFontSize
                    }
                }
            }
        }
    }
}
