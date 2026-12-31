import QtQuick
import qs.components
import qs.config
import qs.services

// Disque ou lecteur CD d'une machine : origine, branchement, vitesse, sûreté et limites
Item {
    id: root
    property var machine: null
    property string current: ""         // emplacement (vda, sda…) ; vide : nouveau
    readonly property var drive: machine ? machine.storage.find(d => d.target === current) || null : null
    readonly property var volume: drive ? Virt.disks.find(d => d.key === drive.path) || null : null
    readonly property int size: volume && !drive.cd ? Math.ceil(volume.capacity / 1073741824) : 0
    readonly property bool busy: machine !== null && Virt.busy[machine.key] !== undefined
    signal saved(string name)           // « ? » : nouveau, emplacement encore inconnu

    property var before: Storage.blank
    property string origin: "new"       // nouveau disque : new | file | device | cd
    property string format: "qcow2"
    property bool full: false
    property string device: ""
    property bool first: false
    property string bus: "virtio"
    property string cache: ""
    property string io: ""
    property bool trim: true
    property bool zeroes: false
    property bool readonly: false
    property bool shared: false
    property bool raw: false            // XML affiché

    readonly property bool cd: drive ? drive.cd : origin === "cd"
    readonly property bool leads: drive !== null && drive.order === 1
    readonly property var form: ({
            bus: bus, cache: cache, io: io, trim: !cd && trim, zeroes: !cd && zeroes, readonly: cd || readonly, shared: !cd && shared,
            serial: serial.text.trim(), readMax: speed(readMax.text), writeMax: speed(writeMax.text), operations: operations.text.trim()
        })
    readonly property string isoPath: Virt.path(iso.text)
    readonly property bool changed: drive === null || (raw ? xml.text !== drive.raw : Storage.fields.some(k => form[k] !== before[k])
        || first !== leads || grow.text.trim() !== "" && Number(grow.text) !== size || cd && isoPath !== drive.path)
    readonly property string problem: {
        const f = form
        const rate = t => t === "" || Number(t.replace(",", ".")) > 0
        const whole = t => /^[1-9]\d*$/.test(t.trim())
        if (machine === null)
            return ""
        if (raw)
            return /^\s*<disk[\s>][^]*<\/disk>\s*$/.test(xml.text) ? "" : "Il faut un seul élément <disk>…</disk>"
        if (drive === null) {
            const taken = Virt.disks.some(d => d.store === "default" && d.name === fileName)
            const p = origin === "file" ? Virt.path(file.text) : origin === "cd" ? isoPath : ""
            const start = origin === "new" && !whole(amount.text) ? "Taille en Go : 20 par exemple"
                : origin === "new" && !/^[a-zA-Z0-9][a-zA-Z0-9 _.-]*$/.test(name.text.trim()) ? "Nom du disque : lettres sans accent, chiffres et tirets"
                : origin === "new" && taken ? "Il existe déjà un disque « " + fileName + " »"
                : origin === "file" && p === "" ? "Choisis un disque existant"
                : p !== "" && !p.startsWith("/") ? "Écris le chemin complet du fichier"
                : origin === "file" && machine.storage.some(d => d.path === p) ? "Ce disque est déjà branché à cette machine"
                : origin === "device" && device === "" ? "Choisis un disque de l’ordinateur" : ""
            if (start !== "")
                return start
        }
        return grow.text.trim() !== "" && !(whole(grow.text) && Number(grow.text) >= size) ? "Un disque peut seulement grandir : au moins " + size + " Go"
            : !rate(f.readMax) || !rate(f.writeMax) ? "Vitesse en Mo par seconde : 100 par exemple"
            : f.operations !== "" && !whole(f.operations) ? "Opérations par seconde : un nombre entier"
            : f.io === "native" && f.cache !== "none" && f.cache !== "directsync" ? "Les accès « native » demandent le cache « none » ou « directsync »"
            : f.readonly && !cd && f.bus === "sata" ? "Un disque SATA ne peut pas être en lecture seule : choisis virtio ou SCSI"
            : !/^[a-zA-Z0-9 _.-]{0,36}$/.test(f.serial) ? "Numéro de série : lettres, chiffres et tirets" : ""
    }
    readonly property bool waiting: drive !== null && machine.running && Storage.pending(drive)
    readonly property string fileName: name.text.trim().replace(/\.(qcow2|img|raw)$/, "") + (format === "qcow2" ? ".qcow2" : ".img")

    function speed(text) {
        return text.trim().replace(".", ",")
    }
    function load() {
        const f = drive || Object.assign({}, Storage.blank, { bus: "virtio", trim: true })
        before = f
        origin = "new"
        format = "qcow2"
        full = false
        device = ""
        raw = false
        first = leads
        bus = f.bus
        cache = f.cache
        io = f.io
        trim = f.trim
        zeroes = f.zeroes
        readonly = f.readonly
        shared = f.shared
        serial.text = f.serial
        readMax.text = f.readMax
        writeMax.text = f.writeMax
        operations.text = f.operations
        grow.text = ""
        amount.text = "20"
        file.text = ""
        iso.text = drive && drive.cd ? drive.path : ""
        xml.text = drive ? drive.raw : ""
        name.text = machine === null ? "" : freeName()
    }
    // machine-2, machine-3… : le premier nom libre
    function freeName() {
        const base = machine.name.normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/[^a-zA-Z0-9]+/g, "-").replace(/^-+|-+$/g, "") || "disque"
        let n = 2
        while (Virt.disks.some(d => d.name.replace(/\.[^.]+$/, "") === base + "-" + n))
            n++
        return base + "-" + n
    }
    function start(value) {
        origin = value
        // Un lecteur CD ne se branche pas en virtio
        if (value === "cd" && bus === "virtio")
            bus = "scsi"
        else if (value !== "cd" && before.bus === "virtio")
            bus = "virtio"
        if (value === "device")
            cache = "none"
    }
    function submit() {
        if (machine === null || problem !== "" || busy || !changed)
            return
        if (drive === null) {
            const from = { kind: origin, name: fileName, size: amount.text.trim(), format: format, full: full, path: origin === "file" ? Virt.path(file.text) : origin === "device" ? device : isoPath }
            Virt.storage(machine, "Ajout du disque…", Storage.add(machine, form, from, first), origin === "cd" ? "Lecteur ajouté" : "Disque ajouté" + (origin === "new" ? " : il reste à le formater dans la machine" : ""), () => saved("?"))
            return
        }
        if (raw) {
            const target = Virt.find(xml.text, /<target [^>]*dev='([^']+)'/) || current
            Virt.storage(machine, "Réglage du disque…", ["define-disk " + current + "\n" + xml.text.trim()], "Disque enregistré", () => saved(target))
            return
        }
        const target = bus !== drive.bus ? Storage.freeTarget(machine, bus, drive.target) : drive.target
        const change = { size: grow.text.trim() !== "" && Number(grow.text) !== size ? grow.text.trim() : "", iso: cd && isoPath !== drive.path ? isoPath : null }
        Virt.storage(machine, "Réglage du disque…", Storage.edit(machine, drive, form, change, first && !leads), cd ? "Lecteur enregistré" : "Disque enregistré" + (change.size !== "" ? " : agrandis aussi la partition dans la machine" : ""), () => saved(target))
    }

    FormScroll {
        anchors.top: parent.top
        anchors.bottom: footer.top
        anchors.bottomMargin: 10
        width: parent.width

        // État du moment
        CutRect {
            width: parent.width
            height: 44
            radius: 10
            visible: root.drive !== null
            color: Theme.lacquer

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.right: actions.left
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideMiddle
                text: root.drive === null ? "" : root.drive.path === "" ? "Lecteur vide" : (root.volume && !root.cd ? Virt.size(root.volume.used) + " occupés sur " + Virt.size(root.volume.capacity) + "   " : "") + root.drive.format + "   " + root.drive.path
                color: Theme.textColor
                font.family: Theme.monoFont
                font.pixelSize: 11
            }
            Row {
                id: actions
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6
                enabled: !root.busy

                Chip {
                    text: "XML"
                    selected: root.raw
                    onClicked: root.raw = !root.raw
                }
                ConfirmChip {
                    label: root.cd ? "Retirer le lecteur" : "Retirer"
                    question: root.cd ? "Confirmer" : "Confirmer (fichier gardé)"
                    onConfirmed: Virt.storage(root.machine, "Retrait…", ["remove-disk " + root.current], root.cd ? "Lecteur retiré" : "Disque débranché ; son fichier reste dans l’onglet Disques", () => root.saved(""))
                }
            }
        }
        FormNote {
            width: parent.width
            visible: root.raw
            text: "Toutes les options de QEMU que libvirt connaît se règlent ici ; elles sont vérifiées avant d’être enregistrées."
        }
        TextBox {
            id: xml
            width: parent.width
            height: 250
            visible: root.raw
        }

        // Origine d'un nouveau disque
        Choice {
            visible: root.drive === null
            options: [["new", "Nouveau disque"], ["file", "Disque existant"], ["device", "Clé ou disque réel"], ["cd", "Lecteur CD"]]
            value: root.origin
            onChosen: value => root.start(value)
        }
        Row {
            width: parent.width
            spacing: 16
            visible: root.drive === null && root.origin === "new"

            LabeledField {
                id: name
                width: parent.width - 130 - kinds.width - 32
                title: "Nom du disque"
                onAccepted: root.submit()
            }
            LabeledField {
                id: amount
                width: 130
                title: "Taille (Go)"
                onAccepted: root.submit()
            }
            LabeledChoice {
                id: kinds
                title: "Format"
                options: [["qcow2", "qcow2"], ["raw", "raw"]]
                value: root.format
                onChosen: value => root.format = value
            }
        }
        FormNote {
            width: parent.width
            visible: root.drive === null && root.origin === "new"
            text: root.format === "qcow2" ? "qcow2 : ne prend que la place utilisée, et permet les instantanés." : "raw : un peu plus rapide, mais pas d’instantanés."
        }
        Row {
            width: parent.width
            spacing: 10
            visible: root.drive === null && root.origin === "file"

            LabeledField {
                id: file
                width: parent.width - browse.width - 10
                title: "Fichier du disque (qcow2, raw, vmdk, vdi…)"
                placeholder: "/chemin/du/disque.qcow2"
                onAccepted: root.submit()
            }
            ActionButton {
                id: browse
                anchors.bottom: parent.bottom
                text: "Parcourir"
                onClicked: Virt.pick(path => file.text = path)
            }
        }
        Flow {
            width: parent.width
            spacing: 6
            visible: root.drive === null && (root.origin === "file" && free.count > 0 || root.origin === "device")

            Repeater {
                id: free
                model: root.drive === null && root.origin === "file" ? Virt.disks.filter(d => !d.iso && d.users.length === 0 && d.children.length === 0) : []

                Chip {
                    required property var modelData
                    text: modelData.name + "  ·  " + Virt.size(modelData.capacity)
                    selected: file.text === modelData.key
                    onClicked: file.text = modelData.key
                }
            }
            Repeater {
                model: root.drive === null && root.origin === "device" ? Virt.hostDisks : []

                Chip {
                    required property var modelData
                    text: modelData.name + "  ·  " + Virt.size(modelData.size)
                    selected: root.device === modelData.path
                    onClicked: root.device = modelData.path
                }
            }
        }
        FormNote {
            width: parent.width
            visible: root.drive === null && root.origin === "device"
            color: Virt.hostDisks.length > 0 ? Theme.gold : Theme.mutedColor
            text: Virt.hostDisks.length > 0 ? "La machine écrit directement dessus. Ne l’ouvre pas en même temps sur l’ordinateur : son contenu serait abîmé."
                : "Aucun disque libre. Branche une clé ou un disque, puis éjecte-le dans ton gestionnaire de fichiers sans le débrancher."
        }
        Row {
            width: parent.width
            spacing: 10
            visible: root.cd && !root.raw

            LabeledField {
                id: iso
                width: parent.width - browseIso.width - eject.width - 20
                title: "Image ISO"
                placeholder: "vide"
                onAccepted: root.submit()
            }
            ActionButton {
                id: browseIso
                anchors.bottom: parent.bottom
                text: "Parcourir"
                onClicked: Virt.pick(path => iso.text = path)
            }
            ActionButton {
                id: eject
                anchors.bottom: parent.bottom
                text: "Éjecter"
                enabled: iso.text !== ""
                onClicked: iso.text = ""
            }
        }

        // Branchement
        Row {
            width: parent.width
            spacing: 32
            visible: !root.raw

            LabeledChoice {
                title: "Branchement"
                options: (root.cd ? [] : [["virtio", "virtio"]]).concat([["scsi", "SCSI"], ["usb", "USB"]], root.machine && root.machine.arch !== "aarch64" ? [["sata", "SATA"]] : [],
                    ["virtio", "scsi", "usb", "sata", ""].includes(root.before.bus) ? [] : [[root.before.bus, root.before.bus]], root.before.bus === "sata" && root.machine.arch === "aarch64" ? [["sata", "SATA"]] : [])
                value: root.bus
                onChosen: value => root.bus = value
            }
            LabeledField {
                id: grow
                width: 170
                visible: root.drive !== null && !root.cd && root.volume !== null
                title: "Agrandir à (Go)"
                placeholder: root.size + " aujourd’hui"
                onAccepted: root.submit()
            }
            LabeledField {
                id: serial
                width: 170
                title: "Numéro de série"
                placeholder: "aucun"
                onAccepted: root.submit()
            }
        }
        Column {
            width: parent.width
            spacing: 14
            visible: !root.cd && !root.raw

            Row {
                spacing: 32

                LabeledChoice {
                    title: "Cache"
                    options: [["", "Auto"], ["none", "none"], ["writeback", "writeback"], ["writethrough", "writethrough"], ["directsync", "directsync"], ["unsafe", "unsafe"]]
                    value: root.cache
                    onChosen: value => root.cache = value
                }
            }
            FormNote {
                width: parent.width
                color: root.cache === "unsafe" ? Theme.gold : Theme.mutedColor
                text: ({ "": "Le choix de QEMU : writeback.", none: "Sans la mémoire de l’ordinateur : régulier, bon choix pour un disque très sollicité.", writeback: "Rapide ; la machine décide quand tout doit être écrit.",
                        writethrough: "Chaque écriture attend le disque : sûr et lent.", directsync: "Sans mémoire, et chaque écriture attend : le plus sûr, le plus lent.", unsafe: "Le plus rapide, mais une coupure de courant peut détruire le disque." })[root.cache] || ""
            }
            LabeledChoice {
                title: "Accès au fichier"
                options: [["", "Auto"], ["threads", "threads"], ["native", "native"], ["io_uring", "io_uring"]]
                value: root.io
                onChosen: value => root.io = value
            }
            Row {
                width: parent.width
                spacing: 16

                LabeledField {
                    id: readMax
                    width: (parent.width - 32) / 3
                    title: "Lecture maximale (Mo/s)"
                    placeholder: "sans limite"
                    onAccepted: root.submit()
                }
                LabeledField {
                    id: writeMax
                    width: (parent.width - 32) / 3
                    title: "Écriture maximale (Mo/s)"
                    placeholder: "sans limite"
                    onAccepted: root.submit()
                }
                LabeledField {
                    id: operations
                    width: (parent.width - 32) / 3
                    title: "Opérations par seconde"
                    placeholder: "sans limite"
                    onAccepted: root.submit()
                }
            }
        }
        Grid {
            id: switches
            readonly property real cell: (parent.width - 32) / 2
            width: parent.width
            columns: 2
            columnSpacing: 32
            visible: !root.raw

            SettingRow {
                width: switches.cell
                height: 46
                line: false
                visible: !root.cd
                title: "Rendre la place libérée (TRIM)"
                detail: "« fstrim -av » dans la machine allège le fichier"
                on: root.trim
                onToggled: root.trim = !root.trim
            }
            SettingRow {
                width: switches.cell
                height: 46
                line: false
                title: "Démarrer dessus en premier"
                detail: root.leads ? "Choisis-en un autre pour changer" : "Les autres restent essayés ensuite"
                on: root.first
                available: !root.leads
                onToggled: root.first = !root.first
            }
            SettingRow {
                width: switches.cell
                height: 46
                line: false
                visible: !root.cd
                title: "Repérer les zéros"
                detail: "N’écrit pas les zones vides"
                on: root.zeroes
                onToggled: root.zeroes = !root.zeroes
            }
            SettingRow {
                width: switches.cell
                height: 46
                line: false
                visible: !root.cd
                title: "Lecture seule"
                detail: "La machine ne peut rien y écrire"
                on: root.readonly
                onToggled: root.readonly = !root.readonly
            }
            SettingRow {
                width: switches.cell
                height: 46
                line: false
                visible: !root.cd
                title: "Partagé entre machines"
                detail: "Seulement en raw, avec un système prévu pour"
                on: root.shared
                onToggled: root.shared = !root.shared
            }
            SettingRow {
                width: switches.cell
                height: 46
                line: false
                visible: root.drive === null && root.origin === "new"
                title: "Réserver toute la place"
                detail: "Plus régulier, prend la taille entière d’un coup"
                on: root.full
                onToggled: root.full = !root.full
            }
        }
    }

    FormFooter {
        id: footer
        anchors.bottom: parent.bottom
        width: parent.width
        text: root.busy ? Virt.busy[root.machine.key] : root.problem !== "" ? root.problem : Virt.message !== "" ? Virt.message
            : root.waiting ? "Certains réglages attendent une extinction complète de la machine." : !root.changed ? "Rien n’est encore modifié"
            : root.shared && !root.before.shared ? "Un système de fichiers ordinaire (ext4, btrfs) monté par deux machines à la fois est vite détruit. Pour échanger des fichiers : dossier partagé." : ""
        tone: root.problem !== "" || Virt.failed && Virt.message !== "" ? Theme.vermilion : (root.changed || root.waiting) && Virt.message === "" ? Theme.gold : Theme.mutedColor
        cancel: "Retour"
        action: root.busy ? "En cours…" : root.drive === null ? "Ajouter" : "Appliquer"
        ready: root.problem === "" && !root.busy && root.changed
        onCancelled: Virt.back()
        onSubmitted: root.submit()
    }
}
