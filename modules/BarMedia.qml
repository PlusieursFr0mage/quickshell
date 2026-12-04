import QtQuick
import qs.components
import qs.config
import qs.services

// Mini lecteur pour la barre : titre en cours, « artiste · source », clic = lecture/pause
Item {
    id: root
    visible: Media.active !== null
    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    readonly property real textWidth: Math.min(
        Math.max(titleText.implicitWidth, subText.implicitWidth),
        Theme.barMediaMaxWidth
    )

    Row {
        id: row
        spacing: 8

        PlayPauseIcon {
            anchors.verticalCenter: parent.verticalCenter
            playing: Media.playing
            color: Theme.mediaColor
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter

            Text {
                id: titleText
                width: root.textWidth
                elide: Text.ElideRight
                text: Media.title !== "" ? Media.title : Media.source
                color: Theme.textColor
                font.family: Theme.fontFamily
                font.pixelSize: 12
                font.weight: Font.Medium
            }
            Text {
                id: subText
                width: root.textWidth
                elide: Text.ElideRight
                text: [Media.artist, Media.source].filter(s => s !== "").join(" · ")
                color: Theme.mutedColor
                font.family: Theme.fontFamily
                font.pixelSize: 10
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: Media.togglePlaying()
    }
}
