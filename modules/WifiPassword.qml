import QtQuick
import qs.components
import qs.config
import qs.services

// Mot de passe d'un réseau, ou nom et mot de passe d'un réseau masqué
Box {
    id: root
    readonly property var prompt: Wifi.prompt
    readonly property bool hiddenNetwork: prompt !== null && prompt.ssid === ""
    readonly property int length: password.text.length
    // WPA : 8 à 63 caractères, ou une clé de 64 chiffres hexadécimaux ; WPA3 accepte moins
    readonly property bool valid: (!hiddenNetwork || name.text !== "")
        && ((length >= 8 && length <= 64) || (hiddenNetwork && length === 0)
            || (prompt !== null && prompt.security === "sae" && length > 0))

    visible: prompt !== null
    color: Qt.alpha(Theme.ink, 0.86)

    onPromptChanged: {
        name.text = ""
        password.text = ""
        eye.selected = false
        Qt.callLater(takeFocus)     // une fois la fenêtre visible
    }

    function takeFocus() {
        if (prompt !== null)
            (hiddenNetwork ? name : password).input.forceActiveFocus()
    }
    function accept() {
        if (valid)
            Wifi.submit(name.text, password.text)
    }
    function close() {
        Wifi.prompt = null
    }

    Keys.onEscapePressed: close()
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Tab && hiddenNetwork)
            (name.input.activeFocus ? password : name).input.forceActiveFocus()
        event.accepted = true       // rien ne passe à la liste derrière
    }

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
                text: root.hiddenNetwork ? "hidden" : "key"
                color: Theme.vermilion
                font.pixelSize: 40
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: root.hiddenNetwork ? "Réseau masqué" : root.prompt ? root.prompt.ssid : ""
                color: Theme.textColor
                font.family: Theme.fontFamily
                font.pixelSize: 17
                font.weight: Font.Bold
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: root.hiddenNetwork ? "Laisse le mot de passe vide si le réseau est ouvert."
                    : root.prompt && root.prompt.retry ? "Mot de passe refusé. Vérifie-le et réessaie."
                    : "Entre le mot de passe du réseau."
                color: root.prompt && root.prompt.retry ? Theme.vermilion : Theme.mutedColor
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
            }

            Field {
                id: name
                width: parent.width
                height: 42
                visible: root.hiddenNetwork
                placeholder: "Nom du réseau"
                input.maximumLength: 32
                onAccepted: password.input.forceActiveFocus()
            }

            Item {
                width: parent.width
                height: 42

                Field {
                    id: password
                    anchors.left: parent.left
                    anchors.right: eye.left
                    anchors.rightMargin: 8
                    height: parent.height
                    placeholder: "Mot de passe"
                    input.echoMode: eye.selected ? TextInput.Normal : TextInput.Password
                    input.inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
                    input.maximumLength: 64
                    onAccepted: root.accept()
                }
                Chip {
                    id: eye
                    anchors.right: parent.right
                    height: parent.height
                    text: "Voir"
                    onClicked: selected = !selected
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 10
                topPadding: 6

                ActionButton {
                    width: 130
                    height: 38
                    text: "Annuler"
                    onClicked: root.close()
                }
                ActionButton {
                    width: 130
                    height: 38
                    primary: true
                    text: "Connecter"
                    enabled: root.valid
                    onClicked: root.accept()
                }
            }
        }
    }
}
