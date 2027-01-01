import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.UPower
import qs.components
import qs.config
import qs.services

// Système : réseau, Bluetooth, énergie, OBS ; puis les outils et les réglages du bureau
HubModule {
    id: root
    required property string screenName
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var connected: adapter && adapter.enabled ? adapter.devices.values.filter(d => d.connected) : []
    readonly property var workspace: Umbriel.forOutput(screenName).find(w => w.is_active) || null

    title: "Système"
    tag: "CPU " + Math.round(SystemStats.cpu) + " %   RAM " + Math.round(SystemStats.ram) + " %"

    function nextProfile() {
        const list = [PowerProfile.PowerSaver, PowerProfile.Balanced].concat(PowerProfiles.hasPerformanceProfile ? [PowerProfile.Performance] : [])
        PowerProfiles.profile = list[(list.indexOf(PowerProfiles.profile) + 1) % list.length]
    }

    Grid {
        id: large
        anchors.top: root.heading.bottom
        columns: 2
        spacing: 8

        SystemTile {
            title: NetworkState.kind === "wired" ? "LAN" : "Wi-Fi"
            detail: NetworkState.kind === "wifi" ? NetworkState.name + ", " + NetworkState.qualityLabel.toLowerCase() : NetworkState.kind === "wired" ? "Connecté" : "Hors ligne"
            on: NetworkState.kind !== "none"
            onClicked: DockPanel.toggle("wifi", root.screenName)
        }
        SystemTile {
            title: "Bluetooth"
            detail: !root.adapter ? "Aucun adaptateur" : root.connected.length > 0 ? root.connected.map(d => d.name).join(", ") : root.adapter.enabled ? "Aucun appareil" : "Désactivé"
            on: root.connected.length > 0
            onClicked: DockPanel.toggle("bluetooth", root.screenName)
        }
        SystemTile {
            title: "Énergie"
            detail: PowerProfiles.profile === PowerProfile.Performance ? "Performance" : PowerProfiles.profile === PowerProfile.PowerSaver ? "Économie" : "Équilibre"
            on: PowerProfiles.profile !== PowerProfile.Balanced
            onClicked: root.nextProfile()
        }
        SystemTile {
            title: "OBS"
            detail: Obs.recording ? "Enregistre, " + Obs.timecode : Obs.connected ? "Prêt" : Obs.authRequired ? "Mot de passe à désactiver" : "Non lancé"
            on: Obs.recording
            enabled: Obs.connected
            onClicked: Obs.toggleRecording()
        }
    }
    Grid {
        anchors.top: large.bottom
        anchors.topMargin: 8
        columns: 4
        spacing: 8

        Repeater {
            model: [["Machines", Virt.runningCount > 0, () => DockPanel.toggle("virt", root.screenName)],
                ["Docker", Docker.activeCount > 0, () => DockPanel.toggle("docker", root.screenName)],
                ["Tailscale", Tailscale.on, () => DockPanel.toggle("tailscale", root.screenName)],
                ["Météo", false, () => DockPanel.toggle("weather", root.screenName)],
                ["Aperçu", false, () => Hub.toggle("overview", root.screenName)],
                ["Thèmes", false, () => DockPanel.toggle("themes", root.screenName)],
                ["Fonds", false, () => DockPanel.toggle("wallpapers", root.screenName)],
                ["Image", Look.wallpaper, () => Look.toggleWallpaper()],
                ["Clair", Look.light, () => Look.toggleLight()],
                ["Silence", Look.quiet, () => Look.quiet = !Look.quiet],
                ["Éveil", Look.awake, () => Look.awake = !Look.awake],
                [root.workspace && root.workspace.layout !== "" ? root.workspace.layout : "Fenêtres", false, () => Umbriel.nextLayout(root.workspace)]]

            SystemTile {
                required property var modelData
                width: 90
                height: 45
                small: true
                title: modelData[0]
                on: modelData[1]
                onClicked: modelData[2]()
            }
        }
    }
}
