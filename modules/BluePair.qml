import QtQuick
import qs.components
import qs.config
import qs.services

// Code d'appairage à comparer, à saisir ou à taper sur l'autre appareil
Box {
    id: root
    readonly property string kind: Agent.kind
    readonly property bool entry: kind === "pin" || kind === "passkey"
    readonly property string who: Devices.joining ? Devices.joining.name : "Un appareil"

    visible: Agent.asking
    color: Qt.alpha(Theme.ink, 0.86)

    onKindChanged: {
        field.text = ""
        Qt.callLater(takeFocus)     // une fois la fenêtre visible
    }

    function takeFocus() {
        if (entry)
            field.input.forceActiveFocus()
        else if (kind !== "")
            forceActiveFocus()
    }

    function refuse() {
        if (entry || kind === "show")
            Devices.cancelJoin()
        else
            Agent.answer("no")
    }
    function accept() {
        if (entry) {
            if (field.text.trim() !== "")
                Agent.answer(field.text.trim())
        } else if (kind !== "show") {
            Agent.answer("yes")
        }
    }

    Keys.onReturnPressed: accept()
    Keys.onEnterPressed: accept()
    Keys.onEscapePressed: refuse()

    // Rien ne se clique derrière
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
    }

    Box {
        anchors.centerIn: parent
        width: 420
        height: content.height + 56
        color: Theme.lacquer
        border.width: 1
        border.color: Theme.vermilion

        Column {
            id: content
            anchors.centerIn: parent
            width: parent.width - 60
            spacing: 14

            Sign {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.entry ? "key" : root.kind === "show" ? "keyboard" : "link"
                color: Theme.vermilion
                font.pixelSize: 40
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: root.who
                color: Theme.textColor
                font.family: Theme.fontFamily
                font.pixelSize: 17
                font.weight: Font.Bold
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: ({
                        confirm: "Le même code s’affiche-t-il sur l’appareil ?",
                        accept: "Veux-tu l’appairer avec cet ordinateur ?",
                        service: "Autoriser cet appareil à se connecter ?",
                        pin: "Entre son code PIN, souvent 0000 ou 1234.",
                        passkey: "Entre le code à six chiffres affiché par l’appareil.",
                        show: "Tape ce code sur l’appareil, puis Entrée."
                    })[root.kind] || ""
                color: Theme.mutedColor
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
            }

            // Code affiché, un chiffre par case
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: Agent.code !== ""
                spacing: 6

                Repeater {
                    model: Agent.code.split("")

                    Box {
                        id: digit
                        required property string modelData
                        required property int index
                        readonly property bool done: index < Agent.typed
                        width: 40
                        height: 50
                        color: done ? Theme.vermilion : Theme.ink
                        border.width: 1
                        border.color: done ? Theme.vermilion : Theme.line

                        Text {
                            anchors.centerIn: parent
                            text: digit.modelData
                            color: digit.done ? Theme.accentText : Theme.textColor
                            font.family: Theme.monoFont
                            font.pixelSize: 24
                            font.weight: Font.Bold
                        }
                    }
                }
            }

            Field {
                id: field
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.entry
                width: 220
                height: 46
                input.horizontalAlignment: TextInput.AlignHCenter
                input.font.family: Theme.monoFont
                input.font.pixelSize: 20
                input.maximumLength: root.kind === "passkey" ? 6 : 16
                input.inputMethodHints: root.kind === "passkey" ? Qt.ImhDigitsOnly : Qt.ImhNone
                onAccepted: root.accept()
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 10
                topPadding: 6

                ActionButton {
                    width: 130
                    height: 38
                    text: root.entry || root.kind === "show" ? "Annuler" : "Non"
                    onClicked: root.refuse()
                }
                ActionButton {
                    width: 130
                    height: 38
                    visible: root.kind !== "show"
                    primary: true
                    text: root.entry ? "Valider" : "Oui"
                    onClicked: root.accept()
                }
            }
        }
    }
}
