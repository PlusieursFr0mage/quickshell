import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.components
import qs.config
import qs.services

// Mixeur : écran, applications qui jouent, micro et sortie. Cinq curseurs au plus ; Neiro montre le reste
HubModule {
    id: root
    property string touched: "sink"
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var players: Pipewire.nodes.values.filter(n => n.audio !== null && n.type === PwNodeType.AudioOutStream && n.properties["stream.monitor"] !== "true"
        && n.properties["application.name"] !== "Quickshell Peak Detect" && !n.properties["node.link-group"])
    readonly property var channels: {
        const ends = (source && !source.isSink ? [{ key: "source", label: "Micro", node: source }] : []).concat(sink ? [{ key: "sink", label: "Volume", node: sink }] : [])
        const start = Light.available ? [{ key: "light", label: "Écran", node: null }] : []
        return start.concat(players.slice(0, 5 - start.length - ends.length).map(n => ({ key: String(n.id), label: n.properties["application.name"] || n.description || n.name, node: n })), ends)
    }

    title: "Mixer"
    tag: sink ? (sink.description || sink.name).toUpperCase() : "AUCUNE SORTIE"

    // PipeWire ne donne le volume que des éléments suivis
    PwObjectTracker {
        objects: Pipewire.nodes.values.filter(n => n.audio !== null)
    }
    Connections {
        target: Hub
        function onModeChanged() {
            if (Hub.mode === "hub")
                Light.refresh()
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: root.heading.bottom
        spacing: 11

        Repeater {
            model: ScriptModel {
                values: root.channels
                objectProp: "key"
            }

            Fader {
                id: fader
                required property var modelData
                readonly property var audio: modelData.node?.ready ? modelData.node.audio : null
                label: modelData.label
                value: modelData.node === null ? Light.level : audio?.volume ?? 0
                muted: audio?.muted ?? false
                lit: root.chosen && root.touched === modelData.key
                // Écouter le micro d'un casque Bluetooth ferait baisser sa qualité : pas de niveau pour lui
                peak: meter.enabled ? meter.peak : 0
                onTouched: {
                    root.touched = modelData.key
                    Hub.chosen = root.name
                }
                onMoved: value => {
                    if (modelData.node === null)
                        Light.set(value)
                    else if (audio)
                        audio.volume = value
                }
                onToggled: if (audio) audio.muted = !audio.muted

                PwNodePeakMonitor {
                    id: meter
                    node: fader.modelData.node
                    enabled: Hub.mode === "hub" && root.shown && fader.modelData.node !== null && fader.modelData.key !== "source"
                }
            }
        }
    }
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        spacing: 6

        Chip {
            text: "Micro " + (root.source?.audio?.muted ?? true ? "coupé" : "ouvert")
            selected: !(root.source?.audio?.muted ?? true)
            visible: root.source !== null && !root.source.isSink
            onClicked: root.source.audio.muted = !root.source.audio.muted
        }
        Chip {
            text: "Tout le son"
            onClicked: DockPanel.toggle("sound", Hub.screenName)
        }
    }
}
