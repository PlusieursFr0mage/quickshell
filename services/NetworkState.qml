pragma Singleton
import Quickshell
import Quickshell.Networking
import QtQuick
import qs.config

Singleton {
    readonly property var devices: Networking.devices.values

    readonly property var wired: devices.find(d => d.type === DeviceType.Wired && d.connected) || null
    readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi && d.connected) || null
    readonly property var wifiNetwork: wifi ? (wifi.networks.values.find(n => n.connected) || null) : null

    // "wired" | "wifi" | "none"
    readonly property string kind: wired ? "wired" : (wifi ? "wifi" : "none")

    // Qualité de 0 à 1 (une liaison filaire est considérée comme complète)
    readonly property real quality: kind === "wired" ? 1
        : (kind === "wifi" && wifiNetwork ? wifiNetwork.signalStrength : 0)
    readonly property int percent: Math.round(quality * 100)

    readonly property string name: kind === "wired" ? "Ethernet"
        : kind === "wifi" ? (wifiNetwork ? wifiNetwork.name : "Wi-Fi")
        : "Hors ligne"

    readonly property string typeLabel: kind === "wired" ? "LAN"
        : kind === "wifi" ? "Wi-Fi"
        : ""

    readonly property string qualityLabel: kind === "wired" ? "Connecté"
        : kind === "wifi" ? (quality >= 0.75 ? "Excellent"
            : quality >= 0.5 ? "Bon"
            : quality >= 0.25 ? "Moyen"
            : "Faible")
        : ""

    readonly property color accent: kind === "none" ? Theme.mutedColor
        : quality >= 0.5 ? Theme.networkGood
        : quality >= 0.25 ? Theme.networkFair
        : Theme.networkPoor
}
