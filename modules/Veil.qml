import QtQuick
import qs.components
import qs.config
import qs.services

// Voile sur le bureau, grille, et la page ouverte. Un clic à côté le ferme
FocusScope {
    id: root
    property bool open: false
    required property string screenName
    // Décalage du pointeur par rapport au centre, de -0,5 à 0,5
    readonly property real tiltX: Pointer.output === screenName ? Pointer.x : 0
    readonly property real tiltY: Pointer.output === screenName ? Pointer.y : 0
    // Dernière page affichée, gardée pendant la fermeture
    property string last: ""
    readonly property string page: open ? Hub.mode : last
    onPageChanged: last = page

    opacity: open ? 1 : 0
    visible: opacity > 0
    enabled: open
    focus: open
    onOpenChanged: if (open) forceActiveFocus()

    Behavior on opacity {
        NumberAnimation {
            duration: 200
        }
    }

    // Avec une image de fond, elle continue de glisser derrière le voile, sans les fenêtres
    Loader {
        anchors.fill: parent
        active: Wallpaper.shown && root.visible
        sourceComponent: Scenery {
            path: Wallpaper.of(root.screenName)
            tiltX: root.tiltX
            tiltY: root.tiltY
        }
    }
    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(Theme.lacquer, Wallpaper.shown ? 0.72 : 0.94)
    }
    AimGrid {
        x: -12 - root.tiltX * 20
        y: -12 - root.tiltY * 20
        width: parent.width + 24
        height: parent.height + 24
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onClicked: Hub.clear()
    }
    HoverHandler {
        id: hover
        onPointChanged: Pointer.follow(root.screenName, point.position, root.width, root.height)
    }
    Keys.onEscapePressed: Hub.clear()

    Item {
        id: scene
        anchors.fill: parent

        HubStage {
            anchors.centerIn: parent
            // Tient sur l'écran, quel qu'il soit
            scale: Math.min(1.12, (root.width - 40) / width, (root.height - 60) / height)
            visible: root.page === "hub" || root.page === "launcher"
            enabled: visible
            focus: visible && root.open
            tiltX: root.tiltX
            tiltY: root.tiltY
            screenName: root.screenName
        }
        Loader {
            anchors.fill: parent
            active: root.page === "overview" && root.visible
            sourceComponent: Overview {
                screenName: root.screenName
            }
        }
        ToolBox {
            anchors.fill: parent
            visible: root.page === "tool"
            enabled: visible
            focus: visible && root.open
        }
    }

    AimFrame {
        anchors.fill: parent
        scene: scene
        active: root.open && hover.hovered
        pointer: hover.point.position
    }
}
