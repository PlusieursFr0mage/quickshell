import QtQuick
import qs.components
import qs.config
import qs.services

// Applications qui reçoivent les couleurs
Flickable {
    id: root
    contentHeight: list.height
    clip: true

    readonly property var known: [
        ["quickshell", "flower", "Shell"],
        ["kabegami", "image", "Kabegami"],
        ["obsidian", "page", "Obsidian"],
        ["umbriel", "window", "Umbriel"],
        ["kitty", "term", "Kitty"],
        ["gtk", "store", "GTK"],
        ["matugen", "page", "Modèles matugen"]
    ]

    Column {
        id: list
        width: root.width

        Repeater {
            model: root.known

            SettingRow {
                required property var modelData
                required property int index
                readonly property var info: Themes.apps[modelData[0]] || { state: "absent", message: "…" }

                width: list.width
                sign: modelData[1]
                title: modelData[2]
                detail: info.message
                available: info.state !== "absent"
                on: info.state === "on" || (info.state === "ready" && Themes.useMatugen)
                line: index < root.known.length - 1
                onToggled: Themes.toggleApp(modelData[0])
            }
        }
    }
}
