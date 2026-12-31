import QtQuick
import Quickshell.Io
import qs.components
import qs.config
import qs.services

// Journaux d'un conteneur, en direct
Item {
    id: root
    readonly property var container: Docker.view === "logs" && Docker.watched ? Docker.target : null
    property string filter: search.text.trim().toLowerCase()
    property bool follow: true

    onContainerChanged: {
        reader.running = false
        lines.clear()
        search.text = ""
        follow = true
        if (container !== null)
            reader.running = true
    }

    ListModel {
        id: lines
    }
    Process {
        id: reader
        // Les deux sorties du conteneur, mêlées dans l'ordre
        command: root.container ? ["sh", "-c", 'exec docker logs -f --tail "$1" "$2" 2>&1', "sh", String(DockerConfig.logLines), root.container.key] : []
        property var waiting: []
        stdout: SplitParser {
            onRead: line => {
                reader.waiting.push({ line: line.replace(/\x1b\[[0-9;?]*[A-Za-z]/g, "").replace(/\r/g, "") })
                if (!flush.running)
                    flush.start()
            }
        }
    }
    // Par paquets : un conteneur bavard ne bloque pas l'affichage
    Timer {
        id: flush
        interval: 80
        onTriggered: {
            lines.append(reader.waiting)
            reader.waiting = []
            if (lines.count > 5000)
                lines.remove(0, lines.count - 5000)
            if (root.follow)
                Qt.callLater(list.positionViewAtEnd)
        }
    }

    Row {
        id: tools
        anchors.right: parent.right
        spacing: 8

        Field {
            id: search
            width: 220
            height: 30
            placeholder: "Filtrer"
        }
        Chip {
            anchors.verticalCenter: parent.verticalCenter
            text: "Suivre"
            selected: root.follow
            onClicked: {
                root.follow = !root.follow
                if (root.follow)
                    list.positionViewAtEnd()
            }
        }
        Chip {
            anchors.verticalCenter: parent.verticalCenter
            text: "Copier"
            onClicked: {
                const out = []
                for (let i = 0; i < lines.count; i++)
                    if (root.filter === "" || lines.get(i).line.toLowerCase().includes(root.filter))
                        out.push(lines.get(i).line)
                Docker.copy(out.join("\n"))
                Docker.tell(out.length + " lignes copiées", false)
            }
        }
    }

    CutRect {
        anchors.top: tools.bottom
        anchors.topMargin: 12
        anchors.bottom: parent.bottom
        width: parent.width
        radius: 10
        color: Theme.ink
        border.width: 1
        border.color: Theme.line

        ListView {
            id: list
            anchors.fill: parent
            anchors.margins: 12
            anchors.rightMargin: 16
            clip: true
            model: lines
            boundsBehavior: Flickable.StopAtBounds
            reuseItems: true
            // Remonter dans la liste arrête le suivi ; revenir en bas le reprend
            onMovementEnded: root.follow = atYEnd

            delegate: Text {
                required property string line
                readonly property bool kept: root.filter === "" || line.toLowerCase().includes(root.filter)
                width: list.width
                height: kept ? implicitHeight : 0
                visible: kept
                wrapMode: Text.WrapAnywhere
                textFormat: Text.PlainText
                text: line
                color: /\b(error|erreur|fatal|panic|exception|critical)\b/i.test(line) ? Theme.vermilion : /\bwarn(ing)?\b/i.test(line) ? Theme.gold : Theme.textColor
                font.family: Theme.monoFont
                font.pixelSize: 11
                lineHeight: 1.25
            }
        }
        ScrollMark {
            x: parent.width - 8
            offset: list.y
            page: list
        }
        Text {
            anchors.centerIn: parent
            visible: lines.count === 0
            text: "Ce conteneur n’a encore rien écrit"
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: 12
        }
    }
}
