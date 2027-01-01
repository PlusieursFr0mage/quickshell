pragma Singleton
import Quickshell

// Type d'appareil : BlueZ donne un nom d'icône, on en tire un dessin et un nom
Singleton {
    readonly property var table: [
        ["audio-headset", "phones", "Casque"],
        ["audio-headphones", "phones", "Écouteurs"],
        ["audio-card", "note", "Enceinte"],
        ["multimedia-player", "note", "Lecteur audio"],
        ["input-keyboard", "keyboard", "Clavier"],
        ["input-mouse", "mouse", "Souris"],
        ["input-gaming", "pad", "Manette"],
        ["input-tablet", "edit", "Tablette graphique"],
        ["phone", "phone", "Téléphone"],
        ["computer", "screen", "Ordinateur"],
        ["camera", "copy", "Appareil photo"],
        ["printer", "printer", "Imprimante"],
        ["scanner", "printer", "Scanner"],
        ["video-display", "screen", "Écran"],
        ["watch", "clock", "Montre"]
    ]

    function find(icon) {
        return table.find(k => (icon || "").startsWith(k[0])) || ["", "device", "Appareil"]
    }
    function sign(device) {
        return find(device ? device.icon : "")[1]
    }
    function label(device) {
        return find(device ? device.icon : "")[2]
    }
}
