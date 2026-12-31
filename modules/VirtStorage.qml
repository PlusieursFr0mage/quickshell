import QtQuick
import qs.components
import qs.config
import qs.services

// Disques, lecteurs et dossiers partagés d'une machine : un onglet chacun
Item {
    id: root
    // Toujours la version à jour de la machine
    readonly property var machine: Virt.view === "storage" && Virt.target ? Virt.machines.find(m => m.key === Virt.target.key) || Virt.target : null
    property string kind: "share"       // share | disk
    property string current: ""         // nom du dossier ou emplacement du disque ; vide : nouveau

    function choose(what, name) {
        Virt.section = what
        kind = what
        current = name
        // Une fois les propriétés des formulaires à jour
        Qt.callLater(() => (kind === "disk" ? drive : share).load())
    }
    function first() {
        if (machine === null)
            return
        if (Virt.section === "disk" && machine.storage.length > 0)
            choose("disk", machine.storage[0].target)
        else if (Virt.section === "disk")
            choose("disk", "")
        else
            choose("share", machine.shares.length > 0 ? machine.shares[0].tag : "")
    }
    Component.onCompleted: if (Virt.view === "storage") first()
    Connections {
        target: Virt
        function onViewChanged() {
            if (Virt.view === "storage")
                root.first()
        }
    }

    // Rouvre l'onglet voulu quand la machine relue contient le changement ; vide : le premier
    function expect(what, name) {
        reload.since = Virt.reads
        reload.kind = what
        reload.wanted = name
        reload.waiting = true
    }
    // Nouveau disque : le dernier arrivé
    function expectNew() {
        reload.known = machine.storage.map(d => d.target)
        expect("disk", "?")
    }
    Connections {
        id: reload
        property bool waiting: false
        property string kind: ""
        property string wanted: ""
        property var known: []
        property int since: 0
        target: Virt
        function onMachinesChanged() {
            // Lecture commencée avant la fin du changement : la suivante sera la bonne
            if (!reload.waiting || Virt.lastRead <= reload.since)
                return
            reload.waiting = false
            Qt.callLater(() => {
                if (root.machine === null)
                    return
                const added = root.machine.storage.find(d => !reload.known.includes(d.target))
                const name = reload.wanted === "?" ? (added ? added.target : "") : reload.wanted
                if (name === "" || !(reload.kind === "disk" ? root.machine.storage.some(d => d.target === name) : root.machine.shares.some(s => s.tag === name)))
                    root.first()
                else
                    root.choose(reload.kind, name)
            })
        }
    }

    Flow {
        id: tabs
        width: parent.width
        spacing: 6

        Repeater {
            model: root.machine ? root.machine.storage : []

            Chip {
                required property var modelData
                text: (modelData.cd ? "CD  " : "Disque  ") + modelData.target
                selected: root.kind === "disk" && root.current === modelData.target
                onClicked: root.choose("disk", modelData.target)
            }
        }
        Repeater {
            model: root.machine ? root.machine.shares : []

            Chip {
                required property var modelData
                text: "Dossier  " + modelData.tag
                selected: root.kind === "share" && root.current === modelData.tag
                onClicked: root.choose("share", modelData.tag)
            }
        }
        Chip {
            text: "+ Disque"
            selected: root.kind === "disk" && root.current === ""
            onClicked: root.choose("disk", "")
        }
        Chip {
            text: "+ Dossier partagé"
            selected: root.kind === "share" && root.current === ""
            onClicked: root.choose("share", "")
        }
    }

    VirtDrive {
        id: drive
        anchors.top: tabs.bottom
        anchors.topMargin: 14
        anchors.bottom: parent.bottom
        width: parent.width
        visible: root.kind === "disk"
        enabled: visible
        machine: root.machine
        current: root.kind === "disk" ? root.current : ""
        onSaved: name => name === "?" ? root.expectNew() : root.expect("disk", name)
    }
    VirtShare {
        id: share
        anchors.top: tabs.bottom
        anchors.topMargin: 14
        anchors.bottom: parent.bottom
        width: parent.width
        visible: root.kind === "share"
        enabled: visible
        machine: root.machine
        current: root.kind === "share" ? root.current : ""
        onSaved: name => root.expect("share", name)
    }
}
