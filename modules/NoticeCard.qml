import QtQuick
import Quickshell.Services.Notifications
import qs.components
import qs.config

// Un avis : application, titre, texte, actions. Clic : l'action principale s'il y en a une, puis il est retiré
Box {
    id: root
    property var notice: null
    readonly property bool aim: true
    readonly property var actions: notice ? notice.actions.filter(a => a.identifier !== "default" && a.text !== "") : []

    height: column.height + 20
    color: Theme.ink
    border.width: 1
    border.color: notice && notice.urgency === NotificationUrgency.Critical ? Viseur.alert : mouse.containsMouse ? Theme.ivory : Theme.line

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            const main = root.notice.actions.find(a => a.identifier === "default")
            if (main)
                main.invoke()
            else
                root.notice.dismiss()
        }
    }
    Column {
        id: column
        x: 12
        y: 9
        width: parent.width - 24
        spacing: 2

        Label {
            width: parent.width
            elide: Text.ElideRight
            text: root.notice ? (root.notice.appName || "Système").toUpperCase() : ""
            color: Theme.mutedColor
        }
        Text {
            width: parent.width
            elide: Text.ElideRight
            text: root.notice ? root.notice.summary : ""
            textFormat: Text.PlainText
            color: Theme.textColor
            font.family: Theme.fontFamily
            font.pixelSize: 15
            font.weight: Font.Medium
        }
        Text {
            width: parent.width
            visible: text !== ""
            wrapMode: Text.WordWrap
            maximumLineCount: 3
            elide: Text.ElideRight
            text: root.notice ? root.notice.body : ""
            textFormat: Text.PlainText
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: 13
        }
        Row {
            topPadding: 6
            spacing: 6
            visible: root.actions.length > 0

            Repeater {
                model: root.actions

                Chip {
                    required property var modelData
                    text: modelData.text
                    onClicked: modelData.invoke()
                }
            }
        }
    }
}
