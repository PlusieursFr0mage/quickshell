import QtQuick
import qs.config
import qs.services

// Barre du haut, même ordre qu'avant, mais chaque élément se place à côté du précédent :
// à gauche  sceau | moniteur · espaces · OBS · recherche · application
// à droite  disposition Umbriel · volume · Bluetooth · réseau · batterie
// Un élément masqué ou plus large décale automatiquement ses voisins.
Item {
    id: root
    property string screenName: ""
    property bool searchActive: false

    // Position du champ, pour ouvrir la recherche web juste en dessous
    readonly property real searchX: left.x + searchBar.x
    readonly property real searchBottom: y + left.y + searchBar.y + searchBar.height

    anchors.left: parent.left
    anchors.right: parent.right
    height: Theme.topSize

    // Glisse avec le bord haut du cadre ; entièrement hors écran une fois masquée.
    // Pas de « visible: false » : le champ de recherche doit pouvoir recevoir le clavier
    y: BarState.height - Theme.topSize - Theme.bottomSize * Math.max(0, 1 - BarState.progress)
    opacity: Math.max(0, Math.min(1, BarState.progress * 1.4))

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
        spacing: Theme.barSpacing

        BarLayout {
            anchors.verticalCenter: parent.verticalCenter
            screenName: root.screenName
        }

        BarVolume {
            anchors.verticalCenter: parent.verticalCenter
        }

        BarBluetooth {
            anchors.verticalCenter: parent.verticalCenter
        }

        BarNetwork {
            anchors.verticalCenter: parent.verticalCenter
        }

        BarBattery {
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
