import QtQuick
import qs.components
import qs.config
import qs.services

// Nouvelle machine, depuis une ISO d'installation ou un disque déjà prêt
Item {
    id: root
    property string network: "default"
    property string arch: ""
    property bool fast: true
    readonly property bool busy: Virt.busy.new !== undefined
    readonly property var ability: Virt.abilities.find(a => a.arch === arch) || null
    readonly property bool ready: /\.(qcow2|img|raw)$/i.test(source.text.trim())
    readonly property string problem: {
        const n = t => Number(t.replace(",", "."))
        return source.text.trim() === "" ? "Choisis une image ISO, ou un disque qcow2 / img / raw"
            : !/\.(iso|qcow2|img|raw)$/i.test(source.text.trim()) ? "Fichier attendu : .iso, .qcow2, .img ou .raw"
            : !/^[a-zA-Z0-9][a-zA-Z0-9_.+-]*$/.test(name.text.trim()) ? "Donne un nom, sans espace ni accent"
            : Virt.machines.some(m => m.name === name.text.trim()) ? "Ce nom est déjà pris"
            : !(n(memory.text) >= 0.25) ? "Mémoire en Go : 4 par exemple"
            : !/^[1-9]\d*$/.test(cores.text.trim()) ? "Nombre de cœurs : 4 par exemple"
            : !/^[1-9]\d*$/.test(disk.text.trim()) ? "Taille du disque en Go : 40 par exemple" : ""
    }

    function load() {
        source.text = ""
        name.text = ""
        memory.text = VirtConfig.memory
        cores.text = VirtConfig.cores
        disk.text = VirtConfig.disk
        network = Virt.networks.some(n => n.name === "default") || Virt.networks.length === 0 ? "default" : Virt.networks[0].name
        arch = Virt.hostArch
        fast = ability !== null && ability.fast
    }
    Component.onCompleted: load()
    Connections {
        target: Virt
        function onViewChanged() {
            // Un formulaire commencé reste en place si on a seulement fermé le panneau
            if (Virt.view === "new")
                root.load()
        }
        function onAbilitiesChanged() {
            root.arch = Virt.hostArch
            root.fast = root.ability !== null && root.ability.fast
        }
    }
    // Propose un nom d'après le fichier
    function choose(path) {
        source.text = path
        if (name.text.trim() === "")
            name.text = path.split("/").pop().replace(/\.[^.]+$/, "").toLowerCase().replace(/[^a-z0-9]+/g, "-").split("-").slice(0, 3).join("-").replace(/^-|-$/g, "")
    }
    function submit() {
        if (problem !== "" || busy)
            return
        Virt.create({ name: name.text.trim(), source: Virt.path(source.text), memory: Math.round(Number(memory.text.replace(",", ".")) * 1024), cores: cores.text.trim(), disk: disk.text.trim(), network: network, arch: arch, fast: fast }, Virt.back)
    }

    Column {
        width: parent.width
        spacing: 18

        Row {
            width: parent.width
            spacing: 10

            LabeledField {
                id: source
                width: parent.width - browse.width - 10
                title: "Image ISO d’installation, ou disque déjà prêt"
                placeholder: "~/Téléchargements/Fedora-Workstation-Live-aarch64.iso"
                onAccepted: root.submit()
            }
            ActionButton {
                id: browse
                anchors.bottom: parent.bottom
                text: "Parcourir"
                onClicked: Virt.pick(root.choose)
            }
        }
        // ISO déjà copiées
        Flow {
            width: parent.width
            spacing: 6
            visible: isos.count > 0

            Repeater {
                id: isos
                model: Virt.disks.filter(d => d.iso)

                Chip {
                    required property var modelData
                    text: modelData.name
                    selected: source.text === modelData.key
                    onClicked: root.choose(modelData.key)
                }
            }
        }
        Row {
            width: parent.width
            spacing: 16

            LabeledField {
                id: name
                width: parent.width - 3 * 116 - 48
                title: "Nom"
                placeholder: "fedora"
                onAccepted: root.submit()
            }
            LabeledField {
                id: memory
                width: 116
                title: "Mémoire (Go)"
                onAccepted: root.submit()
            }
            LabeledField {
                id: cores
                width: 116
                title: "Cœurs"
                onAccepted: root.submit()
            }
            LabeledField {
                id: disk
                width: 116
                title: "Disque (Go)"
                onAccepted: root.submit()
            }
        }
        Column {
            width: parent.width
            spacing: 7

            FormLabel {
                text: "Réseau"
            }
            Flow {
                width: parent.width
                spacing: 6

                Repeater {
                    model: Virt.networks

                    Chip {
                        required property var modelData
                        text: modelData.name + (modelData.active ? "" : " (arrêté)")
                        selected: root.network === modelData.name
                        onClicked: root.network = modelData.name
                    }
                }
            }
        }
        Column {
            width: parent.width
            spacing: 7
            visible: Virt.abilities.length > 1

            FormLabel {
                text: "Processeur du système à installer"
            }
            Choice {
                options: Virt.abilities.map(a => [a.arch, a.arch === "aarch64" ? "ARM" : "x86 (Intel, AMD)"])
                value: root.arch
                onChosen: value => {
                    root.arch = value
                    root.fast = root.ability.fast
                }
            }
        }
        Column {
            width: parent.width
            spacing: 7

            FormLabel {
                text: "Vitesse"
            }
            Choice {
                options: (root.ability && root.ability.fast ? [["fast", "Accéléré"]] : []).concat([["slow", "Émulé, très lent"]])
                value: root.fast ? "fast" : "slow"
                onChosen: value => root.fast = value === "fast"
            }
            Text {
                width: parent.width
                wrapMode: Text.WordWrap
                text: root.ability && root.ability.fast ? "Si l’écran reste vide en mode accéléré, recrée la machine en émulé : ça permet de savoir si le blocage vient du processeur."
                    : root.arch !== Virt.hostArch ? "Ton processeur est différent : chaque instruction doit être traduite." : "L’accélération KVM n’est pas disponible sur cet ordinateur."
                color: Theme.mutedColor
                font.family: Theme.fontFamily
                font.pixelSize: Theme.smallFontSize
            }
        }
    }

    FormFooter {
        anchors.bottom: parent.bottom
        width: parent.width
        text: root.busy ? Virt.busy.new : Virt.message !== "" ? Virt.message : source.text !== "" && root.problem !== "" ? root.problem
            : "Un fichier de ton dossier personnel sera copié dans les disques de libvirt, qui n’a pas le droit d’y entrer."
        tone: Virt.failed && Virt.message !== "" || source.text !== "" && root.problem !== "" ? Theme.vermilion : Theme.mutedColor
        action: root.busy ? "En cours…" : root.ready ? "Créer" : "Créer et installer"
        ready: root.problem === "" && !root.busy
        onCancelled: Virt.back()
        onSubmitted: root.submit()
    }
}
