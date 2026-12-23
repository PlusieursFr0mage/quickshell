pragma Singleton
import Quickshell

Singleton {
    // desktop = nom de l'entrée .desktop (donne l'icône et la commande)
    // appId   = identifiant de fenêtre niri (indicateur « ouverte » dans le dock)
    // command = commande de secours si l'entrée .desktop est introuvable
    readonly property var dock: [
        { name: "Terminal", desktop: "kitty", appId: "kitty", command: ["kitty"] },
        { name: "Fichiers", desktop: "org.gnome.Nautilus", appId: "org.gnome.Nautilus", command: ["nautilus"] },
        { name: "Helium", desktop: "helium", appId: "helium", command: ["helium"] },
        { name: "Obsidian", desktop: "obsidian", appId: "md.obsidian.Obsidian", command: [] }
    ]
}
