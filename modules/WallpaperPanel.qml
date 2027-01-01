import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Panneau des fonds d'écran : recherche et boutons, images en tranches, légende
Item {
    id: root
    readonly property bool empty: Gallery.results.length === 0

    function applyAndClose() {
        if (!root.empty) {
            Gallery.apply(Gallery.current)
            DockPanel.close()
        }
    }
    // Le clavier va toujours à la recherche ; les flèches pilotent les tranches
    onActiveFocusChanged: if (activeFocus && !input.activeFocus) input.forceActiveFocus()

    Connections {
        target: Gallery
        function onQueryChanged() {
            if (input.text !== Gallery.query)
                input.text = Gallery.query
        }
    }

    // Absorbe les clics ; la molette fait défiler les tranches
    MouseArea {
        anchors.fill: parent
        property real turned: 0
        onWheel: wheel => {
            const delta = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x
            turned += delta
            while (Math.abs(turned) >= 120) {
                Gallery.move(turned > 0 ? -1 : 1)
                turned -= turned > 0 ? 120 : -120
            }
        }
    }

    // ── Barre d'outils ──
    Item {
        id: toolbar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 18
        height: 34

        Row {
            anchors.left: parent.left
            spacing: 12

            DotText {
                anchors.verticalCenter: parent.verticalCenter
                text: "Fonds"
                dot: 3
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.empty ? "0" : (Gallery.selected + 1) + " / " + Gallery.results.length
                color: Theme.mutedColor
                font.family: Theme.monoFont
                font.pixelSize: Theme.smallFontSize
            }
        }

        // Recherche : le clavier y est toujours, les flèches pilotent les tranches
        Box {
            anchors.centerIn: parent
            width: 260
            height: Theme.backgroundSize
            color: Theme.lacquer
            border.width: 1
            border.color: input.text !== "" ? Theme.vermilion : Theme.line

            Sign {
                id: tag
                x: 11
                anchors.verticalCenter: parent.verticalCenter
                text: "search"
                color: Theme.vermilion
                font.pixelSize: 15
            }

            TextInput {
                id: input
                anchors.left: tag.right
                anchors.leftMargin: 9
                anchors.right: parent.right
                anchors.rightMargin: 11
                anchors.verticalCenter: parent.verticalCenter
                clip: true
                focus: true
                color: Theme.textColor
                selectionColor: Theme.vermilion
                selectedTextColor: Theme.accentText
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize

                Component.onCompleted: {
                    text = Gallery.query
                    forceActiveFocus()
                }
                onTextEdited: Gallery.query = text

                Keys.onPressed: event => {
                    const ctrl = (event.modifiers & Qt.ControlModifier) !== 0
                    const shift = (event.modifiers & Qt.ShiftModifier) !== 0
                    event.accepted = true
                    if (event.key === Qt.Key_Left || event.key === Qt.Key_Up)
                        Gallery.move(-1)
                    else if (event.key === Qt.Key_Right || event.key === Qt.Key_Down)
                        Gallery.move(1)
                    else if (event.key === Qt.Key_Tab)
                        Gallery.nextTransition()
                    else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        if (shift)
                            Gallery.apply(Gallery.current)
                        else
                            root.applyAndClose()
                    } else if (ctrl && event.key === Qt.Key_R)
                        Gallery.pickRandom()
                    else if (ctrl && event.key === Qt.Key_E)
                        Gallery.allOutputs = !Gallery.allOutputs
                    else
                        event.accepted = false
                }

                Text {
                    visible: input.text === "" && input.preeditText === ""
                    text: "Filtrer par nom"
                    color: Theme.mutedColor
                    font: input.font
                }
            }
        }

        Row {
            anchors.right: parent.right
            spacing: 8

            ActionButton {
                visible: Quickshell.screens.length > 1
                text: Gallery.allOutputs ? "Tous les écrans" : Gallery.output
                onClicked: Gallery.allOutputs = !Gallery.allOutputs
            }
            ActionButton {
                text: Gallery.transition
                onClicked: Gallery.nextTransition()
            }
            ActionButton {
                text: "Hasard"
                onClicked: Gallery.pickRandom()
            }
        }
    }

    // ── Tranches ──
    ListView {
        id: list
        anchors.top: toolbar.bottom
        anchors.topMargin: 18
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        anchors.bottom: footer.top
        anchors.bottomMargin: 26
        clip: true
        layer.enabled: true         // à part : la découpe ne doit pas trouer le panneau
        interactive: false
        orientation: ListView.Horizontal
        spacing: WallpaperConfig.gap
        cacheBuffer: 600

        readonly property real expandedWidth: Math.min(width * 0.6, height * 16 / 9)

        model: Gallery.results
        currentIndex: Gallery.selected

        // La tranche ouverte reste au centre
        highlightRangeMode: ListView.StrictlyEnforceRange
        preferredHighlightBegin: (width - expandedWidth) / 2
        preferredHighlightEnd: preferredHighlightBegin + expandedWidth
        highlightMoveDuration: 320

        delegate: WallpaperSlice {
            required property var modelData
            required property int index

            height: list.height
            expandedWidth: list.expandedWidth
            path: modelData.path
            name: modelData.name
            selected: index === Gallery.selected
            displayed: modelData.path === Gallery.displayedHere

            onClicked: {
                if (selected)
                    root.applyAndClose()
                else
                    Gallery.select(index)
            }
        }
    }

    // Dossier vide ou filtre sans résultat
    Column {
        anchors.centerIn: list
        visible: root.empty && Gallery.scanned
        spacing: 8

        Sign {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "empty"
            color: Theme.vermilion
            font.pixelSize: 48
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Gallery.all.length > 0 ? "Aucune image ne correspond"
                : "Aucune image dans " + Gallery.folder
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
        }
    }

    // Graduations : un trait par image, celle qui est ouverte en couleur
    Ruler {
        anchors.top: list.bottom
        anchors.topMargin: 7
        anchors.left: list.left
        anchors.right: list.right
        visible: count > 1
        count: Gallery.results.length
        current: Gallery.selected
    }

    // ── Légende ──
    Item {
        id: footer
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 18
        height: 20

        Text {
            anchors.left: parent.left
            anchors.right: hints.left
            anchors.rightMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: Gallery.failure !== ""
                ? Gallery.failure + (Gallery.errorText !== "" ? " : " + Gallery.errorText.split("\n")[0] : "")
                : Gallery.current ? Gallery.current.name : ""
            color: Gallery.failure !== "" ? Theme.vermilion : Theme.textColor
            font.family: Viseur.titleFont
            font.pixelSize: 15
            font.weight: Font.Medium
        }

        Text {
            id: hints
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: "←→ parcourir   ↵ appliquer   ⇧↵ essayer   ⇥ transition   ⎋ fermer"
            color: Theme.mutedColor
            font.family: Theme.monoFont
            font.pixelSize: Theme.smallFontSize
        }
    }
}
