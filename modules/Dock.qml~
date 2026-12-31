import QtQuick
import qs.config
import qs.services

// Dock : glisse avec le bord gauche du cadre (même rebond), s'efface une fois masqué
Item {
    id: root
    property string screenName: ""
    property alias panelButtons: panelButtons

    anchors.top: parent.top
    anchors.topMargin: BarState.height
    anchors.bottom: parent.bottom
    anchors.bottomMargin: Theme.bottomSize
    width: Theme.leftSize

    // Suit la largeur animée du bord gauche : 0 affiché, hors écran masqué
    x: DockState.width - Theme.leftSize
    opacity: Math.max(0, Math.min(1, DockState.progress * 1.4))
    visible: opacity > 0

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: Theme.dockPadding
        spacing: Theme.dockSpacing

        Repeater {
            model: Apps.dock

            DockItem {
                required property var modelData
                icon: modelData.icon
                command: modelData.command
            }
        }
    }

    // En bas, là où le panneau rejoint le dock
    Column {
        id: panelButtons
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.dockPadding
        spacing: 6

        DockVirt {
            screenName: root.screenName
        }
        DockDocker {
            screenName: root.screenName
        }
        DockTailscale {
            screenName: root.screenName
        }
        DockWeather {
            screenName: root.screenName
        }
    }
}
