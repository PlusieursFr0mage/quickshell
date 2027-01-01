import QtQuick
import qs.components
import qs.config
import qs.services

// Processus les plus gourmands ; un clic ouvre le moniteur complet dessus
HubModule {
    id: root
    title: "Processus"
    tag: "CPU     MEM"
    shown: Hub.open.includes("system")

    Column {
        anchors.top: root.heading.bottom
        width: parent.width

        Repeater {
            model: 7

            Rectangle {
                id: row
                required property int index
                readonly property var process: Processes.ready ? Processes.top[index] || null : null
                readonly property bool aim: true
                width: parent.width
                height: 22
                color: mouse.containsMouse ? Theme.hover : "transparent"
                visible: process !== null

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 62
                    text: row.process ? row.process.pid : ""
                    color: Theme.mutedColor
                    font.family: Viseur.labelFont
                    font.pixelSize: 12
                }
                Text {
                    x: 62
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 170
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: row.process ? row.process.name : ""
                    color: Theme.textColor
                    font.family: Viseur.labelFont
                    font.pixelSize: 14
                }
                Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 56
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.process ? row.process.cpu.toFixed(1) : ""
                    color: row.process && row.process.cpu >= 50 ? Theme.vermilion : Theme.textColor
                    font.family: Viseur.labelFont
                    font.pixelSize: 13
                }
                Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.process ? Processes.size(row.process.res) : ""
                    color: Theme.mutedColor
                    font.family: Viseur.labelFont
                    font.pixelSize: 13
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        Processes.selected = row.process.pid
                        DockPanel.toggle("processes", Hub.screenName)
                    }
                }
            }
        }
    }
    Chip {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        text: "Tout voir"
        onClicked: DockPanel.toggle("processes", Hub.screenName)
    }
}
