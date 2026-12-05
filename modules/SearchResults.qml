import QtQuick
import qs.components
import qs.config
import qs.services

// Liste de résultats, affichée sous le champ de recherche de la barre
Rectangle {
    id: root
    width: Theme.searchResultsWidth
    height: list.implicitHeight
    radius: Theme.launcherRadius
    color: Theme.launcherTint
    border.width: 1
    border.color: Theme.glassBorder

    // Absorbe les clics sur le panneau
    MouseArea {
        anchors.fill: parent
    }
}
