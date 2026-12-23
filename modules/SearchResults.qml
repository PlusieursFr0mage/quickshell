import QtQuick
import qs.components
import qs.config
import qs.services

// Sous le champ de recherche : uniquement la recherche web, quand aucune application ne correspond
// (Entrée lance toujours la meilleure application trouvée, sans l'afficher)
Rectangle {
    id: root
    width: Theme.searchResultsWidth
    height: list.implicitHeight
    visible: Launcher.webFallback
    radius: Theme.menuRadius
    color: Theme.launcherTint
    border.width: 1
    border.color: Theme.glassBorder

    // Absorbe les clics sur le panneau
    MouseArea {
        anchors.fill: parent
    }

    Column {
        id: list
        width: parent.width
        padding: 6

        WebResultRow {
            width: list.width - 12
            query: Launcher.trimmed
            onActivated: Launcher.submit()
        }
    }
}
