import QtQuick
import qs.components
import qs.config
import qs.services

// Panneau du son : navigation à gauche, tranches au centre, réglages à droite
Item {
    id: root

    Keys.onPressed: event => {
        event.accepted = true
        switch (event.key) {
        case Qt.Key_Tab:
            Mixer.page = (Mixer.page + 1) % 3
            break
        case Qt.Key_Down:
            Mixer.select(1)
            break
        case Qt.Key_Up:
            Mixer.select(-1)
            break
        case Qt.Key_Right:
            Mixer.step(Mixer.selected, 0.05)
            break
        case Qt.Key_Left:
            Mixer.step(Mixer.selected, -0.05)
            break
        case Qt.Key_M:
            Mixer.toggleMute(Mixer.selected)
            break
        case Qt.Key_Return:
        case Qt.Key_Enter:
            Mixer.useDefault(Mixer.selected)
            break
        default:
            event.accepted = false
        }
    }
    // Un clic à côté d'un champ rend le clavier au panneau
    MouseArea {
        anchors.fill: parent
        onClicked: root.forceActiveFocus()
    }

    // ── Navigation ──
    Column {
        id: nav
        x: 14
        y: 24
        width: 206
        spacing: 4

        DotText {
            x: 14
            text: "Son"
            dot: 3
        }
        Item {
            width: 1
            height: 18
        }

        Repeater {
            model: [["note", "Applications"], ["speaker", "Sorties"], ["mic", "Entrées"]]

            NavItem {
                required property var modelData
                required property int index
                width: nav.width
                sign: modelData[0]
                text: modelData[1]
                detail: String([Mixer.players.length + Mixer.recorders.length, Mixer.sinks.length, Mixer.sources.length][index])
                current: Mixer.page === index
                onClicked: Mixer.page = index
            }
        }
    }

    // ── Son général : sortie par défaut ──
    Item {
        x: 28
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        width: nav.width - 28
        height: 34
        visible: Mixer.sink !== null && Mixer.sink.audio !== null

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Text {
                text: "Son"
                color: Theme.textColor
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                font.weight: Font.DemiBold
            }
            Text {
                width: nav.width - 80
                elide: Text.ElideRight
                text: Mixer.sink && Mixer.sink.audio && Mixer.sink.audio.muted ? "Coupé" : Mixer.nameOf(Mixer.sink)
                color: Theme.mutedColor
                font.family: Theme.fontFamily
                font.pixelSize: Theme.smallFontSize
            }
        }
        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            on: Mixer.sink !== null && Mixer.sink.audio !== null && !Mixer.sink.audio.muted
            onClicked: Mixer.toggleMute(Mixer.sink)
        }
    }

    // ── Page, sur la feuille laquée ──
    Box {
        id: sheet
        anchors.left: nav.right
        anchors.leftMargin: 14
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.margins: 8
        color: Theme.lacquer
        border.width: 1
        border.color: Theme.line

        Text {
            id: title
            x: 26
            y: 22
            text: ["Applications", "Sorties", "Entrées"][Mixer.page]
            color: Theme.textColor
            font.family: Viseur.titleFont
            font.pixelSize: 22
            font.weight: Font.Medium
        }

        Chip {
            anchors.right: content.right
            anchors.verticalCenter: title.verticalCenter
            visible: Mixer.ready
            text: "Au-delà de 100 %"
            selected: Mixer.boost
            onClicked: Mixer.toggleBoost()
        }

        Item {
            id: content
            visible: Mixer.ready
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.right: detail.visible ? detail.left : parent.right
            anchors.rightMargin: detail.visible ? 36 : 26
            anchors.top: title.bottom
            anchors.topMargin: 18
            anchors.bottom: status.top
            anchors.bottomMargin: 10

            SoundPage {
                anchors.fill: parent
                visible: Mixer.page === 0

                SoundList {
                    width: parent.width
                    title: "Lecture"
                    nodes: Mixer.players
                    metering: Mixer.open && Mixer.page === 0
                }
                SoundList {
                    width: parent.width
                    title: "Enregistrement"
                    nodes: Mixer.recorders
                    metering: Mixer.open && Mixer.page === 0
                }
            }
            SoundPage {
                anchors.fill: parent
                visible: Mixer.page === 1

                SoundList {
                    width: parent.width
                    nodes: Mixer.sinks
                    metering: Mixer.open && Mixer.page === 1
                }
            }
            SoundPage {
                anchors.fill: parent
                visible: Mixer.page === 2

                SoundList {
                    width: parent.width
                    nodes: Mixer.sources
                    metering: Mixer.open && Mixer.page === 2
                }
            }

            Empty {
                anchors.centerIn: parent
                visible: Mixer.list.length === 0
                sign: "mute"
                title: ["Aucune application n’utilise le son", "Aucune sortie audio", "Aucune entrée audio"][Mixer.page]
                detail: ["Lance une vidéo ou de la musique : elle apparaîtra ici.",
                    "Branche ou connecte des enceintes ou un casque.",
                    "Branche ou connecte un micro."][Mixer.page]
            }
        }

        SoundDetail {
            id: detail
            visible: Mixer.ready
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.margins: 22
            width: 236
        }

        Empty {
            anchors.centerIn: parent
            visible: !Mixer.ready && patience.done
            sign: "empty"
            title: "PipeWire ne répond pas"
            detail: "Dans un terminal : systemctl --user restart pipewire wireplumber"
        }
        // Laisse le temps de se connecter avant d'afficher une erreur
        Timer {
            id: patience
            property bool done: false
            running: true
            interval: 1500
            onTriggered: done = true
        }

        Text {
            id: status
            anchors.left: parent.left
            anchors.leftMargin: 26
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 18
            anchors.right: content.right
            elide: Text.ElideRight
            text: Mixer.message !== "" ? Mixer.message : "⇥ page   ↑↓ choisir   ←→ volume   M muet   ⎋ fermer"
            color: Mixer.failed && Mixer.message !== "" ? Theme.vermilion : Theme.mutedColor
            font.family: Mixer.message !== "" ? Theme.fontFamily : Theme.monoFont
            font.pixelSize: Theme.smallFontSize
        }

    }
}
