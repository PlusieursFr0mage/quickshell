import QtQuick
import qs.config

// Barre du haut : sceau, espaces et application à gauche ; recherche au centre ;
// média, moniteur, OBS, réseau, batterie et heure à droite
Item {
    id: root
    property string screenName: ""
    property bool searchActive: false

    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    height: Theme.topSize

    BarSeal {
        id: seal
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
    }

    BarWorkspaces {
        id: workspaces
        screenName: root.screenName
        anchors.left: seal.right
        anchors.verticalCenter: parent.verticalCenter
    }

    BarFocus {
        anchors.left: workspaces.right
        anchors.leftMargin: Theme.barFocusMarginLeft
        anchors.verticalCenter: parent.verticalCenter
        // Ne déborde jamais sur le champ de recherche
        maxWidth: Math.min(Theme.barFocusMaxWidth, search.x - x - Theme.barGap)
    }

    BarSearch {
        id: search
        screenName: root.screenName
        active: root.searchActive
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: Theme.barPadding
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.barGap

        BarMedia {
            anchors.verticalCenter: parent.verticalCenter
        }
        BarStats {
            anchors.verticalCenter: parent.verticalCenter
        }
        BarObs {
            anchors.verticalCenter: parent.verticalCenter
        }
        BarNetwork {
            anchors.verticalCenter: parent.verticalCenter
        }
        BarBattery {
            anchors.verticalCenter: parent.verticalCenter
        }
        BarClock {
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
