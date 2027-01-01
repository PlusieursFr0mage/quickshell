import Quickshell
import QtQuick
import qs.components
import qs.config
import qs.services

// Lanceur : le champ, les applications trouvées, puis la commande choisie ; sans résultat, la recherche sur le web.
// Champ vide : les applications du dock
Item {
    id: root
    property bool active: false
    readonly property var pinned: Apps.dock.map(a => ({ name: a.name, program: a.command, icon: a.icon }))
    readonly property int count: list.count

    onActiveChanged: if (active) input.forceActiveFocus()

    function submit() {
        if (Launcher.trimmed === "" && Launcher.selected < pinned.length)
            root.start(pinned[Launcher.selected])
        else {
            Launcher.submit()
            Hub.clear()
        }
    }
    function start(item) {
        const entry = DesktopEntries.heuristicLookup(String(item.program[0]))
        if (entry)
            Launcher.launch(entry)
        else
            Quickshell.execDetached(item.program)
        Hub.clear()
    }

    TextInput {
        id: input
        x: 24
        y: 17
        width: parent.width - 58 - total.width
        clip: true
        color: Theme.textColor
        selectionColor: Theme.vermilion
        selectedTextColor: Theme.accentText
        font.family: Viseur.labelFont
        font.pixelSize: 22
        font.letterSpacing: 1
        text: Launcher.query
        onTextEdited: Launcher.query = text
        onAccepted: root.submit()
        Keys.onPressed: event => {
            const n = root.count
            const ctrl = (event.modifiers & Qt.ControlModifier) !== 0
            if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab || ctrl && (event.key === Qt.Key_N || event.key === Qt.Key_J))
                Launcher.selected = n > 0 ? (Launcher.selected + 1) % n : 0
            else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab || ctrl && (event.key === Qt.Key_P || event.key === Qt.Key_K))
                Launcher.selected = n > 0 ? (Launcher.selected + n - 1) % n : 0
            else if (event.key === Qt.Key_Escape)
                Hub.clear()
            else
                return
            event.accepted = true
        }

        Text {
            visible: input.text === "" && input.preeditText === ""
            text: "Chercher une app"
            color: Theme.mutedColor
            font: input.font
        }
    }
    // Applications trouvées, sur toutes celles du menu
    Text {
        id: total
        anchors.right: parent.right
        anchors.rightMargin: 24
        anchors.baseline: input.baseline
        text: (Launcher.trimmed === "" ? "" : Launcher.matches.length + " / ") + Launcher.total + " APPS"
        color: Theme.mutedColor
        font.family: Viseur.labelFont
        font.pixelSize: 12
        font.letterSpacing: 1
    }
    Rectangle {
        id: rule
        x: 14
        anchors.top: input.bottom
        anchors.topMargin: 10
        width: parent.width - 28
        height: 1
        color: Theme.line
    }

    Column {
        anchors.top: rule.bottom
        anchors.topMargin: 6
        x: 14
        width: parent.width - 28

        Repeater {
            id: list
            model: Launcher.trimmed === "" ? root.pinned.slice(0, 7) : Launcher.webFallback ? [{ name: "Chercher « " + Launcher.trimmed + " » sur " + Theme.searchEngineName, sign: "web" }] : Launcher.results.slice(0, 7)

            AppRow {
                required property var modelData
                required property int index
                width: parent.width
                item: modelData
                current: Launcher.selected === index
                onPointed: Launcher.selected = index
                onChosen: {
                    Launcher.selected = index
                    root.submit()
                }
            }
        }
    }

    // Commande de l'application choisie, et touches utiles
    Rectangle {
        x: 14
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 33
        width: parent.width - 28
        height: 1
        color: Theme.line
    }
    Text {
        x: 24
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 11
        width: parent.width - 60 - keys.width
        elide: Text.ElideRight
        textFormat: Text.PlainText
        text: {
            const row = list.count > 0 ? list.itemAt(Launcher.selected) : null
            return row && row.command !== "" ? "$ " + row.command : ""
        }
        color: Theme.vermilion
        font.family: Viseur.labelFont
        font.pixelSize: 12
    }
    Text {
        id: keys
        anchors.right: parent.right
        anchors.rightMargin: 24
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 11
        text: "↑↓ choisir   ↵ ouvrir"
        color: Theme.mutedColor
        font.family: Theme.monoFont
        font.pixelSize: 10
    }
}
