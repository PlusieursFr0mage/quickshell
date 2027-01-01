import QtQuick
import qs.components
import qs.config
import qs.services

// Avis reçus : un clic les retire
HubModule {
    id: root
    title: "Avis"
    tag: Look.quiet ? "SILENCE" : String(Notices.list.length)

    Text {
        anchors.top: root.heading.bottom
        anchors.topMargin: 12
        visible: Notices.list.length === 0
        text: "Rien de nouveau."
        color: Theme.mutedColor
        font.family: Theme.fontFamily
        font.pixelSize: 14
    }
    ListView {
        id: list
        anchors.top: root.heading.bottom
        anchors.bottom: tools.top
        anchors.bottomMargin: 10
        width: parent.width
        clip: true
        spacing: 8
        boundsBehavior: Flickable.StopAtBounds
        model: Notices.list

        delegate: NoticeCard {
            required property var modelData
            width: list.width
            notice: modelData
        }
    }
    Row {
        id: tools
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        spacing: 6

        Chip {
            text: "Silence"
            selected: Look.quiet
            onClicked: Look.quiet = !Look.quiet
        }
        Chip {
            text: "Tout effacer"
            visible: Notices.list.length > 0
            onClicked: Notices.clear()
        }
    }
}
