import QtQuick
import qs.components
import qs.config
import qs.services

// Fichiers de disque, hors de toute machine : créer, copier ou convertir, importer, exporter.
// Virt.target = { mode: create | copy | import | export, disk }
Item {
    id: root
    readonly property bool shown: Virt.view === "volume" && Virt.target !== null
    readonly property string mode: shown ? Virt.target.mode : ""
    readonly property var disk: shown && Virt.target.disk ? Virt.disks.find(d => d.key === Virt.target.disk.key) || Virt.target.disk : null
    readonly property string key: disk ? disk.key : "volume"
    readonly property bool busy: shown && Virt.busy[key] !== undefined
    property string format: "qcow2"
    property bool full: false
    property bool light: false          // nouveau disque fondé sur un autre
    property string base: ""
    property string after: "keep"       // copie : keep | use | swap

    readonly property var endings: ({ qcow2: ".qcow2", raw: ".img", vmdk: ".vmdk", vdi: ".vdi", vhdx: ".vhdx", vpc: ".vhd" })
    readonly property string fileName: name.text.trim().replace(/\.(qcow2|img|raw|vmdk|vdi|vhdx?)$/i, "") + endings[light && mode === "create" ? "qcow2" : format]
    readonly property var bases: Virt.disks.filter(d => !d.iso)
    readonly property var running: disk ? Virt.machines.filter(m => m.running && disk.users.includes(m.name)).map(m => m.name) : []
    readonly property string folder: Virt.path(place.text).replace(/(.)\/+$/, "$1")
    readonly property string problem: !shown ? ""
        : mode === "import" && Virt.path(source.text) === "" ? "Choisis le fichier à importer"
        : !/^[a-zA-Z0-9][a-zA-Z0-9 _.-]*$/.test(name.text.trim()) ? "Nom : lettres sans accent, chiffres et tirets"
        : mode !== "export" && Virt.disks.some(d => d.name === fileName && d.store === (mode === "copy" ? disk.store : "default")) ? "Il existe déjà un disque « " + fileName + " »"
        : mode === "create" && !/^[1-9]\d*$/.test(amount.text.trim()) ? "Taille en Go : 20 par exemple"
        : mode === "create" && light && base === "" ? "Choisis le disque de départ"
        : mode === "create" && light && Number(amount.text) * 1073741824 < (bases.find(d => d.key === base) || { capacity: 0 }).capacity ? "Au moins aussi grand que le disque de départ"
        : mode === "export" && !folder.startsWith("/") ? "Écris le chemin complet du dossier"
        : running.length > 0 ? "Éteins d’abord « " + running[0] + " » : elle écrit sur ce disque" : ""

    function load() {
        const stem = disk ? disk.name.replace(/\.[^.]+$/, "") : ""
        format = disk && mode === "copy" && disk.format === "raw" ? "raw" : "qcow2"
        full = false
        light = mode === "create" && disk !== null
        base = disk ? disk.key : ""
        after = "keep"
        source.text = ""
        place.text = "~"
        amount.text = disk ? String(Math.max(1, Math.ceil(disk.capacity / 1073741824))) : "20"
        name.text = mode === "copy" ? stem + "-copie" : mode === "create" ? stem === "" ? "disque" : stem + "-leger" : stem
    }
    Component.onCompleted: if (shown) load()
    Connections {
        target: Virt
        function onViewChanged() {
            if (Virt.view === "volume")
                Qt.callLater(root.load)
        }
    }
    function submit() {
        if (problem !== "" || busy)
            return
        const thin = full ? "full" : "thin"
        if (mode === "create")
            Virt.volume(key, "Création…", ["create", fileName, amount.text.trim(), light ? "qcow2" : format, thin].concat(light ? [base] : []), fileName + " créé", Virt.back)
        else if (mode === "copy")
            Virt.volume(key, "Copie du disque…", ["copy", disk.key, fileName, format, thin, after], after === "keep" ? fileName + " créé" : disk.users.join(", ") + " utilise maintenant " + fileName, Virt.back)
        else if (mode === "import")
            Virt.volume(key, "Import…", ["import", Virt.path(source.text), fileName, format], fileName + " importé", Virt.back)
        else
            Virt.volume(key, "Export…", ["export", disk.key, folder + "/" + fileName, format], "Exporté : " + folder + "/" + fileName, Virt.back)
    }

    FormScroll {
        anchors.top: parent.top
        anchors.bottom: footer.top
        anchors.bottomMargin: 10
        width: parent.width
        spacing: 18

        Row {
            width: parent.width
            spacing: 10
            visible: root.mode === "import"

            LabeledField {
                id: source
                width: parent.width - browse.width - 10
                title: "Fichier à importer : qcow2, raw, vmdk (VMware), vdi (VirtualBox), vhdx (Hyper-V)"
                placeholder: "~/Téléchargements/disque.vdi"
                onAccepted: root.submit()
                onTextChanged: if (root.mode === "import") name.text = text.split("/").pop().replace(/\.[^.]+$/, "").normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/[^a-zA-Z0-9_.-]+/g, "-").replace(/^-+/, "")
            }
            ActionButton {
                id: browse
                anchors.bottom: parent.bottom
                text: "Parcourir"
                onClicked: Virt.pick(path => source.text = path)
            }
        }
        Row {
            width: parent.width
            spacing: 10
            visible: root.mode === "export"

            LabeledField {
                id: place
                width: parent.width - browsePlace.width - 10
                title: "Dossier où l’enregistrer"
                onAccepted: root.submit()
            }
            ActionButton {
                id: browsePlace
                anchors.bottom: parent.bottom
                text: "Parcourir"
                onClicked: Virt.pick(path => place.text = path, "folder")
            }
        }
        Row {
            width: parent.width
            spacing: 16

            LabeledField {
                id: name
                width: parent.width - (amount.visible ? 166 : 0)
                title: "Nom (l’extension suit le format)"
                onAccepted: root.submit()
            }
            LabeledField {
                id: amount
                width: 150
                visible: root.mode === "create"
                title: "Taille (Go)"
                onAccepted: root.submit()
            }
        }
        LabeledChoice {
            visible: !(root.mode === "create" && root.light)
            title: "Format"
            options: [["qcow2", "qcow2"], ["raw", "raw"]].concat(root.mode === "export" ? [["vmdk", "vmdk"], ["vdi", "vdi"], ["vhdx", "vhdx"], ["vpc", "vhd"]] : [])
            value: root.format
            onChosen: value => root.format = value
        }

        // Disque fondé sur un autre
        SettingRow {
            width: parent.width
            height: 46
            line: false
            visible: root.mode === "create"
            title: "Partir d’un autre disque"
            detail: "N’enregistre que les différences : dix machines à partir d’une seule, presque sans place"
            on: root.light
            onToggled: root.light = !root.light
        }
        Flow {
            width: parent.width
            spacing: 6
            visible: root.mode === "create" && root.light

            Repeater {
                model: root.bases

                Chip {
                    required property var modelData
                    text: modelData.name
                    selected: root.base === modelData.key
                    onClicked: root.base = modelData.key
                }
            }
        }
        FormNote {
            width: parent.width
            visible: root.mode === "create" && root.light
            color: Theme.gold
            text: "Ne démarre plus de machine sur le disque de départ ensuite : le modifier abîmerait tous ceux qui en dépendent."
        }

        // Que devient l'ancien disque ?
        LabeledChoice {
            visible: root.mode === "copy" && root.disk !== null && root.disk.users.length > 0
            title: "Ensuite, " + (root.disk ? root.disk.users.join(", ") : "")
            options: [["keep", "garde l’ancien disque"], ["use", "passe à la copie"], ["swap", "passe à la copie, et l’ancien est effacé"]]
            value: root.after
            onChosen: value => root.after = value
        }
        FormNote {
            width: parent.width
            visible: root.mode === "copy"
            text: "La copie laisse de côté les zones vides : elle sert aussi à compacter un disque. Elle est complète, et ne garde pas les instantanés."
        }
        SettingRow {
            width: parent.width
            height: 46
            line: false
            visible: root.mode === "copy" || root.mode === "create" && !root.light
            title: "Réserver toute la place"
            detail: "Plus régulier, mais prend la taille entière d’un coup"
            on: root.full
            onToggled: root.full = !root.full
        }
    }

    FormFooter {
        id: footer
        anchors.bottom: parent.bottom
        width: parent.width
        text: root.busy ? Virt.busy[root.key] : root.problem !== "" ? root.problem : Virt.message !== "" ? Virt.message
            : root.after === "swap" && root.mode === "copy" ? "L’ancien disque sera effacé une fois la copie branchée." : ""
        tone: root.problem !== "" || Virt.failed && Virt.message !== "" ? Theme.vermilion : Virt.message === "" ? Theme.gold : Theme.mutedColor
        cancel: "Retour"
        action: root.busy ? "En cours…" : ({ create: "Créer", copy: "Copier", import: "Importer", export: "Exporter" })[root.mode] || ""
        ready: root.problem === "" && !root.busy
        onCancelled: Virt.back()
        onSubmitted: root.submit()
    }
}
