import QtQuick
import Quickshell.Io
import qs.components
import qs.config
import qs.services

// Éditeur du fichier d'un projet Compose
Item {
    id: root
    readonly property var project: Docker.view === "compose" ? Docker.target : null
    readonly property bool busy: project !== null && Docker.busy["project:" + project.name] !== undefined
    property int rank: 0
    property string original: ""
    property bool missing: false
    readonly property bool changed: box.text !== original
    readonly property string path: project ? project.files[rank] || "" : ""

    onProjectChanged: rank = 0
    onPathChanged: {
        if (path === "")
            return
        file.path = ""
        file.path = path
        file.reload()
    }
    function load(text) {
        original = text
        box.text = text
        box.edit.cursorPosition = 0
    }

    FileView {
        id: file
        printErrors: false
        onLoaded: {
            root.missing = false
            root.load(text())
        }
        onLoadFailed: {
            root.missing = true
            root.load("services:\n  web:\n    image: nginx:alpine\n    ports:\n      - \"8080:80\"\n    restart: unless-stopped\n")
        }
    }

    function save(launch) {
        const saved = box.text
        Projects.write(project, rank, saved, launch, () => {
            original = saved
            missing = false
            if (launch)
                Docker.back()
        })
    }

    Item {
        id: top
        width: parent.width
        height: 30

        Text {
            anchors.left: parent.left
            anchors.right: files.left
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideMiddle
            text: root.path + (root.missing ? "   (nouveau fichier)" : "")
            color: Theme.mutedColor
            font.family: Theme.monoFont
            font.pixelSize: 11
        }
        Row {
            id: files
            anchors.right: parent.right
            spacing: 6

            Repeater {
                model: root.project && root.project.files.length > 1 ? root.project.files : []

                Chip {
                    required property string modelData
                    required property int index
                    text: modelData.split("/").pop()
                    selected: root.rank === index
                    enabled: !root.changed
                    onClicked: root.rank = index
                }
            }
            Chip {
                visible: !root.missing
                text: "Dossier"
                onClicked: Docker.openFolder(root.project.folder)
            }
        }
    }

    TextBox {
        id: box
        anchors.top: top.bottom
        anchors.topMargin: 10
        anchors.bottom: footer.top
        anchors.bottomMargin: 12
        width: parent.width
        color: Theme.ink
        // YAML refuse les tabulations
        edit.Keys.onTabPressed: edit.insert(edit.cursorPosition, "  ")
    }

    Item {
        id: footer
        anchors.bottom: parent.bottom
        width: parent.width
        height: 34

        Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: buttons.left
            anchors.rightMargin: 16
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
            text: Docker.message !== "" ? Docker.message : "Vérifié avant d’être enregistré, ancienne version en .bak"
            color: Docker.message !== "" && Docker.failed ? Theme.vermilion : Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: 12
        }
        Row {
            id: buttons
            anchors.right: parent.right
            spacing: 8

            ActionButton {
                text: root.changed ? "Annuler" : "Retour"
                onClicked: Docker.back()
            }
            ActionButton {
                text: "Enregistrer"
                enabled: (root.changed || root.missing) && !root.busy
                onClicked: root.save(false)
            }
            ActionButton {
                text: root.busy ? Docker.busy["project:" + root.project.name] : root.missing ? "Créer et lancer" : "Enregistrer et appliquer"
                primary: true
                enabled: !root.busy
                onClicked: root.save(true)
            }
        }
    }
}
