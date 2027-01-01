import QtQuick
import Quickshell.Io
import qs.components
import qs.config
import qs.services

// Place occupée, et ménage
Item {
    id: root
    property var usage: ({})        // { type: { TotalCount, Active, Size, Reclaimable } }

    // type de « docker system df », dessin, titre, explication, commande, question
    readonly property var parts: [
        ["Containers", "box", "Conteneurs arrêtés", "Supprime tous les conteneurs arrêtés", ["container", "prune", "-f"], "Tout supprimer ?"],
        ["Images", "layers", "Images inutilisées", "Retéléchargées au besoin", ["image", "prune", "-a", "-f"], "Tout supprimer ?"],
        ["Build Cache", "build", "Cache de construction", "Accélère « docker build », sans autre utilité", ["builder", "prune", "-a", "-f"], "Vider le cache ?"],
        ["Local Volumes", "store", "Volumes inutilisés", "Leurs données seront perdues", ["volume", "prune", "-a", "-f"], "Effacer ces données ?"],
        ["", "net", "Réseaux inutilisés", "Ceux qu’aucun conteneur n’utilise", ["network", "prune", "-f"], "Tout supprimer ?"]
    ]

    Component.onCompleted: reader.running = true
    // Relit la place après un ménage
    Connections {
        target: Docker
        function onJobsChanged() {
            if (root.visible && Docker.jobs === 0)
                reader.running = true
        }
    }
    Process {
        id: reader
        command: ["docker", "system", "df", "--format", "json"]
        stdout: StdioCollector {
            onStreamFinished: {
                const next = {}
                for (const line of text.split("\n")) {
                    try {
                        const part = JSON.parse(line)
                        next[part.Type] = part
                    } catch (e) {
                        // Ligne vide
                    }
                }
                root.usage = next
            }
        }
    }

    Column {
        width: parent.width

        Repeater {
            model: root.parts

            Item {
                id: part
                required property var modelData
                readonly property var use: root.usage[modelData[0]]
                readonly property string key: "prune" + modelData[2]
                width: parent.width
                height: 74

                Column {
                    anchors.left: parent.left
                    anchors.right: clean.left
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3

                    Text {
                        text: part.modelData[2]
                        color: Theme.textColor
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                        font.weight: Font.DemiBold
                    }
                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        text: part.modelData[3]
                        color: Theme.mutedColor
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.smallFontSize
                    }
                    Text {
                        visible: part.use !== undefined
                        text: part.use ? Docker.units(part.use.Reclaimable.replace(/\s*\(.*/, "")) + " à libérer sur " + Docker.units(part.use.Size) : ""
                        color: Theme.gold
                        font.family: Theme.monoFont
                        font.pixelSize: 10
                    }
                }
                ConfirmChip {
                    id: clean
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    enabled: Docker.busy[part.key] === undefined
                    label: enabled ? "Nettoyer" : "En cours…"
                    question: part.modelData[5]
                    onConfirmed: Docker.run(part.key, "Ménage…", ["docker"].concat(part.modelData[4]), { done: "Ménage terminé" })
                }
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 1
                    color: Theme.line
                }
            }
        }
    }
}
