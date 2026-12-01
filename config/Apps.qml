pragma Singleton
import Quickshell

Singleton {
    // icon = nom d'icône du thème, command = commande à lancer
    readonly property var dock: [
        { name: "Terminal", icon: "utilities-terminal", command: ["kitty"] },
        { name: "Firefox", icon: "firefox", command: ["firefox"] },
        { name: "Fichiers", icon: "system-file-manager", command: ["nautilus"] }
    ]
}
