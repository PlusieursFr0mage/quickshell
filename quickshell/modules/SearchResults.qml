import QtQuick
import qs.components
import qs.config
import qs.services

// Résultats sous le champ de recherche : applications, sinon recherche web
Rectangle {
    id: root
    width: Theme.barSearchWidth
    height: list.implicitHeight
    radius: Theme.menuRadius
    color: Theme.menuBg
    border.width: 1
    border.color: Theme.line

    // Absorbe les clics sur le panneau
    MouseArea {
        anchors.fill: parent
    }

    Column {
        id: list
        width: parent.width
        padding: 6
        spacing: 2

        Repeater {
            model: Launcher.results

            AppResultRow {
                required property var modelData
                required property int index

                width: list.width - 12
                entry: modelData
                selected: index === Launcher.selected

                onActivated: Launcher.launch(modelData)
                onHovered: Launcher.selected = index
            }
        }

        WebResultRow {
            visible: Launcher.webFallback
            width: list.width - 12
            query: Launcher.trimmed
            onActivated: Launcher.submit()
        }
    }
}
