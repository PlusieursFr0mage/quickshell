import QtQuick
import qs.components
import qs.config
import qs.services

// Musique : titre, avancement en carrés (clic : s'y rendre) et commandes
HubModule {
    id: root
    readonly property bool playable: Media.active !== null

    function clock(s) {
        return Math.floor(s / 60) + ":" + String(Math.floor(s % 60)).padStart(2, "0")
    }

    Text {
        id: title
        width: parent.width
        elide: Text.ElideRight
        text: root.playable ? Media.title || Media.source : "Aucune musique"
        color: root.playable ? Theme.textColor : Theme.mutedColor
        font.family: Theme.fontFamily
        font.pixelSize: 19
        font.weight: Font.Medium
    }
    Text {
        id: artist
        anchors.top: title.bottom
        width: parent.width
        elide: Text.ElideRight
        text: root.playable ? Media.artist || Media.source : "Lance un lecteur ou une vidéo"
        color: Theme.mutedColor
        font.family: Theme.fontFamily
        font.pixelSize: 13
    }
    Row {
        id: progress
        readonly property bool aim: Media.length > 0
        readonly property int head: Media.length > 0 ? Math.round(Media.position / Media.length * 47) : -1
        anchors.top: artist.bottom
        anchors.topMargin: 16
        spacing: 2

        Repeater {
            model: 48

            Rectangle {
                required property int index
                width: 6
                height: 7
                color: index === progress.head ? Theme.vermilion : index < progress.head ? Theme.ivory : Viseur.rest
            }
        }
        TapHandler {
            margin: 6
            onTapped: event => Media.seek(event.position.x / progress.width * Media.length)
        }
    }
    Row {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        spacing: 6
        opacity: root.playable ? 1 : 0.35
        enabled: root.playable

        Repeater {
            model: [["previous", () => Media.previous()], [Media.playing ? "pause" : "play", () => Media.togglePlaying()], ["next", () => Media.next()]]

            Box {
                id: button
                required property var modelData
                readonly property bool aim: true
                width: 44
                height: 38
                border.width: 1
                border.color: over.containsMouse ? Theme.ivory : Theme.line

                Sign {
                    anchors.centerIn: parent
                    text: button.modelData[0]
                    font.pixelSize: 15
                }
                MouseArea {
                    id: over
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: button.modelData[1]()
                }
            }
        }
    }
    Label {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 10
        visible: Media.length > 0
        text: root.clock(Media.position) + " / " + root.clock(Media.length)
    }
}
