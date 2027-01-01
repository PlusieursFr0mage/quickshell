import QtQuick
import Quickshell.Services.Pipewire
import qs.components
import qs.config
import qs.services

// Élément sélectionné : choix de la sortie pour une application, équilibre et défaut pour un appareil
Item {
    id: root
    readonly property var node: Mixer.selected
    readonly property bool stream: node !== null && node.isStream
    readonly property bool main: Mixer.isMain(node)

    Rectangle {
        width: 1
        height: parent.height
        x: -20
        color: Theme.line
    }

    Column {
        anchors.centerIn: parent
        visible: root.node === null
        spacing: 12

        DotText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Son"
            color: Theme.line
            dot: 3
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Mixer.page === 0 ? "Choisis une application" : Mixer.page === 1 ? "Choisis une sortie" : "Choisis une entrée"
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: 12
        }
    }

    Column {
        id: head
        width: parent.width
        visible: root.node !== null
        spacing: 12

        Box {
            width: parent.width
            height: 118
            color: Theme.ink
            border.width: 1
            border.color: root.main ? Theme.vermilion : Theme.line

            NodeSeal {
                anchors.centerIn: parent
                width: 76
                height: 76
                node: root.node
                color: "transparent"
                border.width: 0
                visible: icon !== ""
            }
            Sign {
                anchors.centerIn: parent
                visible: Mixer.iconOf(root.node) === ""
                text: Mixer.signOf(root.node)
                color: root.main ? Theme.vermilion : Theme.mutedColor
                font.pixelSize: 58
            }
        }

        Text {
            width: parent.width
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
            text: Mixer.nameOf(root.node)
            color: Theme.textColor
            font.family: Theme.fontFamily
            font.pixelSize: 16
            font.weight: Font.Bold
        }
        Text {
            width: parent.width
            visible: root.stream && text !== ""
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
            text: Mixer.mediaOf(root.node)
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: 12
        }
    }

    // ── Application : où va le son, ou d'où il vient ──
    Flickable {
        visible: root.stream
        anchors.top: head.bottom
        anchors.topMargin: 14
        anchors.bottom: parent.bottom
        width: parent.width
        contentHeight: routes.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: routes
            width: parent.width
            spacing: 2

            readonly property var target: Mixer.targetOf(root.node)

            SectionLabel {
                text: root.node && root.node.isSink ? "Sortie" : "Entrée"
            }
            RouteOption {
                width: parent.width
                text: "Par défaut"
                detail: root.stream ? Mixer.nameOf(root.node.isSink ? Mixer.sink : Mixer.source) : ""
                selected: routes.target === null
                onClicked: Mixer.route(root.node, null)
            }
            Repeater {
                model: !root.stream ? [] : root.node.isSink ? Mixer.sinks : Mixer.sources

                RouteOption {
                    required property var modelData
                    width: routes.width
                    text: Mixer.nameOf(modelData)
                    selected: routes.target === modelData
                    onClicked: Mixer.route(root.node, modelData)
                }
            }
        }
    }

    // ── Appareil : équilibre et renseignements ──
    Column {
        visible: root.node !== null && !root.stream
        anchors.top: head.bottom
        anchors.topMargin: 14
        width: parent.width
        spacing: 12

        Column {
            width: parent.width
            visible: Mixer.isStereo(root.node)
            spacing: 2

            Item {
                width: parent.width
                height: 18

                Text {
                    text: "Gauche"
                    color: Theme.mutedColor
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.smallFontSize
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: {
                        const b = Math.round(Mixer.balanceOf(root.node) * 100)
                        return b === 0 ? "Centré" : (b < 0 ? "G " : "D ") + Math.abs(b) + " %"
                    }
                    color: Theme.textColor
                    font.family: Theme.monoFont
                    font.pixelSize: Theme.smallFontSize
                }
                Text {
                    anchors.right: parent.right
                    text: "Droite"
                    color: Theme.mutedColor
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.smallFontSize
                }
            }
            BalanceSlider {
                width: parent.width
                value: Mixer.balanceOf(root.node)
                onMoved: value => Mixer.setBalance(root.node, value)
            }
        }

        Column {
            width: parent.width
            spacing: 1

            InfoRow { width: parent.width; title: "Type"; value: root.node ? Mixer.busOf(root.node) : "" }
            InfoRow {
                width: parent.width
                title: "Canaux"
                value: {
                    const n = root.node && root.node.audio ? root.node.audio.volumes.length : 0
                    return n === 0 ? "" : n === 1 ? "Mono" : n === 2 ? "Stéréo" : String(n)
                }
            }
            InfoRow {
                width: parent.width
                title: "Utilisée par"
                value: root.node && !root.stream ? [...new Set(Mixer.usersOf(root.node).map(s => Mixer.nameOf(s)))].join(", ") || "Personne" : ""
            }
        }
    }

    ActionButton {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 38
        visible: root.node !== null && !root.stream
        primary: !root.main
        enabled: !root.main
        text: root.main ? "Déjà par défaut" : "Utiliser par défaut"
        onClicked: Mixer.useDefault(root.node)
    }
}
