import QtQuick
import qs.components
import qs.config
import qs.services

// Machine virtuelle : état, écran, interrupteur ; dépliée, tout le reste
DockerItem {
    id: root
    required property var machine
    readonly property var stat: machine.running ? Virt.stats[machine.name] : undefined

    kanji: Virt.kanji(machine)
    on: machine.running && !machine.paused
    alert: machine.crashed
    busy: Virt.busy[machine.key] !== undefined
    title: machine.name
    detail: Virt.stateText(machine)
    opened: Virt.selectedKey === machine.key
    onClicked: Virt.selectedKey = opened ? "" : machine.key

    side: [
        Chip {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.machine.running && root.machine.screen
            text: "Écran"
            onClicked: Virt.openScreen(root.machine.key)
        },
        Toggle {
            anchors.verticalCenter: parent.verticalCenter
            enabled: !root.busy
            on: root.machine.running && !root.machine.paused
            onClicked: Virt.toggle(root.machine)
        }
    ]

    // Place gardée dès l'allumage : les boutons du dessous ne bougent pas sous la souris
    CpuGraph {
        width: parent.width
        height: 28
        visible: root.machine.running && !root.machine.paused
        values: root.stat && root.opened ? root.stat.history : []
    }
    Text {
        width: parent.width
        visible: root.machine.running && !root.machine.paused
        elide: Text.ElideRight
        text: root.stat ? Math.round(root.stat.cpu) + " %   " + Virt.size(root.stat.memory) + "   disque " + Virt.size(root.stat.read + root.stat.write) + "/s   ↓ " + Virt.size(root.stat.down) + "/s   ↑ " + Virt.size(root.stat.up) + "/s" : "Mesure…"
        color: Theme.textColor
        font.family: Theme.monoFont
        font.pixelSize: 10
    }
    Column {
        width: parent.width

        InfoRow {
            width: parent.width
            title: "Système"
            value: [root.machine.os, root.machine.arch === "aarch64" ? "ARM" : root.machine.arch === "x86_64" ? "x86" : root.machine.arch, root.machine.emulated ? "émulé" : "accéléré"].filter(t => t !== "").join(" · ")
        }
        InfoRow {
            width: parent.width
            title: "Puissance"
            value: root.machine.cores + (root.machine.cores > 1 ? " cœurs · " : " cœur · ") + Virt.giga(root.machine.memory)
        }
        Repeater {
            model: root.machine.drives

            InfoRow {
                required property var modelData
                readonly property var disk: Virt.disks.find(d => d.key === modelData.path)
                width: parent.width
                title: "Disque " + modelData.target
                value: modelData.path.split("/").pop() + (disk ? " · " + Virt.size(disk.used) + " / " + Virt.size(disk.capacity) : "")
            }
        }
        InfoRow {
            width: parent.width
            title: "Lecteur CD"
            value: root.machine.cd ? root.machine.cd.path.split("/").pop() || "vide" : ""
        }
        Repeater {
            model: root.machine.shares

            InfoRow {
                required property var modelData
                width: parent.width
                title: "Dossier " + modelData.tag
                value: modelData.path + (root.machine.running && modelData.now === null ? " (au prochain allumage)" : "")
            }
        }
        InfoRow {
            width: parent.width
            title: "Réseau"
            value: root.machine.nics.length === 0 ? "aucune carte" : ""
        }
        Repeater {
            model: root.machine.nics

            InfoRow {
                required property var modelData
                width: parent.width
                title: "Réseau " + (modelData.source || "utilisateur")
                value: !modelData.link ? "débranché" : modelData.addresses.join(", ") || (Nics.hostOf(modelData, Virt.networks).ip ? Nics.hostOf(modelData, Virt.networks).ip + " (réservée)" : root.machine.running ? "pas encore d’adresse" : "adresse automatique")
            }
        }
        InfoRow {
            width: parent.width
            title: "Démarrage automatique"
            value: root.machine.autostart ? "oui" : ""
        }
    }

    // Instantanés
    Column {
        width: parent.width
        spacing: 4
        visible: root.opened && Virt.snapshotsOf === root.machine.key && Virt.snapshots.length > 0

        Repeater {
            model: root.opened && Virt.snapshotsOf === root.machine.key ? Virt.snapshots : []

            Item {
                id: shot
                required property var modelData
                width: parent.width
                height: 28

                Text {
                    anchors.left: parent.left
                    anchors.right: shotActions.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: "写  " + new Date(shot.modelData.time).toLocaleString(Qt.locale("fr_FR"), "d MMM, HH:mm") + (shot.modelData.full ? "" : "  ·  disques seuls")
                    color: shot.modelData.current ? Theme.gold : Theme.textColor
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.smallFontSize
                }
                Row {
                    id: shotActions
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6
                    enabled: !root.busy

                    ConfirmChip {
                        label: "Revenir"
                        question: "Perdre la suite ?"
                        onConfirmed: Virt.revert(root.machine, shot.modelData)
                    }
                    ConfirmChip {
                        label: "Effacer"
                        question: "Confirmer"
                        onConfirmed: Virt.removeSnapshot(root.machine, shot.modelData)
                    }
                }
            }
        }
    }

    Flow {
        width: parent.width
        spacing: 6
        enabled: !root.busy
        opacity: enabled ? 1 : 0.4

        Chip {
            text: "Modifier"
            onClicked: Virt.show("edit", root.machine)
        }
        Chip {
            text: "Réseau"
            onClicked: Virt.show("nics", root.machine)
        }
        Chip {
            text: "Dossiers partagés"
            onClicked: Virt.openStorage(root.machine, "share")
        }
        Chip {
            text: "Disques"
            onClicked: Virt.openStorage(root.machine, "disk")
        }
        Chip {
            text: "Instantané"
            onClicked: Virt.snapshot(root.machine)
        }
        Chip {
            visible: root.machine.running && !root.machine.paused
            text: "Console"
            onClicked: Virt.openConsole(root.machine)
        }
        Chip {
            visible: root.machine.ip !== ""
            text: "Copier l’IP"
            onClicked: Virt.copy(root.machine.ip)
        }
        Chip {
            visible: root.machine.running && !root.machine.paused
            text: "Relancer"
            onClicked: Virt.reboot(root.machine)
        }
        Chip {
            visible: root.machine.running && !root.machine.paused
            text: "Pause"
            onClicked: Virt.pause(root.machine)
        }
        Chip {
            visible: root.machine.running
            text: "Enregistrer l’état"
            onClicked: Virt.save(root.machine)
        }
        ConfirmChip {
            visible: root.machine.saved
            label: "Oublier l’état"
            question: "Confirmer"
            onConfirmed: Virt.forget(root.machine)
        }
        ConfirmChip {
            visible: root.machine.running
            label: "Forcer l’arrêt"
            question: "Confirmer"
            onConfirmed: Virt.kill(root.machine)
        }
        ConfirmChip {
            label: "Retirer"
            question: "Confirmer"
            onConfirmed: Virt.remove(root.machine, false)
        }
        ConfirmChip {
            label: "Supprimer avec ses disques"
            question: "Tout effacer, sûr ?"
            onConfirmed: Virt.remove(root.machine, true)
        }
    }
}
