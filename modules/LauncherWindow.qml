import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.components
import qs.config
import qs.services

// Lanceur façon Spotlight : barre de recherche centrée, résultats en dessous
PanelWindow {
    id: root

    // N'apparaît que sur l'écran qui a le focus
    readonly property bool onFocusedScreen: Launcher.focusedOutput === ""
        ? screen === Quickshell.screens[0]
        : screen.name === Launcher.focusedOutput

    visible: Launcher.isOpen && onFocusedScreen
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "shellframe-launcher"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    BackgroundEffect.blurRegion: Region {
        x: panel.x
        y: panel.y
        width: panel.width
        height: panel.height
        radius: Theme.launcherRadius
    }

    onVisibleChanged: {
        if (visible) {
            field.focusInput()
            popIn.restart()
        }
    }

    // Un clic en dehors du panneau ferme le lanceur
    MouseArea {
        anchors.fill: parent
        onClicked: Launcher.hide()
    }

    Rectangle {
        id: panel
        width: Math.min(Theme.launcherWidth, parent.width - 40)
        height: content.implicitHeight
        x: (parent.width - width) / 2
        y: parent.height * Theme.launcherTopRatio
        radius: Theme.launcherRadius
        color: Theme.launcherTint
        border.width: 1
        border.color: Theme.glassBorder

        Behavior on height {
            NumberAnimation {
                duration: 120
                easing.type: Easing.OutCubic
            }
        }

        // Absorbe les clics sur le panneau
        MouseArea {
            anchors.fill: parent
            onClicked: field.focusInput()
        }

        Column {
            id: content
            width: parent.width

            SearchField {
                id: field
                width: parent.width
                height: Theme.launcherInputHeight
                text: Launcher.query

                onEdited: value => Launcher.query = value
                onMoveDown: Launcher.moveSelection(1)
                onMoveUp: Launcher.moveSelection(-1)
                onSubmit: Launcher.launchSelected()
                onCancel: Launcher.hide()
            }

            // Séparateur entre le champ et les résultats
            Rectangle {
                visible: Launcher.query.trim() !== ""
                width: parent.width
                height: 1
                color: Theme.glassBorder
            }

            Column {
                id: list
                visible: Launcher.query.trim() !== ""
                width: parent.width
                topPadding: 8
                bottomPadding: 8
                leftPadding: 10
                rightPadding: 10
                spacing: 2

                Repeater {
                    model: Launcher.results

                    AppResultRow {
                        required property var modelData
                        required property int index

                        width: list.width - 20
                        entry: modelData
                        selected: index === Launcher.selected

                        onActivated: Launcher.launch(modelData)
                        onHovered: Launcher.selected = index
                    }
                }

                Text {
                    visible: Launcher.results.length === 0
                    width: list.width - 20
                    height: Theme.launcherRowHeight
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 12
                    text: "Aucun résultat"
                    color: Theme.mutedColor
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                }
            }
        }
    }

    NumberAnimation {
        id: popIn
        target: panel
        property: "opacity"
        from: 0
        to: 1
        duration: 140
    }
}
