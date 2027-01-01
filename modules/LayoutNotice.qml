import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.components
import qs.config
import qs.services

// Disposition des fenêtres, affichée un instant quand elle change, avec la même allure que les outils.
// Ce n'est pas un panneau : ni le clavier ni la souris ne s'y arrêtent
PanelWindow {
    id: root
    property var workspace: null
    property bool shown: false
    readonly property var modes: [
        ["scrolling", "Scrolling", "Colonnes qui défilent", "swap"],
        ["dwindle", "Dwindle", "Chaque fenêtre coupe la précédente en deux", "crate"],
        ["master", "Master", "Une grande fenêtre, les autres à côté", "panel"],
        ["stacking", "Stacking", "Fenêtres libres, les unes sur les autres", "screens"]
    ]
    readonly property string mode: workspace ? workspace.layout : ""
    readonly property var current: modes.find(m => m[0] === mode) || [mode, mode, "Disposition des fenêtres", ""]
    readonly property int count: Umbriel.windowsOf(workspace).length

    visible: shown || content.opacity > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "viseur-disposition"
    mask: Region {}
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    Connections {
        target: Umbriel
        function onLayoutChanged(workspace) {
            // Panneau ouvert, sa tuile montre déjà la disposition
            if (workspace.output !== root.screen.name || Hub.mode !== "")
                return
            root.workspace = workspace
            root.shown = true
            leave.restart()
        }
    }
    Timer {
        id: leave
        interval: 1400
        onTriggered: root.shown = false
    }

    Item {
        id: content
        anchors.fill: parent
        opacity: root.shown ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: 140
            }
        }

        // Le voile laisse voir les fenêtres se ranger
        Rectangle {
            anchors.fill: parent
            color: Qt.alpha(Theme.lacquer, 0.72)
        }
        AimGrid {
            anchors.fill: parent
        }

        Item {
            anchors.centerIn: parent
            width: box.width
            height: head.height + 24 + box.height

            ToolHead {
                id: head
                anchors.horizontalCenter: parent.horizontalCenter
                back: false
                label: root.workspace ? "BUREAU " + root.workspace.idx : ""
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: head.bottom
                width: 2
                height: 24
                color: Theme.vermilion
            }

            Box {
                id: box
                anchors.top: head.bottom
                anchors.topMargin: 24
                width: Math.min(1040, root.width - 60)
                height: Math.min(660, root.height - 200)
                color: Theme.ink
                border.width: 1
                border.color: Theme.line

                Column {
                    id: nav
                    x: 14
                    y: 24
                    width: 206
                    spacing: 4

                    DotText {
                        x: 14
                        text: "Fenetres"
                        dot: 2.5
                        gap: 0.8
                    }
                    Item {
                        width: 1
                        height: 18
                    }
                    Repeater {
                        model: root.modes

                        NavItem {
                            required property var modelData
                            width: nav.width
                            sign: modelData[3]
                            text: modelData[1]
                            current: root.mode === modelData[0]
                        }
                    }
                }
                Column {
                    x: 28
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 24
                    spacing: 4

                    Text {
                        text: root.workspace ? "Bureau " + root.workspace.idx : ""
                        color: Theme.textColor
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                        font.weight: Font.DemiBold
                    }
                    Text {
                        text: root.count === 0 ? "Aucune fenêtre" : root.count + (root.count > 1 ? " fenêtres" : " fenêtre")
                        color: Theme.mutedColor
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.smallFontSize
                    }
                }

                Box {
                    anchors.left: nav.right
                    anchors.leftMargin: 14
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.margins: 8
                    color: Theme.lacquer
                    border.width: 1
                    border.color: Theme.line

                    Text {
                        id: title
                        x: 26
                        y: 22
                        text: root.current[1]
                        color: Theme.textColor
                        font.family: Viseur.titleFont
                        font.pixelSize: 22
                        font.weight: Font.Medium
                    }
                    Text {
                        id: detail
                        x: 26
                        anchors.top: title.bottom
                        anchors.topMargin: 6
                        text: root.current[2]
                        color: Theme.mutedColor
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                    }
                    // Écran en réduction
                    Box {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: detail.bottom
                        anchors.bottom: parent.bottom
                        anchors.margins: 26
                        anchors.topMargin: 22
                        color: Theme.ink
                        border.width: 1
                        border.color: Theme.line

                        LayoutSketch {
                            anchors.fill: parent
                            anchors.margins: 16
                            mode: root.mode
                            animated: content.opacity > 0
                        }
                    }
                }
                Brackets {
                    lit: true
                }
            }
        }
    }
}
