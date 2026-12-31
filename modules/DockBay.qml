import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Panneau qui sort du dock, dans l'angle bas gauche. Son fond et ses raccords arrondis sont
// dessinés par le cadre (FrameRing) ; ici, sa taille, son animation et son contenu.
// Il suit le dock : masqué avec lui, il revient quand le dock est de nouveau en place
Item {
    id: root
    required property string screenName
    readonly property bool open: DockPanel.name !== "" && DockPanel.output === screenName && DockState.shown && DockState.progress > 0.85

    // Dernier panneau affiché : garde sa taille pendant qu'il rentre
    property string last: "weather"
    readonly property string wanted: open ? DockPanel.name : last
    onWantedChanged: last = wanted

    // Ce qui est affiché : vide quand le panneau est rentré
    readonly property string scene: !open ? "" : wanted + (wanted === "docker" ? Docker.view : wanted === "virt" ? Virt.view : "")
    function sweep() {
        if (Irezumi.effects)
            scan.restart()
    }

    readonly property bool wantsKeyboard: open && wanted !== "weather"
    // Taille de chaque panneau ; Docker et les machines s'élargissent pour les formulaires
    readonly property real maxHeight: parent.height - BarState.height - Theme.bottomSize - 40
    readonly property real maxWidth: parent.width - DockState.width - 60
    readonly property var sizes: ({
            weather: [WeatherConfig.panelWidth, WeatherConfig.panelHeight],
            tailscale: [400, Math.min(590, maxHeight)],
            docker: [Docker.view === "" ? 440 : Math.min(760, maxWidth), Math.min(640, maxHeight)],
            virt: [Virt.view === "" ? 440 : Math.min(700, maxWidth), Math.min(640, maxHeight)]
        })
    readonly property real targetWidth: sizes[wanted][0]
    readonly property real targetHeight: sizes[wanted][1]

    // 0 rentré, 1 sorti. Départ doux, longue décélération, sans rebond. À la fermeture, la même
    // animation jouée à l'envers ; plus courte quand c'est le dock qui emporte le panneau
    property real reach: open ? 1 : 0
    Behavior on reach {
        NumberAnimation {
            duration: root.open || DockState.shown ? 620 : 420
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root.open ? [0.3, 0, 0, 1, 1, 1] : DockState.shown ? [1, 0, 0.7, 1, 1, 1] : [0.4, 0, 0.1, 1, 1, 1]
        }
    }

    // D'un panneau à l'autre, la taille se transforme ; à l'ouverture, elle est déjà la bonne
    property real fullWidth: targetWidth
    property real fullHeight: targetHeight
    Behavior on fullWidth {
        enabled: root.reach > 0
        NumberAnimation {
            duration: 520
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.3, 0, 0, 1, 1, 1]
        }
    }
    Behavior on fullHeight {
        enabled: root.reach > 0
        NumberAnimation {
            duration: 520
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.3, 0, 0, 1, 1, 1]
        }
    }

    x: DockState.width
    anchors.bottom: parent.bottom
    anchors.bottomMargin: Theme.bottomSize
    // Grandit depuis l'angle, dans les deux sens
    width: fullWidth * reach
    height: fullHeight * (0.55 + 0.45 * reach)
    visible: reach > 0
    clip: true

    // Un clic dans le panneau ne traverse pas
    MouseArea {
        anchors.fill: parent
    }

    // Vagues ton sur ton ; s'arrêtent avant la bordure
    Item {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        width: parent.width - 7
        height: 150
        clip: true
        visible: Irezumi.waves

        Image {
            width: 760
            height: 150
            sourceSize: Qt.size(1520, 300)
            asynchronous: true
            source: Quickshell.shellPath("assets/vagues.svg")
        }
    }

    // Balayage, une fois, à l'ouverture
    Rectangle {
        id: beam
        z: 1
        width: parent.width - 2
        height: 46
        y: -height
        visible: scan.running
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha(Theme.vermilion, 0) }
            GradientStop { position: 1; color: Qt.alpha(Theme.vermilion, 0.16) }
        }

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: Theme.vermilion
        }
        SequentialAnimation {
            id: scan
            PropertyAction { target: beam; property: "opacity"; value: 1 }
            PauseAnimation { duration: 120 }
            ParallelAnimation {
                NumberAnimation { target: beam; property: "y"; from: -46; to: root.targetHeight; duration: 850; easing.type: Easing.InOutQuad }
                NumberAnimation { target: beam; property: "opacity"; from: 1; to: 0; duration: 850; easing.type: Easing.InQuint }
            }
        }
    }

    BayContent {
        shown: root.open && root.wanted === "weather"
        width: WeatherConfig.panelWidth
        height: WeatherConfig.panelHeight

        WeatherPanel {
            anchors.fill: parent
        }
    }

    BayContent {
        id: tailscale
        shown: root.open && root.wanted === "tailscale"
        width: root.sizes.tailscale[0]
        height: root.sizes.tailscale[1]

        // Construit à la première ouverture seulement
        onShownChanged: if (shown) loader.active = true

        Loader {
            id: loader
            anchors.fill: parent
            active: false
            sourceComponent: TailscalePanel {}
        }
    }

    BayContent {
        shown: root.open && root.wanted === "docker"
        width: Math.min(760, root.maxWidth)
        height: root.sizes.docker[1]
        onShownChanged: if (shown) dockerLoader.active = true

        Loader {
            id: dockerLoader
            anchors.fill: parent
            active: false
            sourceComponent: DockerPanel {
                listWidth: 440
            }
        }
    }

    BayContent {
        shown: root.open && root.wanted === "virt"
        width: Math.min(700, root.maxWidth)
        height: root.sizes.virt[1]
        onShownChanged: if (shown) virtLoader.active = true

        Loader {
            id: virtLoader
            anchors.fill: parent
            active: false
            sourceComponent: VirtPanel {
                listWidth: 440
            }
        }
    }
}
