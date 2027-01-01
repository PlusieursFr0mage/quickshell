import QtQuick
import Quickshell
import qs.config
import qs.services

// Tableau des processus : mêmes colonnes que htop. Un clic sur un titre trie, un second inverse
Item {
    id: root
    readonly property var columns: [["pid", "PID", 62], ["user", "UTILISATEUR", 100], ["pri", "PRI", 38], ["ni", "NI", 38], ["virt", "VIRT", 58], ["res", "RES", 58], ["shr", "SHR", 58],
        ["state", "S", 26], ["cpu", "CPU%", 56], ["mem", "MEM%", 54], ["time", "TIME+", 80], ["command", "COMMANDE", 0]]
    readonly property real fixed: columns.reduce((a, c) => a + c[2], 0)

    function widthOf(column) {
        return column[2] > 0 ? column[2] : width - fixed - 14
    }
    function isText(key) {
        return key === "user" || key === "command"
    }
    function textOf(p, key) {
        switch (key) {
        case "virt":
        case "res":
        case "shr":
            return Processes.size(p[key])
        case "cpu":
        case "mem":
            return p[key].toFixed(1)
        case "time":
            return Processes.clock(p.time)
        case "command":
            return (Processes.tree && p.depth > 0 ? "   ".repeat(p.depth - 1) + "└─ " : "") + p.command
        }
        return String(p[key])
    }
    function colorOf(p, key) {
        if (key === "cpu" && p.cpu >= 50 || key === "state" && p.state === "R" || key === "ni" && p.ni < 0)
            return Theme.vermilion
        if (key === "state" && (p.state === "D" || p.state === "Z"))
            return Viseur.alert
        if (key === "user" && p.user !== Processes.user || key === "cpu" && p.cpu < 0.05 || ["pid", "pri", "ni", "virt", "shr", "state"].includes(key))
            return Theme.mutedColor
        return Theme.textColor
    }

    Rectangle {
        id: header
        width: parent.width
        height: 26
        color: Theme.hover

        Row {
            x: 7
            height: parent.height

            Repeater {
                model: root.columns

                Item {
                    id: title
                    required property var modelData
                    readonly property bool sorted: Processes.sort === modelData[0]
                    width: root.widthOf(modelData)
                    height: header.height

                    Text {
                        anchors.fill: parent
                        anchors.leftMargin: root.isText(title.modelData[0]) ? 10 : 0
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: root.isText(title.modelData[0]) ? Text.AlignLeft : Text.AlignRight
                        text: title.modelData[1]
                        color: title.sorted ? Theme.vermilion : over.containsMouse ? Theme.ivory : Theme.mutedColor
                        font.family: Viseur.labelFont
                        font.pixelSize: 12
                    }
                    MouseArea {
                        id: over
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Processes.sortBy(title.modelData[0])
                    }
                }
            }
        }
    }

    ListView {
        id: list
        anchors.top: header.bottom
        anchors.topMargin: 2
        anchors.bottom: parent.bottom
        width: parent.width
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        reuseItems: true
        model: ScriptModel {
            values: Processes.order
        }

        Connections {
            target: Processes
            function onSelectedChanged() {
                const i = Processes.order.indexOf(Processes.selected)
                if (i >= 0)
                    list.positionViewAtIndex(i, ListView.Contain)
            }
        }

        delegate: Rectangle {
            id: row
            required property int modelData
            readonly property var process: Processes.byPid[modelData] || null
            readonly property bool current: Processes.selected === modelData
            width: list.width
            height: 20
            color: current ? Theme.ivory : mouse.containsMouse ? Theme.hover : "transparent"

            Row {
                x: 7
                height: parent.height

                Repeater {
                    model: root.columns

                    Text {
                        required property var modelData
                        width: root.widthOf(modelData)
                        height: row.height
                        leftPadding: root.isText(modelData[0]) ? 10 : 0
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: root.isText(modelData[0]) ? Text.AlignLeft : Text.AlignRight
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: row.process ? root.textOf(row.process, modelData[0]) : ""
                        color: row.current ? Theme.ink : row.process ? root.colorOf(row.process, modelData[0]) : Theme.mutedColor
                        font.family: Viseur.labelFont
                        font.pixelSize: 13
                    }
                }
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: Processes.selected = row.modelData
            }
        }
    }
    // Position dans la liste
    Rectangle {
        anchors.right: parent.right
        visible: list.visibleArea.heightRatio < 1
        y: list.y + list.visibleArea.yPosition * list.height
        width: 2
        height: Math.max(20, list.visibleArea.heightRatio * list.height)
        color: Viseur.half
    }
    Text {
        anchors.centerIn: list
        visible: Processes.ready && Processes.order.length === 0
        text: "Aucun processus ne correspond"
        color: Theme.mutedColor
        font.family: Theme.fontFamily
        font.pixelSize: 14
    }
}
