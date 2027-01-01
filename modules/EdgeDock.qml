import Quickshell
import QtQuick
import qs.components
import qs.config
import qs.services

// Dock replié contre le bord gauche ; se déplie au passage de la souris, ou quand le bureau est vide.
// En haut les applications (Apps.qml), en bas les outils
Item {
    id: root
    required property string screenName
    property bool spread: false
    readonly property bool wide: spread || hover.hovered
    readonly property Item zone: touch

    width: 80
    height: column.height + 40

    // Zone qui réagit : étroite quand il est replié
    Item {
        id: touch
        width: root.wide ? root.width : 18
        height: root.height

        HoverHandler {
            id: hover
        }
    }

    Column {
        id: column
        y: 20
        spacing: 6

        Repeater {
            model: Apps.dock

            DockTab {
                id: app
                required property var modelData
                readonly property string program: modelData.command.length > 0 ? String(modelData.command[0]) : ""
                readonly property var entry: DesktopEntries.heuristicLookup(program) || null
                wide: root.wide
                label: modelData.name || program
                running: Object.values(Umbriel.windows).some(w => w.app_id.toLowerCase().includes(program.toLowerCase()))
                focused: Umbriel.focusedWindow !== null && Umbriel.focusedWindow.app_id.toLowerCase().includes(program.toLowerCase())
                onClicked: {
                    Hub.clear()
                    if (entry)
                        entry.execute()
                    else
                        Quickshell.execDetached(modelData.command)
                }

                AppSign {
                    anchors.centerIn: parent
                    program: app.program
                    icon: app.modelData.icon
                    color: app.ink
                }
            }
        }
        Item {
            width: 1
            height: 12
        }
        Repeater {
            model: [["virt", "Machines virtuelles", "vm", Virt.runningCount > 0], ["docker", "Docker", "crate", Docker.activeCount > 0], ["tailscale", "Tailscale", "net", Tailscale.on],
                ["weather", Weather.temperature + "  " + Weather.description, Weather.sign, false]]

            DockTab {
                id: tool
                required property var modelData
                wide: root.wide
                label: modelData[1]
                running: modelData[3]
                onClicked: DockPanel.toggle(modelData[0], root.screenName)

                Sign {
                    anchors.centerIn: parent
                    text: tool.modelData[2]
                    color: tool.ink
                    font.pixelSize: 21
                }
            }
        }
    }
}
