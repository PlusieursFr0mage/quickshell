import QtQuick
import qs.components
import qs.config
import qs.services

// Panneau Bluetooth : navigation à gauche, liste au centre, appareil à droite
Item {
    id: root

    Keys.onPressed: event => {
        event.accepted = true
        switch (event.key) {
        case Qt.Key_Tab:
            Devices.page = (Devices.page + 1) % 3
            break
        case Qt.Key_Down:
            Devices.select(1)
            break
        case Qt.Key_Up:
            Devices.select(-1)
            break
        case Qt.Key_Return:
        case Qt.Key_Enter:
            Devices.act(Devices.selected)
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
            text: "Bluetooth"
            dot: 2.5
            gap: 0.8
        }
        Item {
            width: 1
            height: 18
        }

        Repeater {
            model: [["device", "Appareils"], ["search", "Ajouter"], ["gear", "Réglages"]]

            NavItem {
                required property var modelData
                required property int index
                width: nav.width
                sign: modelData[0]
                text: modelData[1]
                detail: index === 0 && Devices.on ? String(Devices.known.length) : ""
                current: Devices.page === index
                onClicked: Devices.page = index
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
        visible: Devices.adapter !== null

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Text {
                text: "Bluetooth"
                color: Theme.textColor
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                font.weight: Font.DemiBold
            }
            Text {
                text: Devices.blocked ? "Bloqué" : !Devices.on ? "Éteint"
                    : Devices.connectedCount === 0 ? "Allumé"
                    : Devices.connectedCount + (Devices.connectedCount > 1 ? " connectés" : " connecté")
                color: Theme.mutedColor
                font.family: Theme.fontFamily
                font.pixelSize: Theme.smallFontSize
            }
        }
        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            on: Devices.on
            onClicked: Devices.setPower(!Devices.on)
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
            text: ["Mes appareils", "Ajouter un appareil", "Réglages"][Devices.page]
            color: Theme.textColor
            font.family: Viseur.titleFont
            font.pixelSize: 22
            font.weight: Font.Medium
        }

        Item {
            id: content
            visible: Devices.on
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.right: detail.visible ? detail.left : parent.right
            anchors.rightMargin: detail.visible ? 36 : 26
            anchors.top: title.bottom
            anchors.topMargin: 18
            anchors.bottom: status.top
            anchors.bottomMargin: 10

            BlueKnown {
                anchors.fill: parent
                visible: Devices.page === 0
            }
            BlueAdd {
                anchors.fill: parent
                visible: Devices.page === 1
            }
            BlueSettings {
                anchors.fill: parent
                anchors.leftMargin: 10
                visible: Devices.page === 2
            }
        }

        BlueDetail {
            id: detail
            visible: Devices.on && Devices.page !== 2
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.margins: 22
            width: 236
        }

        Empty {
            anchors.centerIn: parent
            visible: !Devices.on
            sign: Devices.adapter ? "sleep" : "empty"
            title: Devices.adapter ? (Devices.blocked ? "Bluetooth bloqué" : "Bluetooth éteint") : "Aucun adaptateur Bluetooth"
            detail: Devices.adapter ? "Allume-le pour retrouver tes appareils."
                : "Le service Bluetooth est peut-être arrêté. Dans un terminal : systemctl status bluetooth"

            ActionButton {
                visible: Devices.adapter !== null
                text: "Allumer"
                primary: true
                onClicked: Devices.setPower(true)
            }
        }

        Text {
            id: status
            anchors.left: parent.left
            anchors.leftMargin: 26
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 18
            anchors.right: content.right
            elide: Text.ElideRight
            text: Devices.message !== "" ? Devices.message : "⇥ page   ↑↓ choisir   ↵ connecter   ⎋ fermer"
            color: Devices.failed && Devices.message !== "" ? Theme.vermilion : Theme.mutedColor
            font.family: Devices.message !== "" ? Theme.fontFamily : Theme.monoFont
            font.pixelSize: Theme.smallFontSize
        }

        BluePair {
            anchors.fill: parent
            onVisibleChanged: if (!visible) root.forceActiveFocus()
        }
    }
}
