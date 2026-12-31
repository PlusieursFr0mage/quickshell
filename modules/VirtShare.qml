import QtQuick
import qs.components
import qs.config
import qs.services

// Dossier partagé entre l'ordinateur et une machine
Item {
    id: root
    property var machine: null
    property string current: ""         // nom du partage ; vide : nouveau
    readonly property var share: machine ? machine.shares.find(s => s.tag === current) || null : null
    readonly property bool busy: machine !== null && Virt.busy[machine.key] !== undefined
    readonly property bool plain: share === null || share.driver === "virtiofs"
    signal saved(string name)

    property var before: ({})
    property bool readonly: false
    property bool xattr: false
    property string cache: ""
    property bool raw: false            // XML affiché
    // Le nom suit le dossier tant qu'on n'y a pas touché
    property string proposed: ""

    readonly property var form: ({ path: Virt.path(folder.text).replace(/(.)\/+$/, "$1"), tag: tag.text.trim(), readonly: readonly, cache: cache, xattr: xattr })
    readonly property bool changed: share === null || (raw ? xml.text !== share.raw : Object.keys(form).some(k => form[k] !== before[k]))
    readonly property string problem: {
        const f = form
        return machine === null ? "" : !Virt.sharing && share === null ? "Il manque « virtiofsd », le programme qui partage les dossiers"
            : raw && !/^\s*<filesystem[\s>][^]*<\/filesystem>\s*$/.test(xml.text) ? "Il faut un seul élément <filesystem>…</filesystem>"
            : raw ? ""
            : f.path === "" ? "Choisis le dossier à partager"
            : !f.path.startsWith("/") ? "Écris le chemin complet du dossier : ~/Partage par exemple"
            : f.path === "/" ? "Partage un dossier précis, pas tout l’ordinateur"
            : !/^[a-zA-Z0-9][a-zA-Z0-9_.-]{0,34}$/.test(f.tag) ? "Nom du partage : lettres sans accent, chiffres et tirets"
            : machine.shares.some(s => s.tag === f.tag && s.tag !== current) ? "Un dossier porte déjà ce nom dans cette machine" : ""
    }
    readonly property bool waiting: share !== null && machine.running && Storage.sharePending(share)
    readonly property bool wide: form.path === personal || form.path === "/home"
    readonly property string personal: Virt.path("~/").replace(/\/$/, "")

    function load() {
        before = share || { path: "", tag: "", readonly: false, cache: "", xattr: false }
        proposed = ""
        folder.text = before.path
        tag.text = before.tag
        readonly = before.readonly
        cache = before.cache
        xattr = before.xattr
        raw = !plain
        xml.text = share ? share.raw : ""
    }
    function propose() {
        if (share !== null || tag.text !== proposed)
            return
        // Lu dans le champ : les propriétés qui en dépendent n'ont pas encore suivi
        proposed = Virt.path(folder.text).replace(/\/+$/, "").split("/").pop().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/[^a-zA-Z0-9]+/g, "-").replace(/^-+|-+$/g, "").toLowerCase().slice(0, 30)
        tag.text = proposed
    }
    function submit() {
        if (machine === null || problem !== "" || busy || !changed)
            return
        const name = raw ? Virt.find(xml.text, /<target dir='([^']+)'/) || current : form.tag
        Virt.storage(machine, "Partage du dossier…", raw ? ["define-fs " + current + "\n" + xml.text.trim()] : Storage.share(share, form), share ? "Partage enregistré" : "Dossier partagé avec " + machine.name, () => saved(name))
    }

    FormScroll {
        anchors.top: parent.top
        anchors.bottom: footer.top
        anchors.bottomMargin: 10
        width: parent.width

        // Programme absent
        CutRect {
            width: parent.width
            height: 48
            radius: 10
            visible: !Virt.sharing
            color: Theme.lacquer

            Text {
                x: 14
                anchors.verticalCenter: parent.verticalCenter
                text: "Il manque « virtiofsd » sur l’ordinateur."
                color: Theme.gold
                font.family: Theme.fontFamily
                font.pixelSize: 12
            }
            Chip {
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: "Installer"
                onClicked: Virt.installSharing()
            }
        }

        Row {
            width: parent.width
            spacing: 10
            visible: !root.raw

            LabeledField {
                id: folder
                width: parent.width - browse.width - 10
                title: "Dossier de l’ordinateur (créé s’il n’existe pas)"
                placeholder: "~/Partage"
                onTextChanged: root.propose()
                onAccepted: root.submit()
            }
            ActionButton {
                id: browse
                anchors.bottom: parent.bottom
                text: "Parcourir"
                onClicked: Virt.pick(path => folder.text = path, "folder")
            }
        }
        FormNote {
            width: parent.width
            visible: root.wide && !root.raw
            color: Theme.gold
            text: "C’est tout ton dossier personnel : la machine pourra lire et modifier tes mots de passe, tes clés et tes réglages."
        }
        Row {
            width: parent.width
            spacing: 32
            visible: !root.raw

            LabeledField {
                id: tag
                width: (parent.width - 32) / 2
                title: "Nom du partage, vu par la machine"
                placeholder: "partage"
                onAccepted: root.submit()
            }
            LabeledChoice {
                title: "Mémoire tampon dans la machine"
                options: [["", "Automatique"], ["always", "Rapide"], ["none", "Aucune"]]
                value: root.cache
                onChosen: value => root.cache = value
            }
        }
        FormNote {
            width: parent.width
            visible: !root.raw && root.cache === "always"
            text: "Plus rapide, mais un fichier modifié côté ordinateur peut mettre du temps à changer dans la machine."
        }
        Row {
            width: parent.width
            spacing: 32
            visible: !root.raw

            SettingRow {
                width: (parent.width - 32) / 2
                height: 46
                line: false
                title: "Lecture seule"
                detail: "La machine lit sans pouvoir modifier"
                on: root.readonly
                onToggled: root.readonly = !root.readonly
            }
            SettingRow {
                width: (parent.width - 32) / 2
                height: 46
                line: false
                title: "Attributs étendus"
                detail: "Étiquettes et droits fins (ACL, SELinux)"
                on: root.xattr
                onToggled: root.xattr = !root.xattr
            }
        }

        // Dans la machine
        Column {
            width: parent.width
            spacing: 6
            visible: !root.raw && (root.share !== null || root.form.tag !== "")

            FormLabel {
                text: "Dans la machine, en administrateur (« su - » ou « sudo -i ») :"
            }
            Repeater {
                model: root.form.tag === "" ? [] : [["Une fois", "mount -t virtiofs " + root.form.tag + " /mnt"], ["Pour toujours", Storage.mountCommand({ tag: root.form.tag, driver: "virtiofs" })]]

                CutRect {
                    id: line
                    required property var modelData
                    width: parent.width
                    height: 36
                    radius: 9
                    color: Theme.lacquer

                    Text {
                        id: when
                        x: 12
                        width: 84
                        anchors.verticalCenter: parent.verticalCenter
                        text: line.modelData[0]
                        color: Theme.mutedColor
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.smallFontSize
                    }
                    Text {
                        anchors.left: when.right
                        anchors.right: grab.left
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: line.modelData[1]
                        color: Theme.textColor
                        font.family: Theme.monoFont
                        font.pixelSize: 11
                    }
                    Chip {
                        id: grab
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Copier"
                        onClicked: Virt.copy(line.modelData[1])
                    }
                }
            }
            FormNote {
                width: parent.width
                text: "L’administrateur de la machine a tous les droits dans ce dossier. Les fichiers gardent leur propriétaire : même numéro d’utilisateur des deux côtés (1000 d’habitude), et tout s’ouvre partout."
            }
        }

        TextBox {
            id: xml
            width: parent.width
            height: 210
            visible: root.raw
        }
        Row {
            spacing: 6
            visible: root.share !== null

            Chip {
                visible: root.plain
                text: "Tous les réglages (XML)"
                selected: root.raw
                onClicked: root.raw = !root.raw
            }
            ConfirmChip {
                enabled: !root.busy
                label: "Ne plus partager"
                question: "Confirmer (fichiers gardés)"
                onConfirmed: Virt.storage(root.machine, "Retrait du partage…", ["remove-fs " + root.current], "Dossier retiré de la machine ; ses fichiers sont toujours là", () => root.saved(""))
            }
        }
    }

    FormFooter {
        id: footer
        anchors.bottom: parent.bottom
        width: parent.width
        text: root.busy ? Virt.busy[root.machine.key] : root.problem !== "" ? root.problem : Virt.message !== "" ? Virt.message
            : root.waiting ? "Éteins complètement la machine puis rallume-la pour qu’elle voie ces réglages." : !root.changed ? "Rien n’est encore modifié"
            : root.share === null && root.machine && root.machine.running && root.machine.shares.length === 0 ? "Premier partage : la machine le verra après une extinction complète." : ""
        tone: root.problem !== "" && root.form.path !== "" || Virt.failed && Virt.message !== "" ? Theme.vermilion : (root.changed || root.waiting) && Virt.message === "" && root.problem === "" ? Theme.gold : Theme.mutedColor
        cancel: "Retour"
        action: root.busy ? "En cours…" : root.share === null ? "Partager" : "Appliquer"
        ready: root.problem === "" && !root.busy && root.changed
        onCancelled: Virt.back()
        onSubmitted: root.submit()
    }
}
