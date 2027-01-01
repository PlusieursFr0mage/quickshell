import QtQuick
import qs.components
import qs.config
import qs.services

// Boîte d'un outil : météo, Tailscale, Docker, machines virtuelles, fonds, thèmes, Bluetooth, Wi-Fi,
// son ou processus, sous une petite horloge
// qui ramène au panneau central. Elle s'élargit pour les formulaires
FocusScope {
    id: root
    property string last: "weather"
    readonly property string wanted: DockPanel.name !== "" ? DockPanel.name : last
    onWantedChanged: last = wanted

    readonly property real maxHeight: height - 200
    readonly property real maxWidth: width - 60
    readonly property var sizes: ({
            weather: [WeatherConfig.panelWidth, WeatherConfig.panelHeight],
            tailscale: [400, Math.min(590, maxHeight)],
            docker: [Docker.view === "" ? 440 : Math.min(760, maxWidth), Math.min(640, maxHeight)],
            wallpapers: [Math.min(WallpaperConfig.maxWidth, maxWidth), Math.min(Math.round(height * WallpaperConfig.heightRatio) + 134, maxHeight)],
            themes: [Math.min(1180, maxWidth), Math.min(740, maxHeight)],
            bluetooth: [Math.min(1040, maxWidth), Math.min(660, maxHeight)],
            wifi: [Math.min(1040, maxWidth), Math.min(660, maxHeight)],
            sound: [Math.min(1040, maxWidth), Math.min(660, maxHeight)],
            processes: [Math.min(1320, maxWidth), Math.min(800, maxHeight)],
            virt: [Virt.view === "" ? 440 : Math.min(760, maxWidth), Math.min(660, maxHeight)]
        })

    Item {
        id: group
        anchors.centerIn: parent
        width: box.width
        height: head.height + 24 + box.height

        ToolHead {
            id: head
            anchors.horizontalCenter: parent.horizontalCenter
            onClicked: Hub.toggle("hub", DockPanel.output)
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
            width: root.sizes[root.wanted][0]
            height: root.sizes[root.wanted][1]
            color: Theme.ink
            border.width: 1
            border.color: Theme.line
            clip: true

            component Grow: NumberAnimation {
                duration: 340
                easing.type: Easing.OutCubic
            }
            Behavior on width { Grow {} }
            Behavior on height { Grow {} }

            // Un clic dans la boîte ne la ferme pas
            MouseArea {
                anchors.fill: parent
            }
            WeatherPanel {
                anchors.fill: parent
                visible: root.wanted === "weather"
            }
            Tool {
                name: "tailscale"
                sourceComponent: TailscalePanel {}
            }
            Tool {
                name: "docker"
                sourceComponent: DockerPanel {
                    listWidth: 440
                }
            }
            Tool {
                name: "virt"
                sourceComponent: VirtPanel {
                    listWidth: 440
                }
            }
            Tool {
                name: "wallpapers"
                sourceComponent: WallpaperPanel {}
            }
            Tool {
                name: "themes"
                sourceComponent: ThemePanel {}
            }
            Tool {
                name: "bluetooth"
                sourceComponent: BluePanel {}
            }
            Tool {
                name: "wifi"
                sourceComponent: WifiPanel {}
            }
            Tool {
                name: "sound"
                sourceComponent: SoundPanel {}
            }
            Tool {
                name: "processes"
                sourceComponent: ProcessPanel {}
            }
            Brackets {
                lit: true
            }
        }
    }

    // Construit à la première ouverture, puis gardé
    component Tool: Loader {
        id: tool
        required property string name
        readonly property bool shown: root.wanted === name && root.visible
        property bool used: false
        onShownChanged: {
            if (shown) {
                used = true
                forceActiveFocus()
                if (item)
                    item.forceActiveFocus()
            }
        }
        anchors.fill: parent
        focus: shown
        active: used
        visible: root.wanted === name
        enabled: visible
        onLoaded: item.forceActiveFocus()
    }
}
