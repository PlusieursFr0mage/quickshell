import QtQuick
import qs.components
import qs.config
import qs.services

// Réglages d'une machine ; seuls ceux qui ont changé sont appliqués
Item {
    id: root
    // Toujours la version à jour de la machine
    readonly property var machine: Virt.view === "edit" && Virt.target ? Virt.machines.find(m => m.key === Virt.target.key) || Virt.target : null
    readonly property bool busy: machine !== null && Virt.busy[machine.key] !== undefined
    readonly property var drive: machine ? machine.drives.find(d => d.target === driveName) || null : null
    readonly property var disk: drive ? Virt.disks.find(d => d.key === drive.path) || null : null
    readonly property int diskSize: disk ? Math.round(disk.capacity / 1073741824) : 0
    property var before: ({})
    property string driveName: ""
    property bool autostart: false

    readonly property string problem: {
        const n = t => Number(t.replace(",", "."))
        return !/^[a-zA-Z0-9][^\/\n]*$/.test(name.text.trim()) ? "Nom invalide"
            : !(n(memory.text) >= 0.125) ? "Mémoire en Go : 4 par exemple"
            : !/^[1-9]\d*$/.test(cores.text.trim()) ? "Nombre de cœurs : 4 par exemple"
            : grow.text.trim() !== "" && !(/^\d+$/.test(grow.text.trim()) && Number(grow.text) >= diskSize) ? "Un disque peut seulement grandir : au moins " + diskSize + " Go"
            : add.text.trim() !== "" && !/^[1-9]\d*$/.test(add.text.trim()) ? "Taille du nouveau disque en Go : 20 par exemple" : ""
    }
    readonly property var changes: {
        if (machine === null || before.name === undefined)
            return []
        const c = []
        if (autostart !== before.autostart)
            c.push("autostart", autostart ? "on" : "off")
        if (memory.text.trim() !== before.memory)
            c.push("memory", String(Math.round(Number(memory.text.replace(",", ".")) * 1024)))
        if (cores.text.trim() !== before.cores)
            c.push("cores", cores.text.trim())
        if (cd.text.trim() !== before.cd)
            c.push("cdtarget", machine.cd ? machine.cd.target : "", "cd", Virt.path(cd.text))
        if (drive && grow.text.trim() !== "" && Number(grow.text) !== diskSize)
            c.push("grow", drive.target + ":" + grow.text.trim() + ":" + drive.path)
        if (add.text.trim() !== "")
            c.push("adddisk", add.text.trim())
        // En dernier : les autres réglages passent par l'identifiant, qui ne change pas
        if (name.text.trim() !== before.name)
            c.push("name", name.text.trim())
        return c
    }

    function load() {
        const m = machine
        if (m === null)
            return
        before = { name: m.name, memory: String(Math.round(m.memory / 1024 * 100) / 100), cores: String(m.cores), cd: m.cd ? m.cd.path : "", autostart: m.autostart }
        name.text = before.name
        memory.text = before.memory
        cores.text = before.cores
        cd.text = before.cd
        autostart = before.autostart
        driveName = m.drives.length > 0 ? m.drives[0].target : ""
        grow.text = ""
        add.text = ""
    }
    Component.onCompleted: load()
    Connections {
        target: Virt
        function onViewChanged() {
            if (Virt.view === "edit")
                root.load()
        }
    }
    function submit() {
        if (problem === "" && !busy && changes.length > 0)
            Virt.edit(machine, changes, Virt.back)
    }

    Column {
        width: parent.width
        spacing: 18

        Row {
            width: parent.width
            spacing: 16

            LabeledField {
                id: name
                enabled: root.machine !== null && !root.machine.running
                opacity: enabled ? 1 : 0.5
                width: parent.width - 2 * 132 - 32
                title: enabled ? "Nom" : "Nom (machine éteinte seulement)"
                onAccepted: root.submit()
            }
            LabeledField {
                id: memory
                width: 132
                title: "Mémoire (Go)"
                onAccepted: root.submit()
            }
            LabeledField {
                id: cores
                width: 132
                title: "Cœurs"
                onAccepted: root.submit()
            }
        }
        Row {
            width: parent.width
            spacing: 10

            LabeledField {
                id: cd
                width: parent.width - browse.width - eject.width - 20
                title: "Lecteur CD : image ISO"
                placeholder: "vide"
                onAccepted: root.submit()
            }
            ActionButton {
                id: browse
                anchors.bottom: parent.bottom
                text: "Parcourir"
                onClicked: Virt.pick(path => cd.text = path)
            }
            ActionButton {
                id: eject
                anchors.bottom: parent.bottom
                text: "Éjecter"
                enabled: cd.text !== ""
                onClicked: cd.text = ""
            }
        }
        Row {
            width: parent.width
            spacing: 16

            Column {
                width: parent.width - 2 * 176 - 32
                spacing: 7

                FormLabel {
                    text: "Disque à agrandir"
                }
                Choice {
                    options: root.machine ? root.machine.drives.map(d => [d.target, d.target]) : []
                    value: root.driveName
                    onChosen: value => root.driveName = value
                }
            }
            LabeledField {
                id: grow
                width: 176
                enabled: root.disk !== null
                title: "Nouvelle taille (Go)"
                placeholder: root.disk ? root.diskSize + " aujourd’hui" : "disque hors réserve"
                onAccepted: root.submit()
            }
            LabeledField {
                id: add
                width: 176
                title: "Ajouter un disque de (Go)"
                placeholder: "aucun"
                onAccepted: root.submit()
            }
        }
        SettingRow {
            width: parent.width
            height: 52
            line: false
            title: "Démarrage automatique"
            detail: "S’allume avec libvirt, au démarrage de l’ordinateur"
            on: root.autostart
            onToggled: root.autostart = !root.autostart
        }
    }

    FormFooter {
        anchors.bottom: parent.bottom
        width: parent.width
        text: root.busy ? Virt.busy[root.machine.key] : root.problem !== "" ? root.problem : Virt.message !== "" ? Virt.message
            : root.changes.length === 0 ? "Rien n’est encore modifié"
            : grow.text.trim() !== "" ? "Il faudra aussi agrandir la partition depuis le système installé."
            : root.machine && root.machine.running ? "Mémoire et cœurs changeront après une extinction complète." : ""
        tone: root.problem !== "" || Virt.failed && Virt.message !== "" ? Theme.vermilion : root.changes.length > 0 ? Theme.gold : Theme.mutedColor
        action: root.busy ? "En cours…" : "Appliquer"
        ready: root.problem === "" && !root.busy && root.changes.length > 0
        onCancelled: Virt.back()
        onSubmitted: root.submit()
    }
}
