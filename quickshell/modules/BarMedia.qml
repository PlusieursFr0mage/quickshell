import QtQuick
import qs.components
import qs.config
import qs.services

// Média en cours : « titre · artiste », clic = lecture/pause ; « Aucun média » sinon
Item {
    id: root
    readonly property bool hasMedia: Media.active !== null
    readonly property string label: !hasMedia ? "Aucun média"
        : [Media.title !== "" ? Media.title : Media.source, Media.artist]
            .filter(s => s !== "").join(" · ")

    implicitWidth: row.implicitWidth
    implicitHeight: Theme.topSize

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        BarText {
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.hasMedia
            text: "♪"
        }

        PlayPauseIcon {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.hasMedia
            width: 9
            height: 9
            playing: Media.playing
            color: Media.playing ? Theme.vermilion : Theme.muted
        }

        BarText {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, Theme.barMediaMaxWidth)
            elide: Text.ElideRight
            text: root.label
            color: Media.playing ? Theme.ivory : Theme.muted
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.hasMedia
        cursorShape: Qt.PointingHandCursor
        onClicked: Media.togglePlaying()
    }
}
