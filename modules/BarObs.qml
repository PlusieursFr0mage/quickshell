import Quickshell
import QtQuick
import qs.components
import qs.config
import qs.services

// Widget OBS de la barre : logo + menu démarrer/arrêter juste en dessous
Item {
    id: root

    property bool menuOpen: false
    readonly property bool hovered: widgetHover.hovered || menuHover.hovered

    readonly property string status: !Obs.connected ? "OBS non connecté"
        : Obs.recording ? (Obs.paused ? "Enregistrement en pause" : "Enregistrement en cours")
        : "OBS prêt"

    implicitWidth: logo.implicitWidth
    implicitHeight: logo.implicitHeight

    Rectangle {

        id: obs
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.backgroundSize
        height: Theme.backgroundSize
        color: Theme.background
        radius: Theme.backgroundRadius

        ObsLogo {
            id: logo
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: parent.horizontalCenter
            recording: Obs.recording
        }

        MouseArea {
            anchors.fill: parent
            anchors.margins: 0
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
            visible: root.menuOpen
            color: "transparent"
            implicitWidth: 240
            implicitHeight: panel.height + 6

            Item {
                anchors.fill: parent

                HoverHandler {
                    id: menuHover
                }

                Rectangle {
                    id: panel
                    anchors.top: parent.top
                    anchors.topMargin: 6
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: content.implicitHeight + 28
                    radius: 16
                    color: Theme.menuColor
                    border.width: 1
                    border.color: Theme.glassBorder

                    Column {
                        id: content
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 10

                        Row {
                            spacing: 8

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 8
                                height: 8
                                radius: 4
                                color: Obs.recording ? Theme.obsRecording
                                    : Obs.connected ? Theme.networkGood
                                    : Theme.mutedColor
                            }
                            Text {
                                text: root.status
                                color: Theme.textColor
                                font.family: Theme.fontFamily
                                font.pixelSize: 13
                                font.weight: Font.Medium
                            }
                        }

                        Text {
                            visible: Obs.recording
                            text: Obs.timecode
                            color: Theme.textColor
                            font.family: Theme.fontFamily
                            font.pixelSize: 26
                            font.weight: Font.Light
                        }

                        MenuButton {
                            width: parent.width
                            enabled: Obs.connected
                            text: Obs.recording ? "Arrêter l'enregistrement" : "Démarrer l'enregistrement"
                            accent: Obs.recording ? Theme.obsRecording : Theme.networkGood
                            onClicked: {
                                Obs.toggleRecording()
                                root.menuOpen = false
                            }
                        }

                        Text {
                            visible: !Obs.connected
                            width: parent.width
                            wrapMode: Text.WordWrap
                            text: Obs.authRequired
                                ? "Désactive l'authentification dans Outils → Paramètres du serveur WebSocket d'OBS."
                                : "Lance OBS et active le serveur WebSocket (Outils → Paramètres du serveur WebSocket)."
                            color: Theme.mutedColor
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                        }
                    }
                }
            }
        }
    }
}
