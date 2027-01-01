import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.components
import qs.config
import qs.services

// Fenêtre transparente sur tout l'écran : repères des bords, dock s'il est affiché, et ce qui s'ouvre par-dessus le bureau.
// La souris la traverse, sauf sur les repères ; ouverte, elle capte tout
PanelWindow {
    id: root
    // Pendant le choix d'un fichier, le voile s'efface pour laisser voir la fenêtre de choix
    readonly property bool open: Hub.mode !== "" && Hub.screenName === screen.name && !(Hub.mode === "tool" && !DockPanel.dismissable)

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "viseur"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    mask: open ? everything : marks

    Region {
        id: everything
        width: root.width
        height: root.height
    }
    Region {
        id: marks

        Region {
            item: strip
        }
        Region {
            item: dock.visible ? dock.zone : null
        }
        Region {
            item: recording.visible ? recording : null
        }
    }

    // Une nouvelle fenêtre (terminal, navigateur, console) ne doit pas rester cachée derrière le voile
    Connections {
        target: Umbriel
        property var known: ({})
        function onWindowsChanged() {
            const added = Object.keys(Umbriel.windows).some(id => known[id] === undefined)
            const first = Object.keys(known).length === 0
            known = Umbriel.windows
            if (added && !first && root.open)
                Hub.clear()
        }
    }

    IdleInhibitor {
        window: root
        enabled: Look.awake
    }

    EdgeLines {
        anchors.fill: parent
    }
    Veil {
        anchors.fill: parent
        open: root.open
        screenName: root.screen.name
    }
    EdgeDock {
        id: dock
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        screenName: root.screen.name
        spread: !root.open && Umbriel.windowsOf(Umbriel.forOutput(root.screen.name).find(w => w.is_active) || null).length === 0
        visible: DockState.shown && Hub.mode !== "tool"
    }
    EdgeWorkspaces {
        id: strip
        anchors.horizontalCenter: parent.horizontalCenter
        y: Look.marksTop
        screenName: root.screen.name
        visible: BarState.shown
    }
    BatteryLine {
        anchors.top: parent.top
        width: parent.width
        menu: root.open && Hub.mode === "hub"
    }
    RecordingTag {
        id: recording
        anchors.horizontalCenter: parent.horizontalCenter
        y: Look.marksTop + 24
        visible: Obs.recording && !root.open
    }
}
