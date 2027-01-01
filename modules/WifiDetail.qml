import QtQuick
import qs.components
import qs.config
import qs.services

// Réseau sélectionné : signal, renseignements, réglages, oubli
Item {
    id: root
    readonly property var network: Wifi.selected
    readonly property string key: network ? network.key : ""
    readonly property bool known: network !== null && network.uuid !== ""
    readonly property bool linked: network !== null && network.active
    readonly property bool shown: known && Wifi.revealed.uuid === network.uuid
    property bool confirming: false     // « Oublier » demande une confirmation

    onKeyChanged: confirming = false

    Rectangle {
        width: 1
        height: parent.height
        x: -20
        color: Theme.line
    }

    Column {
        anchors.centerIn: parent
        visible: root.network === null
        spacing: 12

        DotText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Wi-Fi"
            color: Theme.line
            dot: 3
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Choisis un réseau"
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: 12
        }
    }

    Column {
        width: parent.width
        visible: root.network !== null
        spacing: 12

        Box {
            width: parent.width
            height: 118
            color: Theme.ink
            border.width: 1
            border.color: root.linked ? Theme.vermilion : Theme.line

            Sign {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: strength.visible ? -12 : 0
                text: Wifi.sign(root.network)
                color: root.linked ? Theme.vermilion : Theme.mutedColor
                font.pixelSize: 54
            }
            Signal {
                id: strength
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 11
                visible: root.network !== null && root.network.inRange
                level: root.network ? root.network.signal : 0
                percent: true
            }
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: root.network ? root.network.ssid : ""
            color: Theme.textColor
            font.family: Theme.fontFamily
            font.pixelSize: 16
            font.weight: Font.Bold
        }

        Column {
            width: parent.width
            spacing: 1

            InfoRow { width: parent.width; title: "Sécurité"; value: root.network ? root.network.label : "" }
            InfoRow { width: parent.width; title: "Bande"; value: root.network && root.network.inRange ? root.network.band + " · " + root.network.channel : "" }
            InfoRow { width: parent.width; title: "Débit maximal"; value: root.network ? root.network.rate : "" }
            InfoRow { width: parent.width; title: "Bornes"; value: root.network && root.network.count > 1 ? String(root.network.count) : "" }
            InfoRow { width: parent.width; title: "Adresse IP"; value: root.linked && Wifi.iface ? Wifi.iface.ip : "" }
            InfoRow {
                width: parent.width
                title: "Dernière fois"
                value: root.known && !root.linked ? (root.network.last > 0 ? new Date(root.network.last * 1000).toLocaleDateString(Qt.locale("fr_FR"), "d MMM yyyy") : "Jamais") : ""
            }
        }

        Column {
            width: parent.width
            visible: root.known

            SettingRow {
                width: parent.width
                height: 54
                title: "Connexion automatique"
                detail: "Dès qu’il est à portée"
                on: root.known && root.network.auto
                onToggled: Wifi.setAuto(root.network)
            }
            SettingRow {
                width: parent.width
                height: 54
                title: "Connexion limitée"
                detail: "Économise les données"
                on: root.known && root.network.metered
                onToggled: Wifi.setMetered(root.network)
            }
        }

        // Mot de passe enregistré, à la demande
        Item {
            width: parent.width
            height: 34
            visible: root.known && (root.network.security === "wpa-psk" || root.network.security === "sae")

            TextEdit {
                anchors.left: parent.left
                anchors.right: eye.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                readOnly: true
                selectByMouse: true
                clip: true
                wrapMode: TextEdit.WrapAnywhere
                text: root.shown ? Wifi.revealed.text : "••••••••"
                textFormat: TextEdit.PlainText
                color: root.shown ? Theme.textColor : Theme.mutedColor
                selectionColor: Theme.vermilion
                selectedTextColor: Theme.accentText
                font.family: Theme.monoFont
                font.pixelSize: 12
            }
            Chip {
                id: eye
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: root.shown ? "Masquer" : "Voir"
                onClicked: Wifi.reveal(root.network)
            }
        }
    }

    ActionButton {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: forgetButton.top
        anchors.bottomMargin: 8
        height: 38
        visible: root.known && !Wifi.isBusy(root.network)
        text: "Adresse IP et DNS"
        onClicked: Wifi.openConfig(root.network.uuid, root.network.name)
    }

    ActionButton {
        id: forgetButton
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        visible: root.known
        width: root.confirming ? parent.width : 96
        height: 38
        primary: root.confirming
        text: root.confirming ? "Oublier pour de bon ?" : "Oublier"
        onClicked: {
            if (root.confirming)
                Wifi.forget(root.network)
            root.confirming = !root.confirming
        }

        Behavior on width {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
    }

    ActionButton {
        anchors.left: forgetButton.visible ? forgetButton.right : parent.left
        anchors.leftMargin: forgetButton.visible ? 8 : 0
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 38
        visible: root.network !== null && !root.confirming
        primary: true
        text: root.network ? Wifi.actionText(root.network) : ""
        enabled: root.network !== null && Wifi.canAct(root.network)
        onClicked: Wifi.act(root.network)
    }

    // Sans réponse, la confirmation s'annule
    Timer {
        running: root.confirming
        interval: 4000
        onTriggered: root.confirming = false
    }
}
