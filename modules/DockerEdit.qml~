import QtQuick
import Quickshell.Io
import qs.components
import qs.config
import qs.services

// Nouveau conteneur, ou modification d'un conteneur existant
Item {
    id: root
    readonly property var target: Docker.view === "edit" ? Docker.target : null
    readonly property bool existing: target !== null && target.raw !== undefined
    readonly property string key: existing ? target.key : "new"
    readonly property bool busy: Docker.busy[key] !== undefined
    property var before: Recipe.empty()
    property string restart: "unless-stopped"
    property string network: ""

    readonly property var form: ({
            name: name.text, image: image.text, ports: ports.text, env: env.text, volumes: volumes.text,
            restart: restart, memory: memory.text, cpus: cpus.text, network: network, command: command.text
        })
    readonly property string problem: Recipe.problem(form)
    readonly property bool changed: JSON.stringify(form) !== JSON.stringify(before)
    readonly property bool live: existing && Recipe.live(before, form)

    Connections {
        target: Docker
        function onViewChanged() {
            if (Docker.view === "edit")
                root.load()
        }
    }
    Component.onCompleted: if (Docker.view === "edit") load()
    function load() {
        let f = Recipe.empty()
        if (existing)
            f = Recipe.fromContainer(target.raw, Docker.imageFor(target))
        else if (target !== null)
            f = Object.assign(f, { image: target.image, ports: target.ports.map(p => p.replace(/^(\d+)/, "$1:$1")).join(", ") })
        name.text = f.name
        image.text = f.image
        ports.text = f.ports
        env.text = f.env
        volumes.text = f.volumes
        memory.text = f.memory
        cpus.text = f.cpus
        command.text = f.command
        restart = f.restart
        network = f.network
        before = f
        flick.contentY = 0
    }
    function submit() {
        if (problem !== "" || busy || existing && !changed)
            return
        if (existing)
            Docker.modify(target, before, form, Docker.back)
        else
            Docker.create(form, Docker.back)
    }

    // Ouvre un fichier compose, existant ou non
    function openCompose(path) {
        const full = path.trim().replace(/^file:\/\//, "").replace(/^~(?=\/)/, picker.home)
        if (full.startsWith("/"))
            Docker.show("compose", Projects.fromFile(/\.ya?ml$/.test(full) ? full : full.replace(/\/$/, "") + "/compose.yaml"))
        else
            Docker.tell("Donne le chemin complet, par exemple ~/docker/site/compose.yaml", true)
    }
    Process {
        id: picker
        onRunningChanged: Docker.picking = running
        readonly property string home: DockerConfig.composeFolder.replace(/^(\/[^\/]+\/[^\/]+).*/, "$1")
        command: ["sh", "-c", `if command -v zenity >/dev/null; then zenity --file-selection --file-filter='Compose | *.yml *.yaml'
            elif command -v kdialog >/dev/null; then kdialog --getopenfilename "$HOME" '*.yml *.yaml'; fi`]
        stdout: StdioCollector {
            onStreamFinished: if (text.trim() !== "") root.openCompose(text)
        }
    }

    Flickable {
        id: flick
        anchors.top: parent.top
        anchors.bottom: footer.top
        anchors.bottomMargin: 12
        width: parent.width - 10
        contentHeight: column.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: column
            width: parent.width
            spacing: 16

            // Fichier compose : seulement pour un nouveau
            Row {
                visible: root.target === null
                width: parent.width
                spacing: 10

                LabeledField {
                    id: compose
                    width: parent.width - openButton.width - browse.width - 20
                    title: "Ouvrir ou créer un projet Docker Compose"
                    placeholder: "~/docker/mon-projet/compose.yaml"
                    onAccepted: root.openCompose(text)
                }
                ActionButton {
                    id: browse
                    anchors.bottom: parent.bottom
                    text: "Parcourir"
                    onClicked: picker.running = true
                }
                ActionButton {
                    id: openButton
                    anchors.bottom: parent.bottom
                    text: "Ouvrir"
                    enabled: compose.text.trim() !== ""
                    onClicked: root.openCompose(compose.text)
                }
            }
            Text {
                visible: root.target === null
                text: "ou lancer une image seule :"
                color: Theme.mutedColor
                font.family: Theme.fontFamily
                font.pixelSize: 12
            }

            Row {
                width: parent.width
                spacing: 16

                LabeledField {
                    id: image
                    width: (parent.width - 16) / 2
                    title: "Image"
                    placeholder: "nginx:alpine"
                    onAccepted: root.submit()
                }
                LabeledField {
                    id: name
                    width: (parent.width - 16) / 2
                    title: "Nom"
                    placeholder: "au hasard"
                    onAccepted: root.submit()
                }
            }
            Row {
                width: parent.width
                spacing: 16

                LabeledField {
                    id: ports
                    width: (parent.width - 16) / 2
                    title: "Ports  —  ordinateur:conteneur"
                    placeholder: "8080:80, 127.0.0.1:5432:5432"
                    onAccepted: root.submit()
                }
                LabeledField {
                    id: command
                    width: (parent.width - 16) / 2
                    title: "Commande"
                    placeholder: "celle de l’image"
                    onAccepted: root.submit()
                }
            }
            Row {
                width: parent.width
                spacing: 16

                Column {
                    width: (parent.width - 16) / 2
                    spacing: 7

                    Text {
                        text: "Variables  —  une par ligne"
                        color: Theme.mutedColor
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.smallFontSize
                    }
                    TextBox {
                        id: env
                        width: parent.width
                        height: 104
                        placeholder: "TZ=Europe/Paris"
                    }
                }
                Column {
                    width: (parent.width - 16) / 2
                    spacing: 7

                    Text {
                        text: "Données  —  dossier ou volume:chemin, une par ligne"
                        color: Theme.mutedColor
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.smallFontSize
                    }
                    TextBox {
                        id: volumes
                        width: parent.width
                        height: 104
                        placeholder: "~/site:/usr/share/nginx/html:ro\nbase:/var/lib/data"
                    }
                }
            }
            Row {
                width: parent.width
                spacing: 16

                Column {
                    width: 370
                    spacing: 7

                    Text {
                        text: "Redémarrage"
                        color: Theme.mutedColor
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.smallFontSize
                    }
                    Choice {
                        options: [["no", "Jamais"], ["on-failure", "Si plantage"], ["unless-stopped", "Sauf si arrêté"], ["always", "Toujours"]]
                        value: root.restart
                        onChosen: value => root.restart = value
                    }
                }
                LabeledField {
                    id: memory
                    width: (parent.width - 370 - 32) / 2
                    title: "Mémoire maximale"
                    placeholder: "512m, ou rien"
                    onAccepted: root.submit()
                }
                LabeledField {
                    id: cpus
                    width: (parent.width - 370 - 32) / 2
                    title: "Cœurs maximum"
                    placeholder: "1.5, ou rien"
                    onAccepted: root.submit()
                }
            }
            Column {
                width: parent.width
                spacing: 7

                Text {
                    text: "Réseau"
                    color: Theme.mutedColor
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.smallFontSize
                }
                Flow {
                    width: parent.width
                    spacing: 6

                    Repeater {
                        // Un réseau partagé avec un autre conteneur n'est pas dans la liste de Docker
                        model: Docker.networks.map(n => n.name).concat(root.network.startsWith("container:") ? [root.network] : [])

                        Chip {
                            required property string modelData
                            text: modelData.startsWith("container:") ? "celui d’un autre conteneur" : modelData
                            selected: root.network === modelData || modelData === "bridge" && (root.network === "" || root.network === "default")
                            onClicked: root.network = modelData
                        }
                    }
                }
            }
        }
    }
    ScrollMark {
        x: parent.width - 3
        offset: flick.y
        page: flick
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
            text: root.problem !== "" && (root.existing || image.text !== "") ? root.problem
                : Docker.message !== "" ? Docker.message
                : !root.existing ? "" : !root.changed ? "Rien n’est encore modifié"
                : root.live ? "S’applique tout de suite, sans interruption"
                : "Le conteneur sera recréé avec ces réglages ; ses volumes sont gardés, le reste non"
            color: Docker.message !== "" && Docker.failed || root.problem !== "" ? Theme.vermilion : root.existing && root.changed && !root.live ? Theme.gold : Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: 12
        }
        Row {
            id: buttons
            anchors.right: parent.right
            spacing: 8

            ActionButton {
                text: "Annuler"
                onClicked: Docker.back()
            }
            ActionButton {
                text: root.busy ? Docker.busy[root.key] : root.existing ? "Appliquer" : "Lancer"
                primary: true
                enabled: root.problem === "" && !root.busy && (!root.existing || root.changed)
                onClicked: root.submit()
            }
        }
    }
}
