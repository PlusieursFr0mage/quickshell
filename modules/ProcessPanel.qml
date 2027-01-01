import QtQuick
import qs.components
import qs.config
import qs.services

// Moniteur complet façon htop : tri et options à gauche ; jauges, tableau et actions à droite
Item {
    id: root
    readonly property var sorts: [["cpu", "Processeur", "cpu"], ["res", "Mémoire", "layers"], ["time", "Temps", "clock"], ["pid", "Numéro", "tag"], ["command", "Nom", "edit"]]
    property string asking: ""          // "end" ou "force" : attend un second clic

    // Le clavier va toujours au filtre ; les autres touches pilotent le tableau
    onActiveFocusChanged: if (activeFocus && !field.input.activeFocus) field.input.forceActiveFocus()

    function finish(force) {
        const what = force ? "force" : "end"
        if (Processes.current === null)
            return
        if (asking !== what) {
            asking = what
            forget.restart()
            return
        }
        asking = ""
        Processes.finish(Processes.current, force)
    }
    Connections {
        target: Processes
        function onSelectedChanged() {
            root.asking = ""
        }
    }
    Timer {
        id: forget
        interval: 3000
        onTriggered: root.asking = ""
    }

    Keys.onPressed: event => {
        event.accepted = true
        switch (event.key) {
        case Qt.Key_Down:
            Processes.move(1)
            break
        case Qt.Key_Up:
            Processes.move(-1)
            break
        case Qt.Key_PageDown:
            Processes.move(15)
            break
        case Qt.Key_PageUp:
            Processes.move(-15)
            break
        case Qt.Key_F5:
            Processes.tree = !Processes.tree
            break
        case Qt.Key_F6:
        case Qt.Key_Tab: {
            const i = root.sorts.findIndex(s => s[0] === Processes.sort)
            Processes.reversed = false
            Processes.sort = root.sorts[(i + 1) % root.sorts.length][0]
            break
        }
        case Qt.Key_F7:
            Processes.renice(Processes.current, -1)
            break
        case Qt.Key_F8:
            Processes.renice(Processes.current, 1)
            break
        case Qt.Key_F9:
            root.finish(false)
            break
        case Qt.Key_Escape:
            // Vide d'abord le filtre, puis ferme
            if (field.text !== "")
                field.text = ""
            else
                event.accepted = false
            break
        default:
            event.accepted = false
        }
    }
    MouseArea {
        anchors.fill: parent
        onClicked: field.input.forceActiveFocus()
    }

    // ── Tri et options ──
    Column {
        id: nav
        x: 14
        y: 24
        width: 190
        spacing: 4

        DotText {
            x: 14
            text: "Processus"
            dot: 2.3
            gap: 0.7
        }
        Item {
            width: 1
            height: 12
        }
        Label {
            x: 14
            bottomPadding: 4
            text: "TRIER PAR"
            font.pixelSize: 11
            color: Theme.mutedColor
        }
        Repeater {
            model: root.sorts

            NavItem {
                required property var modelData
                width: nav.width
                height: 38
                sign: modelData[2]
                text: modelData[1]
                current: Processes.sort === modelData[0]
                onClicked: Processes.sortBy(modelData[0])
            }
        }
        Item {
            width: 1
            height: 10
        }
        Repeater {
            model: [["En arbre", "tree"], ["Seulement les miens", "mine"]]

            Item {
                id: option
                required property var modelData
                width: nav.width
                height: 30

                Text {
                    x: 14
                    anchors.verticalCenter: parent.verticalCenter
                    text: option.modelData[0]
                    color: Theme.textColor
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                }
                Toggle {
                    anchors.right: parent.right
                    anchors.rightMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    on: Processes[option.modelData[1]]
                    onClicked: Processes[option.modelData[1]] = !Processes[option.modelData[1]]
                }
            }
        }
    }
    Column {
        x: 28
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        spacing: 4

        Text {
            text: "Allumé depuis"
            color: Theme.textColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            font.weight: Font.DemiBold
        }
        Text {
            text: Processes.since(Processes.uptime)
            color: Theme.mutedColor
            font.family: Theme.monoFont
            font.pixelSize: Theme.smallFontSize
        }
    }

    // ── Feuille ──
    Box {
        anchors.left: nav.right
        anchors.leftMargin: 14
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.margins: 8
        color: Theme.lacquer
        border.width: 1
        border.color: Theme.line

        MachineMeters {
            id: meters
            x: 20
            y: 18
            width: parent.width - 40 - facts.width - 32
        }
        Column {
            id: facts
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 18
            width: 190
            spacing: 5

            Repeater {
                model: [["Tâches", String(Processes.tasks)], ["Fils", String(Processes.threads)], ["Actives", String(Processes.running)],
                    ["Charge 1 min", Processes.load[0].toFixed(2)], ["Charge 5 min", Processes.load[1].toFixed(2)], ["Charge 15 min", Processes.load[2].toFixed(2)]]

                Item {
                    id: fact
                    required property var modelData
                    width: facts.width
                    height: 15

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: fact.modelData[0]
                        color: Theme.mutedColor
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                    }
                    Text {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: fact.modelData[1]
                        color: Theme.textColor
                        font.family: Viseur.labelFont
                        font.pixelSize: 13
                    }
                }
            }
        }

        ProcessTable {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 13
            anchors.rightMargin: 13
            anchors.top: parent.top
            anchors.topMargin: 18 + Math.max(meters.height, facts.height) + 14
            anchors.bottom: status.top
            anchors.bottomMargin: 8
        }

        // Commande complète du processus choisi, ou résultat d'une action
        Text {
            id: status
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            anchors.bottom: tools.top
            anchors.bottomMargin: 8
            height: 16
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: Processes.message !== "" ? Processes.message : Processes.current ? "$ " + Processes.current.command : "Choisis un processus pour agir dessus"
            color: Processes.message !== "" && !Processes.failed ? Theme.textColor : Processes.current || Processes.failed ? Theme.vermilion : Theme.mutedColor
            font.family: Viseur.labelFont
            font.pixelSize: 13
        }
        Row {
            id: tools
            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 16
            spacing: 8

            ActionButton {
                enabled: Processes.current !== null
                text: "Priorité −"
                onClicked: Processes.renice(Processes.current, 1)
            }
            ActionButton {
                enabled: Processes.current !== null
                text: "Priorité +"
                onClicked: Processes.renice(Processes.current, -1)
            }
            ActionButton {
                enabled: Processes.current !== null
                text: root.asking === "force" ? "Confirmer ?" : "Forcer l’arrêt"
                primary: root.asking === "force"
                onClicked: root.finish(true)
            }
            ActionButton {
                enabled: Processes.current !== null
                text: root.asking === "end" ? "Confirmer ?" : "Terminer"
                primary: true
                onClicked: root.finish(false)
            }
        }
        Field {
            id: field
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.verticalCenter: tools.verticalCenter
            width: Math.min(260, parent.width - tools.width - 60)
            height: 34
            onTextChanged: Processes.filter = text

            Text {
                x: 12
                anchors.verticalCenter: parent.verticalCenter
                visible: field.text === ""
                text: "Tape pour filtrer"
                color: Theme.mutedColor
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
            }
            Connections {
                target: Processes
                function onFilterChanged() {
                    if (field.text !== Processes.filter)
                        field.text = Processes.filter
                }
            }
        }
    }
}
