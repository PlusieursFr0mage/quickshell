import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.components
import qs.config
import qs.services

// Fond : gris uni, ou l'image de Kabegami, qui glisse avec la souris. Bureau vide : son numéro, l'heure et la date en points
PanelWindow {
    id: root
    readonly property var workspace: Umbriel.forOutput(screen.name).find(w => w.is_active) || null
    readonly property bool empty: Umbriel.windowsOf(workspace).length === 0
    readonly property bool covered: Hub.mode !== "" && Hub.screenName === screen.name

    color: Theme.hover
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "viseur-fond"
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    HoverHandler {
        onPointChanged: Pointer.follow(root.screen.name, point.position, root.width, root.height)
    }
    Loader {
        anchors.fill: parent
        active: Wallpaper.shown
        sourceComponent: Scenery {
            path: Wallpaper.of(root.screen.name)
            tiltX: Pointer.output === root.screen.name ? Pointer.x : 0
            tiltY: Pointer.output === root.screen.name ? Pointer.y : 0
        }
    }

    // Sur une image, l'heure et la date dans une boîte, sans le grand numéro
    Box {
        anchors.fill: figures
        anchors.margins: -36
        visible: Wallpaper.shown && figures.visible
        opacity: figures.opacity
        color: Qt.alpha(Theme.ink, Viseur.clockOpacity)
        border.width: 1
        border.color: Theme.line

        Brackets {
            lit: true
        }
    }
    Column {
        id: figures
        anchors.centerIn: parent
        spacing: Wallpaper.shown ? 26 : 36
        opacity: root.empty && !root.covered ? 1 : 0
        visible: opacity > 0

        Behavior on opacity {
            NumberAnimation {
                duration: 200
            }
        }

        DotText {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: !Wallpaper.shown
            text: root.workspace ? String(root.workspace.idx).padStart(2, "0") : ""
            dot: 26
            gap: 6
            ghost: 0.05
        }
        DotText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(Time.now, "HH:mm")
            color: Theme.vermilion
            dot: 12
            gap: 4
            ghost: 0.06
        }
        DotText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Time.now.toLocaleDateString(Qt.locale("fr_FR"), "ddd dd MMM").replace(/\./g, "")
            color: Wallpaper.shown ? Theme.ivory : Theme.mutedColor
            dot: 5
            gap: 2
        }
    }

    // Raccourcis à la souris
    Box {
        anchors.fill: hints
        visible: Wallpaper.shown && hints.visible
        color: Theme.ink
        border.width: 1
        border.color: Theme.line
    }
    Row {
        id: hints
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 18
        spacing: 4
        visible: root.empty && !root.covered

        Repeater {
            model: [["panel", "Panneau", () => Hub.toggle("hub", root.screen.name)],
                ["screens", "Aperçu", () => Hub.toggle("overview", root.screen.name)],
                ["search", "Lanceur", () => Launcher.focusSearch(root.screen.name)],
                ["image", "Fond", () => DockPanel.toggle("wallpapers", root.screen.name)],
                ["sun", Look.light ? "Sombre" : "Clair", () => Look.toggleLight()]]

            Item {
                id: hint
                required property var modelData
                width: words.width + 20
                height: 32

                Row {
                    id: words
                    anchors.centerIn: parent
                    spacing: 8

                    Sign {
                        anchors.verticalCenter: parent.verticalCenter
                        text: hint.modelData[0]
                        color: Theme.vermilion
                        font.pixelSize: 14
                    }
                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: hint.modelData[1]
                        color: over.containsMouse ? Theme.textColor : Theme.mutedColor
                    }
                }
                MouseArea {
                    id: over
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: hint.modelData[2]()
                }
            }
        }
    }
}
