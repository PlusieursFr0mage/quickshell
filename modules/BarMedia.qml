import QtQuick
import qs.components
import qs.config
import qs.services

// Média, style Ryoku : « ♪ titre · artiste » en JetBrains Mono ; clic = lecture/pause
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

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.hasMedia
            text: "♪"
            color: Theme.mutedColor
            font.family: Theme.monoFont
            font.pixelSize: Theme.smallFontSize
        }

        PlayPauseIcon {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.hasMedia
            width: 9
            height: 9
            playing: Media.playing
            color: Media.playing ? Theme.mediaColor : Theme.mutedColor
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, Theme.barMediaMaxWidth)
            elide: Text.ElideRight
            text: root.label
            color: Media.playing ? Theme.textColor : Theme.mutedColor
            font.family: Theme.monoFont
            font.pixelSize: Theme.smallFontSize
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.hasMedia
        cursorShape: Qt.PointingHandCursor
        onClicked: Media.togglePlaying()
    }
}
