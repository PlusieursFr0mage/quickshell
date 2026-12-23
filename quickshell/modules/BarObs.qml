import Quickshell
import QtQuick
import qs.components
import qs.config
import qs.services

// OBS : logo grisé hors enregistrement, petit menu dessous au clic
Item {
    id: root

    property bool menuOpen: false
    readonly property bool hovered: widgetHover.hovered || menuHover.hovered

    readonly property string status: !Obs.connected ? "OBS non connecté"
        : Obs.recording ? (Obs.paused ? "Enregistrement en pause" : "Enregistrement en cours")
        : "OBS prêt"

    implicitWidth: Theme.workspaceSize
    implicitHeight: Theme.workspaceSize

    Rectangle {
        anchors.fill: parent
        radius: Theme.workspaceRadius
        color: widgetHover.hovered || root.menuOpen ? Theme.hover : "transparent"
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
        visible: root.menuOpen
        color: "transparent"
        implicitWidth: 230
        implicitHeight: panel.height + 10

        Item {
            anchors.fill: parent

            HoverHandler {
                id: menuHover
            }

            Rectangle {
                id: panel
                anchors.top: parent.top
                anchors.topMargin: 10
                anchors.left: parent.left
                anchors.right: parent.right
                height: content.implicitHeight
                radius: Theme.menuRadius
                color: Theme.menuBg
                border.width: 1
                border.color: Theme.line

                Column {
                    id: content
                    width: parent.width
                    padding: 6
                    spacing: 4

                    Row {
                        leftPadding: 10
                        topPadding: 6
                        spacing: 8

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 7
                            height: 7
                            radius: 4
                            color: Obs.recording ? Theme.vermilion
                                : Obs.connected ? Theme.gold
                                : Theme.muted
                        }
                        Text {
                            text: root.status
                            color: Theme.ivory
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            font.weight: Font.Medium
                        }
                    }

                    Text {
                        visible: Obs.recording
                        leftPadding: 10
                        text: Obs.timecode
                        color: Theme.ivory
                        font.family: Theme.monoFont
                        font.pixelSize: 24
                        font.weight: Font.Bold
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
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.smallFontSize
                    }
                }
            }
        }
    }
}
