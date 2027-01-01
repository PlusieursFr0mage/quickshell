import QtQuick
import qs.components
import qs.config
import qs.services

// Panneau Wi-Fi : navigation à gauche, liste au centre, réseau à droite
Item {
    id: root

    // Échap quitte d'abord la configuration, puis ferme le panneau
    Keys.onEscapePressed: event => {
        event.accepted = Wifi.config !== null
        if (event.accepted && !Wifi.applying)
            Wifi.config = null
    }
    Keys.onPressed: event => {
        if (Wifi.config !== null)
            return
        event.accepted = true
        switch (event.key) {
        case Qt.Key_Tab:
            Wifi.page = (Wifi.page + 1) % 3
            break
        case Qt.Key_Down:
            Wifi.select(1)
            break
        case Qt.Key_Up:
            Wifi.select(-1)
            break
        case Qt.Key_Return:
        case Qt.Key_Enter:
            Wifi.act(Wifi.selected)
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
            text: "Wi-Fi"
            dot: 3
        }
        Item {
            width: 1
            height: 18
        }

        Repeater {
            model: [["wave", "Réseaux"], ["record", "Enregistrés"], ["cpu", "Interfaces"]]

            NavItem {
                required property var modelData
                required property int index
                width: nav.width
                sign: modelData[0]
                text: modelData[1]
                detail: !Wifi.usable ? "" : String([Wifi.available, Wifi.saved, Wifi.interfaces][index].length)
                current: Wifi.page === index
                onClicked: Wifi.page = index
            }
        }
    }

    // ── Marche / arrêt ──
    Item {
        x: 28
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        width: nav.width - 28
        height: 34
        visible: Wifi.problem === "" && Wifi.interfaces.length > 0

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Text {
                text: "Wi-Fi"
                color: Theme.textColor
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                font.weight: Font.DemiBold
            }
            Text {
                width: nav.width - 80
                elide: Text.ElideRight
                text: !Wifi.hardware ? "Bloqué" : !Wifi.on ? "Éteint"
                    : Wifi.busyKey !== "" ? "Connexion…" : Wifi.active ? Wifi.active.ssid : "Allumé"
                color: Theme.mutedColor
                font.family: Theme.fontFamily
                font.pixelSize: Theme.smallFontSize
            }
        }
        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            on: Wifi.on
            onClicked: Wifi.setPower(!Wifi.on)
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
            text: Wifi.config ? "Configurer " + Wifi.config.name
                : ["Réseaux à portée", "Réseaux enregistrés", "Interfaces Wi-Fi"][Wifi.page]
            width: parent.width - 52
            elide: Text.ElideRight
            color: Theme.textColor
            font.family: Viseur.titleFont
            font.pixelSize: 22
            font.weight: Font.Medium
        }

        Item {
            id: content
            visible: Wifi.usable && Wifi.config === null
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.right: detail.visible ? detail.left : parent.right
            anchors.rightMargin: detail.visible ? 36 : 26
            anchors.top: title.bottom
            anchors.topMargin: 18
            anchors.bottom: status.top
            anchors.bottomMargin: 10

            WifiNearby {
                anchors.fill: parent
                visible: Wifi.page === 0
            }
            WifiSaved {
                anchors.fill: parent
                visible: Wifi.page === 1
            }
            WifiInterfaces {
                anchors.fill: parent
                anchors.leftMargin: 10
                visible: Wifi.page === 2
            }
        }

        WifiEdit {
            visible: Wifi.usable && Wifi.config !== null
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: title.bottom
            anchors.bottom: parent.bottom
            anchors.margins: 26
            anchors.topMargin: 20
            anchors.bottomMargin: 18
            onVisibleChanged: if (!visible) root.forceActiveFocus()
        }

        WifiDetail {
            id: detail
            visible: Wifi.usable && Wifi.page !== 2 && Wifi.config === null
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.margins: 22
            width: 236
        }

        Empty {
            readonly property bool off: Wifi.problem === "" && Wifi.interfaces.length > 0
            anchors.centerIn: parent
            visible: !Wifi.usable && Wifi.problem !== "loading"
            sign: off ? "sleep" : "empty"
            title: Wifi.problem === "nonmcli" ? "nmcli est introuvable"
                : Wifi.problem === "stopped" ? "NetworkManager est arrêté"
                : !off ? "Aucune interface Wi-Fi"
                : Wifi.hardware ? "Wi-Fi éteint" : "Wi-Fi bloqué"
            detail: Wifi.problem === "nonmcli" ? "Dans un terminal : sudo dnf install NetworkManager"
                : Wifi.problem === "stopped" ? "Dans un terminal : sudo systemctl start NetworkManager"
                : !off ? "NetworkManager ne voit aucune carte Wi-Fi. Dans un terminal : nmcli device"
                : Wifi.hardware ? "Allume-le pour retrouver tes réseaux."
                : "Désactive le mode avion ou l’interrupteur matériel. Dans un terminal : rfkill list"

            ActionButton {
                visible: parent.parent.off && Wifi.hardware
                text: "Allumer"
                primary: true
                onClicked: Wifi.setPower(true)
            }
        }

        Text {
            id: status
            visible: Wifi.config === null
            anchors.left: parent.left
            anchors.leftMargin: 26
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 18
            anchors.right: content.right
            elide: Text.ElideRight
            text: Wifi.message !== "" ? Wifi.message : "⇥ page   ↑↓ choisir   ↵ connecter   ⎋ fermer"
            color: Wifi.failed && Wifi.message !== "" ? Theme.vermilion : Theme.mutedColor
            font.family: Wifi.message !== "" ? Theme.fontFamily : Theme.monoFont
            font.pixelSize: Theme.smallFontSize
        }

        WifiPassword {
            anchors.fill: parent
            onVisibleChanged: if (!visible) root.forceActiveFocus()
        }
    }
}
