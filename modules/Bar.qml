import QtQuick
import qs.config
import qs.services

// Barre du haut, même ordre qu'avant, mais chaque élément se place à côté du précédent :
// à gauche  sceau | moniteur · espaces · OBS · recherche · application
// à droite  réseau · batterie
// Un élément masqué ou plus large décale automatiquement ses voisins.
Item {
    id: root
    property string screenName: ""
    property bool searchActive: false

    // Position du champ, pour ouvrir la recherche web juste en dessous
    readonly property real searchX: left.x + searchBar.x
    readonly property real searchBottom: left.y + searchBar.y + searchBar.height

    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    height: Theme.topSize

    BarSeal {
        id: seal
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
    }

    Row {
        id: left
        anchors.left: seal.right
        anchors.leftMargin: Theme.barStartMargin
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.barSpacing

        // Ne passe jamais sous le groupe de droite : ce qui dépasse est masqué
        width: Math.min(implicitWidth, right.x - x - Theme.barSpacing)
        clip: true

        BarStats {
            anchors.verticalCenter: parent.verticalCenter
        }

        BarWorkspaces {
            anchors.verticalCenter: parent.verticalCenter
            screenName: root.screenName
        }

        BarObs {
            anchors.verticalCenter: parent.verticalCenter
        }

        BarSearch {
            id: searchBar
            anchors.verticalCenter: parent.verticalCenter
            screenName: root.screenName
            active: root.searchActive
        }

        BarFocus {
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    Row {
        id: right
        anchors.right: parent.right
        anchors.rightMargin: Theme.barEndMargin
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.barSpacing * 2

        BarNetwork {
            anchors.verticalCenter: parent.verticalCenter
        }

        BarBattery {
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
