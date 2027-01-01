import QtQuick
import Quickshell.Services.Pipewire
import qs.config
import qs.services

// Tranche de mixage : sceau, nom, curseur avec vumètre, pourcentage, silence
Box {
    id: root
    required property var node
    property bool selected: false
    property bool metering: true
    signal clicked()

    // Un élément disparu s'efface juste avant sa ligne : d'où les « ? »
    readonly property var audio: node?.ready ? node.audio : null
    readonly property real volume: audio?.volume ?? 0
    readonly property bool muted: audio?.muted ?? false
    // Écouter le micro d'un casque Bluetooth ferait baisser sa qualité : pas de vumètre
    // Quickshell ne sait pas non plus mesurer une application qui enregistre
    readonly property bool measurable: node !== null && node.type !== PwNodeType.AudioInStream
        && !(node.type === PwNodeType.AudioSource && Mixer.busOf(node) === "Bluetooth")

    height: 72
    color: selected ? Theme.hover : mouse.containsMouse ? Theme.lacquer : "transparent"

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
        onDoubleClicked: Mixer.useDefault(root.node)
    }

    PwNodePeakMonitor {
        id: meter
        node: root.node
        enabled: root.metering && root.measurable
    }

    NodeSeal {
        id: seal
        x: 10
        anchors.verticalCenter: parent.verticalCenter
        node: root.node
    }

    Row {
        id: names
        anchors.left: seal.right
        anchors.leftMargin: 14
        anchors.right: percent.left
        anchors.rightMargin: 14
        anchors.top: parent.top
        anchors.topMargin: 13
        spacing: 10

        Text {
            id: name
            width: Math.min(implicitWidth, detail.text === "" ? names.width : names.width * 0.62)
            elide: Text.ElideRight
            text: Mixer.nameOf(root.node)
            color: Theme.textColor
            font.family: Theme.fontFamily
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }
        Text {
            id: detail
            anchors.baseline: name.baseline
            width: names.width - name.width - 10
            elide: Text.ElideRight
            text: Mixer.detailOf(root.node)
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.smallFontSize
        }
    }

    VolumeSlider {
        anchors.left: seal.right
        anchors.leftMargin: 14
        anchors.right: percent.left
        anchors.rightMargin: 14
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 8
        value: root.volume
        limit: Mixer.limitOf(root.node)
        muted: root.muted
        peak: meter.enabled ? meter.peak : -1
        onMoved: value => {
            root.clicked()
            Mixer.setVolume(root.node, value)
        }
        onStepped: delta => Mixer.step(root.node, delta)
    }

    Text {
        id: percent
        anchors.right: mute.left
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        width: 44
        horizontalAlignment: Text.AlignRight
        text: root.muted ? "muet" : Math.round(root.volume * 100) + " %"
        color: root.muted || root.volume > 1.005 ? Viseur.alert : Theme.textColor
        font.family: Theme.monoFont
        font.pixelSize: 12
    }

    MuteButton {
        id: mute
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        muted: root.muted
        microphone: root.node !== null && !root.node.isSink
        onClicked: {
            root.clicked()
            Mixer.toggleMute(root.node)
        }
    }
}
