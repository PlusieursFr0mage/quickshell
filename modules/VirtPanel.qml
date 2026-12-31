import QtQuick
import qs.components
import qs.config
import qs.services

// Panneau des machines virtuelles : la liste à gauche, dans la taille normale ; les formulaires
// prennent tout le panneau élargi
Item {
    id: root
    property real listWidth: 440
    readonly property bool listing: Virt.view === ""
    // Ce qui empêche d'aller plus loin : [kanji, titre, explication, bouton]
    readonly property var obstacle: ({
            missing: ["無", "libvirt n’est pas installé", "Il faut le groupe « virtualization » de Fedora : libvirt, QEMU, virt-install et virt-viewer.", "Installer"],
            stopped: ["眠", "libvirt est arrêté", "Il démarrera ensuite tout seul, à la demande.\n\n" + Virt.serverError, "Démarrer"],
            denied: ["禁", "Ton compte n’a pas accès à libvirt", "Il faut rejoindre le groupe « libvirt ». Ce groupe donne de larges pouvoirs sur l’ordinateur. Si rien ne change ensuite, ferme ta session et rouvre-la.", "Donner l’accès"]
        })[Virt.problem] || null

    // Garde le clavier d'une page à l'autre
    Component.onCompleted: forceActiveFocus()
    Connections {
        target: Virt
        function onViewChanged() {
            root.forceActiveFocus()
        }
    }

    // Échap revient à la liste, puis ferme le panneau
    Keys.onEscapePressed: {
        if (listing)
            DockPanel.name = ""
        else
            Virt.back()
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
            text: "仮"
            tone: Virt.usable && Virt.runningCount > 0 ? Theme.vermilion : Theme.mutedColor
            font.pixelSize: 40
            font.weight: Irezumi.brushWeight
        }
        Column {
            anchors.left: seal.right
            anchors.leftMargin: 12
            anchors.verticalCenter: seal.verticalCenter
            spacing: 3

            Text {
                text: "Machines virtuelles"
                color: Theme.textColor
                font.family: Irezumi.titleFont
                font.pixelSize: 17
                font.weight: Font.Bold
            }
            Text {
                text: !Virt.usable ? "libvirt" : Virt.runningCount + (Virt.runningCount > 1 ? " allumées sur " : " allumée sur ") + Virt.machines.length
                color: Theme.mutedColor
                font.family: Theme.monoFont
                font.pixelSize: Theme.smallFontSize
            }
        }
        ActionButton {
            anchors.right: parent.right
            anchors.rightMargin: 18
            anchors.verticalCenter: seal.verticalCenter
            visible: Virt.usable
            text: "Nouvelle"
            primary: true
            onClicked: Virt.show("new", null)
        }

        Row {
            id: tabs
            x: 16
            anchors.top: seal.bottom
            anchors.topMargin: 6
            spacing: 6
            visible: Virt.usable

            Repeater {
                model: ["Machines", "Disques", "Réseaux"]

                Chip {
                    required property string modelData
                    required property int index
                    text: modelData
                    selected: Virt.page === index
                    onClicked: Virt.page = index
                }
            }
        }

        Loader {
            id: content
            x: 8
            anchors.top: tabs.bottom
            anchors.topMargin: 12
            anchors.bottom: status.top
            anchors.bottomMargin: 8
            width: parent.width - x - 12
            visible: Virt.usable
            sourceComponent: [machines, disks, networks][Virt.page]
            onLoaded: appear.restart()

            NumberAnimation on opacity {
                id: appear
                from: 0
                to: 1
                duration: 220
                easing.type: Easing.OutCubic
            }
        }
        Component { id: machines; VirtMachines {} }
        Component { id: disks; VirtDisks {} }
        Component { id: networks; VirtNetworks {} }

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
                onClicked: Virt.fix()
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
            text: Virt.message !== "" ? Virt.message : Virt.usable ? Virt.version : " "
            color: Virt.message !== "" && Virt.failed ? Theme.vermilion : Theme.mutedColor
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
        readonly property string wanted: Virt.view === "edit" ? "Modifier " + Virt.target.name : Virt.view === "new" ? "Nouvelle machine"
            : Virt.view === "nics" ? "Réseau de " + Virt.target.name : Virt.view === "net" ? "Réseau virtuel " + Virt.target.name
            : Virt.view === "storage" ? "Disques et dossiers de " + Virt.target.name
            : Virt.view === "volume" ? ({ create: "Nouveau disque", copy: "Copier ou convertir ", import: "Importer un disque", export: "Exporter " })[Virt.target.mode] + (Virt.target.disk && Virt.target.mode !== "create" ? Virt.target.disk.name : "") : ""
        onWantedChanged: if (wanted !== "") title = wanted

        Text {
            id: largeSeal
            x: 16
            y: 12
            text: Virt.view === "edit" ? "調" : Virt.view === "new" ? "新" : Virt.view === "storage" || Virt.view === "volume" ? "庫" : "網"
            color: Theme.vermilion
            font.family: Irezumi.brushFont
            font.pixelSize: 36
            font.weight: Irezumi.brushWeight
        }
        Text {
            anchors.left: largeSeal.right
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 18
            anchors.verticalCenter: largeSeal.verticalCenter
            elide: Text.ElideRight
            text: large.title
            color: Theme.textColor
            font.family: Irezumi.titleFont
            font.pixelSize: 17
            font.weight: Font.Bold
        }
        Item {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: largeSeal.bottom
            anchors.bottom: parent.bottom
            anchors.margins: 18
            anchors.topMargin: 8
            anchors.bottomMargin: 14

            VirtNew {
                anchors.fill: parent
                visible: Virt.view === "new"
                enabled: visible     // une page cachée ne garde pas le clavier
            }
            VirtEdit {
                anchors.fill: parent
                visible: Virt.view === "edit"
                enabled: visible     // une page cachée ne garde pas le clavier
            }
            VirtNics {
                anchors.fill: parent
                visible: Virt.view === "nics"
                enabled: visible     // une page cachée ne garde pas le clavier
            }
            VirtStorage {
                anchors.fill: parent
                visible: Virt.view === "storage"
                enabled: visible     // une page cachée ne garde pas le clavier
            }
            VirtVolume {
                anchors.fill: parent
                visible: Virt.view === "volume"
                enabled: visible     // une page cachée ne garde pas le clavier
            }
            VirtNetwork {
                anchors.fill: parent
                visible: Virt.view === "net"
                enabled: visible     // une page cachée ne garde pas le clavier
            }
        }
    }
}
