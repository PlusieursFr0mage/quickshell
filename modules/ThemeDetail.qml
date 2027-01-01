import QtQuick
import qs.components
import qs.config
import qs.services

// Aperçu du thème choisi, nom, enregistrement et application
Item {
    id: root
    readonly property var t: Themes.draft
    readonly property bool fromImage: t !== null && !!t.origin && !!t.origin.image

    Column {
        width: parent.width
        spacing: 14

        ThemePreview {
            width: parent.width
            c: root.t ? root.t.colors : ({})
            image: root.fromImage ? root.t.origin.image : ""
        }

        Grid {
            columns: 7
            spacing: 6
            visible: root.t !== null

            Repeater {
                model: ["ink", "lacquer", "line", "text", "muted", "accent", "gold", "orange", "green", "cyan", "blue", "purple", "pink", "link"]

                Box {
                    required property string modelData
                    width: (root.width - 36) / 7
                    height: 22
                    color: root.t ? root.t.colors[modelData] : "transparent"
                    border.width: 1
                    border.color: Theme.line
                }
            }
        }

        // Nom, pour l'enregistrement
        Field {
            id: input
            width: parent.width
            text: root.t ? root.t.name : ""
            onAccepted: Themes.save(text)
        }

        // Le nom affiché suit le thème choisi, même après une saisie
        Connections {
            target: Themes
            function onDraftChanged() {
                input.text = Themes.draft ? Themes.draft.name : ""
            }
        }

        SettingRow {
            width: parent.width
            title: "Changer aussi le fond"
            detail: "Applique l’image avec awww"
            available: root.fromImage
            on: Themes.setWallpaper && root.fromImage
            onToggled: {
                Themes.setWallpaper = !Themes.setWallpaper
                Themes.saveSettings()
            }
        }
        SettingRow {
            width: parent.width
            title: "Suivre le fond d’écran"
            detail: "À chaque image choisie dans Fonds"
            on: Themes.follow
            line: false
            onToggled: {
                Themes.follow = !Themes.follow
                Themes.saveSettings()
            }
        }
    }

    Row {
        anchors.bottom: parent.bottom
        width: parent.width
        spacing: 8

        ActionButton {
            width: (parent.width - 8) * 0.42
            height: 38
            text: "Enregistrer"
            onClicked: Themes.save(input.text)
        }
        ActionButton {
            width: (parent.width - 8) * 0.58
            height: 38
            primary: true
            enabled: !(Themes.busy || root.t === null)
            text: "Appliquer"
            onClicked: Themes.apply(root.t)
        }
    }
}
