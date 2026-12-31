import QtQuick
import qs.components
import qs.config
import qs.services

// Panneau Docker : la liste à gauche, dans la taille normale ; journaux, formulaire et fichier
// compose prennent tout le panneau élargi
Item {
    id: root
    property real listWidth: 440
    readonly property bool listing: Docker.view === ""
    // Ce qui empêche d'aller plus loin : [kanji, titre, explication, bouton]
    readonly property var obstacle: ({
            missing: ["無", "Docker n’est pas installé", "Dans un terminal : sudo dnf install moby-engine docker-cli docker-compose", ""],
            stopped: ["眠", "Docker est arrêté", "Il démarrera ensuite avec l’ordinateur.\n\n" + Docker.serverError, "Démarrer"],
            denied: ["禁", "Ton compte n’a pas accès à Docker", "Il faut rejoindre le groupe « docker », puis fermer ta session et la rouvrir. Ce groupe donne les mêmes pouvoirs que root.", "Donner l’accès"]
        })[Docker.problem] || null

    // Garde le clavier d'une page à l'autre
    Component.onCompleted: forceActiveFocus()
    Connections {
        target: Docker
        function onViewChanged() {
            root.forceActiveFocus()
        }
    }

    // Échap revient à la liste, puis ferme le panneau
    Keys.onEscapePressed: {
        if (listing)
            DockPanel.name = ""
        else
            Docker.back()
    }

    // ── Liste ──
    Item {
        id: main
        width: root.listWidth
        height: parent.height
        enabled: root.listing
        opacity: root.listing ? 1 : 0
        visible: opacity > 0
        // L'une s'efface d'abord, l'autre apparaît ensuite
        Behavior on opacity {
            SequentialAnimation {
                PauseAnimation { duration: root.listing ? 160 : 0 }
                NumberAnimation { duration: root.listing ? 320 : 130; easing.type: Easing.OutCubic }
            }
        }

        DecodeText {
            id: seal
            x: 16
            y: 9
            text: "港"
            tone: Docker.usable && Docker.runningCount > 0 ? Theme.vermilion : Theme.mutedColor
            font.pixelSize: 40
            font.weight: Irezumi.brushWeight
        }
        Column {
            anchors.left: seal.right
            anchors.leftMargin: 12
            anchors.verticalCenter: seal.verticalCenter
            spacing: 3

            Text {
                text: "Docker"
                color: Theme.textColor
                font.family: Irezumi.titleFont
                font.pixelSize: 17
                font.weight: Font.Bold
            }
            Text {
                text: !Docker.usable ? "Conteneurs" : Docker.runningCount + (Docker.runningCount > 1 ? " actifs sur " : " actif sur ") + Docker.containers.length
                color: Theme.mutedColor
                font.family: Theme.monoFont
                font.pixelSize: Theme.smallFontSize
            }
        }
        ActionButton {
            anchors.right: parent.right
            anchors.rightMargin: 18
            anchors.verticalCenter: seal.verticalCenter
            visible: Docker.usable
            text: "Nouveau"
            primary: true
            onClicked: Docker.show("edit", null)
        }

        Row {
            id: tabs
            x: 16
            anchors.top: seal.bottom
            anchors.topMargin: 6
            spacing: 6
            visible: Docker.usable

            Repeater {
                model: ["Conteneurs", "Ports", "Images", "Volumes", "Ménage"]

                Chip {
                    required property string modelData
                    required property int index
                    text: modelData
                    selected: Docker.page === index
                    onClicked: Docker.page = index
                }
            }
        }

        Loader {
            id: content
            x: Docker.page === 4 ? 18 : 8
            anchors.top: tabs.bottom
            anchors.topMargin: 12
            anchors.bottom: status.top
            anchors.bottomMargin: 8
            width: parent.width - x - (Docker.page === 4 ? 20 : 12)
            visible: Docker.usable
            sourceComponent: [containers, ports, images, volumes, clean][Docker.page]
            onLoaded: appear.restart()

            NumberAnimation on opacity {
                id: appear
                from: 0
                to: 1
                duration: 220
                easing.type: Easing.OutCubic
            }
        }
        Component { id: containers; DockerContainers {} }
        Component { id: ports; DockerPorts {} }
        Component { id: images; DockerImages {} }
        Component { id: volumes; DockerVolumes {} }
        Component { id: clean; DockerClean {} }

        // Rien à afficher pour l'instant
        Column {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 20
            visible: root.obstacle !== null
            spacing: 10

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.obstacle ? root.obstacle[0] : ""
                color: Theme.line
                font.family: Irezumi.brushFont
                font.pixelSize: 84
                font.weight: Irezumi.brushWeight
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.obstacle ? root.obstacle[1] : ""
                color: Theme.textColor
                font.family: Theme.fontFamily
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 330
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: root.obstacle ? root.obstacle[2] : ""
                color: Theme.mutedColor
                font.family: Theme.fontFamily
                font.pixelSize: 12
            }
            ActionButton {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.obstacle !== null && root.obstacle[3] !== ""
                text: root.obstacle ? root.obstacle[3] : ""
                primary: true
                onClicked: Docker.fix()
            }
        }

        Text {
            id: status
            x: 18
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 10
            width: parent.width - 36
            wrapMode: Text.WordWrap
            maximumLineCount: 3
            elide: Text.ElideRight
            text: Docker.message !== "" ? Docker.message : Docker.usable ? "Docker " + Docker.version : " "
            color: Docker.message !== "" && Docker.failed ? Theme.vermilion : Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.smallFontSize
        }
    }

    // ── Grandes pages ──
    Item {
        id: large
        anchors.fill: parent
        enabled: !root.listing
        opacity: root.listing ? 0 : 1
        visible: opacity > 0
        // L'une s'efface d'abord, l'autre apparaît ensuite
        Behavior on opacity {
            SequentialAnimation {
                PauseAnimation { duration: !root.listing ? 160 : 0 }
                NumberAnimation { duration: !root.listing ? 320 : 130; easing.type: Easing.OutCubic }
            }
        }

        // Garde le titre pendant que la page s'efface
        property string title: ""
        readonly property string wanted: Docker.view === "logs" ? "Journaux de " + Docker.target.name
            : Docker.view === "compose" ? "Projet " + Docker.target.name
            : Docker.view === "edit" ? (Docker.target && Docker.target.raw ? "Modifier " + Docker.target.name : "Nouveau conteneur") : ""
        onWantedChanged: if (wanted !== "") title = wanted

        Text {
            id: largeSeal
            x: 16
            y: 12
            text: Docker.view === "logs" ? "録" : Docker.view === "compose" ? "組" : "箱"
            color: Theme.vermilion
            font.family: Irezumi.brushFont
            font.pixelSize: 36
            font.weight: Irezumi.brushWeight
        }
        Text {
            anchors.left: largeSeal.right
            anchors.leftMargin: 12
            anchors.right: back.left
            anchors.rightMargin: 12
            anchors.verticalCenter: largeSeal.verticalCenter
            elide: Text.ElideRight
            text: large.title
            color: Theme.textColor
            font.family: Irezumi.titleFont
            font.pixelSize: 17
            font.weight: Font.Bold
        }
        ActionButton {
            id: back
            anchors.right: parent.right
            anchors.rightMargin: 18
            anchors.verticalCenter: largeSeal.verticalCenter
            visible: Docker.view === "logs"
            text: "Retour"
            onClicked: Docker.back()
        }

        Item {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: largeSeal.bottom
            anchors.bottom: parent.bottom
            anchors.margins: 18
            anchors.topMargin: 8
            anchors.bottomMargin: 14

            DockerLogs {
                anchors.fill: parent
                visible: Docker.view === "logs"
            }
            DockerEdit {
                anchors.fill: parent
                visible: Docker.view === "edit"
            }
            DockerCompose {
                anchors.fill: parent
                visible: Docker.view === "compose"
            }
        }
    }
}
