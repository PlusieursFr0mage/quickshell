import QtQuick
import qs.components
import qs.config
import qs.services

// Panneau des thèmes : navigation à gauche, page au centre, aperçu à droite
Item {
    id: root
    property int page: 0

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Tab)
            root.page = (root.page + 1) % 3
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
            Themes.apply(Themes.draft)
        else
            return
        event.accepted = true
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
            text: "Themes"
            dot: 3
        }
        Item {
            width: 1
            height: 18
        }

        NavItem {
            width: parent.width
            sign: "image"
            text: "Fond d’écran"
            detail: String(Gallery.all.length)
            current: root.page === 0
            onClicked: root.page = 0
        }
        NavItem {
            width: parent.width
            sign: "palette"
            text: "Thèmes"
            detail: String(Themes.saved.length)
            current: root.page === 1
            onClicked: root.page = 1
        }
        NavItem {
            width: parent.width
            sign: "tool"
            text: "Applications"
            current: root.page === 2
            onClicked: root.page = 2
        }
    }

    // Thème appliqué
    Column {
        x: 28
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        width: nav.width - 28
        spacing: 4

        Text {
            text: "Thème actif"
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.smallFontSize
        }
        Text {
            width: parent.width
            elide: Text.ElideRight
            text: Themes.active ? Themes.active.name : "Viseur"
            color: Theme.textColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            font.weight: Font.DemiBold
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
            text: ["Depuis un fond d’écran", "Thèmes enregistrés", "Applications"][root.page]
            color: Theme.textColor
            font.family: Viseur.titleFont
            font.pixelSize: 22
            font.weight: Font.Medium
        }

        Item {
            anchors.left: parent.left
            anchors.leftMargin: 26
            anchors.right: preview.left
            anchors.rightMargin: 24
            anchors.top: title.bottom
            anchors.topMargin: 18
            anchors.bottom: status.top
            anchors.bottomMargin: 10

            ThemeImages {
                anchors.fill: parent
                visible: root.page === 0
            }
            ThemeSaved {
                anchors.fill: parent
                visible: root.page === 1
            }
            ThemeApps {
                anchors.fill: parent
                visible: root.page === 2
            }
        }

        ThemeDetail {
            id: preview
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.margins: 22
            width: 300
        }

        Text {
            id: status
            anchors.left: parent.left
            anchors.leftMargin: 26
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 18
            anchors.right: preview.left
            anchors.rightMargin: 24
            elide: Text.ElideRight
            text: Themes.message !== "" ? Themes.message : "⇥ page   ↵ appliquer   ⎋ fermer"
            color: Themes.failed ? Theme.vermilion : Theme.mutedColor
            font.family: Themes.message !== "" ? Theme.fontFamily : Theme.monoFont
            font.pixelSize: Theme.smallFontSize
        }
    }
}
