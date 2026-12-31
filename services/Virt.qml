pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.config

// Machines virtuelles de libvirt, par ses commandes officielles (virsh, virt-install, virt-xml).
// Raccourci : qs ipc call virt toggle
Singleton {
    id: root
    readonly property string uri: VirtConfig.uri

    // ── Panneau ──

    readonly property bool watched: DockPanel.name === "virt" && DockState.shown
    property int page: 0            // machines, disques, réseaux
    property string view: ""        // "" | new | edit | nics | storage | net | volume : grande page, le panneau s'élargit
    property var target: null       // machine ou réseau modifié
    property string selectedKey: "" // ligne dépliée
    property bool picking: false    // sélecteur de fichier ouvert
    property string wantedName: ""  // à déplier dès qu'elle apparaît

    function show(name, what) {
        message = ""
        target = what
        view = name
    }
    property string section: "disk"          // page des disques : onglet ouvert d'abord, disk ou share
    function openStorage(m, what) {
        section = what
        show("storage", m)
    }
    function back() {
        view = ""
        target = null
    }
    onWatchedChanged: if (watched) refresh(true)
    onPageChanged: if (page === 1) refresh(true)

    // Panneau fermé, le dock compte les machines allumées sans réveiller libvirt, qui s'endort
    // quand il n'a rien à faire
    property int activeCount: 0
    Process {
        id: counter
        command: ["pgrep", "-fc", "^/usr/(bin|libexec)/qemu-[^ ]+ -name guest="]
        stdout: StdioCollector {
            onStreamFinished: root.activeCount = Number(text) || 0
        }
    }
    Timer {
        interval: 15000
        running: !root.watched
        repeat: true
        triggeredOnStart: true
        onTriggered: counter.running = true
    }

    // ── État ──

    property string problem: "loading"      // "" | loading | missing | stopped | denied
    property string version: ""
    property string serverError: ""
    property var machines: []
    property var disks: []
    property var networks: []
    property var hostCards: []              // cartes et ponts de l'ordinateur : [{ name, kind }]
    property var stores: []                 // réserves de disques
    property var hostDisks: []              // disques et clés de l'ordinateur dont il ne se sert pas
    property bool sharing: true             // virtiofsd présent : dossiers partagés possibles
    readonly property bool usable: problem === ""
    readonly property int runningCount: machines.filter(m => m.running).length

    property string message: ""
    property bool failed: false

    function tell(text, isError) {
        message = text
        failed = isError === true
        fade.interval = failed ? 14000 : 5000
        fade.restart()
    }
    Timer {
        id: fade
        onTriggered: root.message = ""
    }

    // ── Lecture ──

    function script(name) {
        return ["sh", Quickshell.shellPath("lib/virt/" + name + ".sh"), uri]
    }
    // Numéro de la lecture en cours, et de la dernière terminée : dit si un changement est déjà visible
    property int reads: 0
    property int lastRead: 0
    // deep : relit aussi le contenu des réserves de disques
    function refresh(deep) {
        if (deep)
            reader.deep = true
        if (reader.running)
            reader.again = true
        else
            reader.start()
    }
    Process {
        id: reader
        property bool again: false
        property bool deep: false
        function start() {
            command = root.script("read").concat(deep ? ["refresh"] : [])
            deep = false
            root.reads++
            running = true
        }
        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
        onExited: {
            if (again) {
                again = false
                Qt.callLater(start)
            }
        }
    }

    function parse(text) {
        if (text === "missing") {
            problem = "missing"
            return
        }
        if (text.startsWith("error\n")) {
            serverError = text.slice(6).trim().replace(/^error: failed to connect to the hypervisor\n/, "").replace(/^error: /, "")
            problem = /authenticat|permission denied|access denied|polkit/i.test(serverError) ? "denied" : "stopped"
            machines = []
            activeCount = 0
            return
        }
        const part = text.split("\x1e")
        const ids = i => (part[i] || "").split("\n").map(l => l.trim()).filter(l => l !== "")
        const states = {}
        let name = ""
        for (const line of (part[2] || "").split("\n")) {
            let m
            if ((m = line.match(/^Domain: '(.*)'$/)))
                name = m[1]
            else if ((m = line.match(/state\.state=(\d+)/)))
                states[name] = Number(m[1])
        }
        const addresses = {}
        for (const block of (part[5] || "").split("@").slice(1))
            addresses[block.slice(0, 36)] = addressesOf(block.slice(36))

        lastRead = reads
        version = [(part[0].match(/hypervisor: (.*)/) || [])[1], (part[0].match(/Using library: (.*)/) || [])[1]].filter(t => t).join(" · ")
        const auto = ids(3)
        const saved = ids(4)
        const live = {}
        for (const x of blocks(part[11], "domain"))
            live[find(x, /<uuid>([^<]+)/)] = x
        const list = blocks(part[1], "domain").map(x => machineOf(x, states, auto, saved, addresses, live)).sort((a, b) => a.name.localeCompare(b.name))
        disks = disksOf(part[10] || "", list)
        const actives = ids(7)
        const autoNets = ids(8)
        const kept = {}
        for (const x of blocks(part[12], "network"))
            kept[find(x, /<uuid>([^<]+)/)] = x
        networks = blocks(part[6], "network").map(x => networkOf(x, actives, autoNets, list, kept)).sort((a, b) => a.name.localeCompare(b.name))
        const own = networks.map(n => n.bridge)
        hostCards = ids(13).map(l => ({ name: l.split(" ")[0], kind: l.split(" ")[1] })).filter(c => !own.includes(c.name))
        sharing = ids(14).includes("virtiofsd")
        hostDisks = freeDisks(part[15] || "")
        // Nom  État  Auto  Persistant  Capacité  Occupé  Libre
        stores = ids(9).map(l => l.split(/\s{2,}/)).filter(c => c.length >= 2 && c[1] !== "State").map(c => ({ name: c[0], active: c[1] === "running", free: units(c[6] || "") }))
        machines = list
        activeCount = runningCount
        problem = ""
        const wanted = list.find(m => m.name === wantedName)
        if (wanted) {
            selectedKey = wanted.key
            wantedName = ""
        }
        if (list.some(m => m.key === selectedKey))
            readSnapshots()
    }

    // XML de libvirt : toujours écrit de la même façon, quelques recherches suffisent
    function blocks(xml, tag) {
        return (xml || "").match(new RegExp("<" + tag + "[ >][^]*?</" + tag + ">", "g")) || []
    }
    function find(xml, re) {
        const m = xml.match(re)
        return m ? plain(m[1]) : ""
    }
    function plain(text) {
        return (text || "").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&apos;/g, "'").replace(/&quot;/g, '"').replace(/&amp;/g, "&")
    }

    function machineOf(xml, states, auto, saved, addresses, live) {
        const id = find(xml, /<uuid>([^<]+)/)
        const name = find(xml, /<name>([^<]*)/)
        const state = states[name] || 5
        const vcpu = xml.match(/<vcpu([^>]*)>(\d+)/) || ["", "", "1"]
        const cards = xml => blocks(xml, "interface").map(Nics.read)
        const now = cards(live[id])
        const nics = cards(xml).map(n => Object.assign(n, {
            now: now.find(l => l.mac === n.mac) || null,
            addresses: (addresses[id] || {})[n.mac] || []
        }))
        const os = find(xml, /<libosinfo:os id="([^"]+)"/)
        const nowDrives = blocks(live[id], "disk").map(Storage.read)
        const drives = blocks(xml, "disk").map(Storage.read).map(d => Object.assign(d, { now: nowDrives.find(n => n.target === d.target) || null }))
        const nowShares = blocks(live[id], "filesystem").map(Storage.readShare)
        const shares = blocks(xml, "filesystem").map(Storage.readShare).map(s => Object.assign(s, { now: nowShares.find(n => n.tag === s.tag) || null }))
        return {
            key: id,
            name: name,
            state: state,
            running: state === 1 || state === 2 || state === 3 || state === 4 || state === 7,
            paused: state === 3 || state === 7,
            sleeping: state === 7,
            crashed: state === 6,
            saved: saved.includes(id),
            autostart: auto.includes(id),
            arch: find(xml, /<type arch='([^']+)'/),
            emulated: /<domain type='qemu'/.test(xml),
            memory: Math.round(Number(find(xml, /<memory unit='KiB'>(\d+)/)) / 1024),     // Mo
            cores: Number((vcpu[1].match(/current='(\d+)'/) || ["", vcpu[2]])[1]),
            pinned: find(vcpu[1], /cpuset='([^']+)'/),
            os: os.split("/").slice(-2).join(" "),
            uefi: /firmware='efi'|<loader/.test(xml),
            screen: /<graphics /.test(xml),
            drives: drives.filter(d => !d.cd),
            cd: drives.find(d => d.cd) || null,
            storage: drives,        // disques et lecteurs, dans l'ordre de libvirt
            shares: shares,         // dossiers partagés
            nics: nics,
            networks: nics.map(n => n.source || "utilisateur"),
            ip: (nics.map(n => n.addresses.find(a => !a.includes(":"))).filter(a => a)[0]) || ""
        }
    }
    function disksOf(text, list) {
        const out = []
        for (const part of text.split(/^@/m).slice(1)) {
            const store = part.slice(0, part.search(/\n|<|$/)).trim()
            for (const x of blocks(part, "volume"))
                out.push({
                    key: find(x, /<target>[^]*?<path>([^<]+)/),
                    name: find(x, /<name>([^<]*)/),
                    store: store,
                    capacity: Number(find(x, /<capacity unit='bytes'>(\d+)/)),
                    used: Number(find(x, /<allocation unit='bytes'>(\d+)/)),
                    format: find(x.slice(x.indexOf("<target>")), /<format type='([^']+)'/),
                    base: find(x, /<backingStore>[^]*?<path>([^<]+)/)
                })
        }
        for (const d of out) {
            d.iso = /\.iso$/i.test(d.name)
            d.users = list.filter(m => m.storage.some(v => v.path === d.key)).map(m => m.name)
            // Base d'un instantané ou d'une copie légère : l'effacer détruirait l'autre
            d.children = out.filter(o => o.base === d.key).map(o => o.name)
        }
        return out.sort((a, b) => (a.iso - b.iso) || a.name.localeCompare(b.name))
    }
    // Disques entiers que rien n'utilise : ni monté, ni dans un volume chiffré ou groupé
    function freeDisks(text) {
        let all = []
        try {
            all = JSON.parse(text).blockdevices
        } catch (e) {
            return []
        }
        const used = d => (d.mountpoints || []).some(p => p) || (d.children || []).some(c => c.type !== "part" || used(c))
        return all.filter(d => d.type === "disk" && Number(d.size) > 0 && !/^\/dev\/(zram|ram|loop|nbd|mtd)/.test(d.name) && !used(d))
            .map(d => ({ path: d.name, size: Number(d.size), name: (d.model || d.name.slice(5)).trim() }))
    }
    // « vnet0  52:54:…  ipv4  192.168.122.50/24 », une adresse par ligne ; « - » : suite de la carte
    function addressesOf(text) {
        const out = {}
        let mac = ""
        for (const line of text.split("\n")) {
            const m = line.match(/^\s*\S+\s+([0-9a-f:]{17}|-)\s+(?:ipv4|ipv6)\s+([0-9a-fA-F.:]+)/)
            if (!m)
                continue
            mac = m[1] === "-" ? mac : m[1]
            out[mac] = out[mac] || []
            // Adresses internes de chaque carte : sans intérêt
            if (!out[mac].includes(m[2]) && !/^fe80|^127\.|^::1$/.test(m[2]))
                out[mac].push(m[2])
        }
        return out
    }
    function networkOf(xml, actives, auto, list, kept) {
        const id = find(xml, /<uuid>([^<]+)/)
        const name = find(xml, /<name>([^<]*)/)
        const config = kept[id] || xml
        return Object.assign(Nics.readNetwork(config), {
            key: id,
            name: name,
            bridge: find(xml, /<bridge name='([^']+)'/),
            active: actives.includes(id),
            autostart: auto.includes(id),
            config: config,
            pending: actives.includes(id) && Nics.signature(xml) !== Nics.signature(config),
            running: list.filter(m => m.running && m.nics.some(n => n.now && n.now.kind === "network" && n.now.source === name)).length,
            users: list.filter(m => m.nics.some(n => n.kind === "network" && n.source === name)).map(m => m.name)
        })
    }

    // Ce que l'ordinateur sait faire tourner ; lu une fois
    property var abilities: []      // [{ arch, fast }]
    property string hostArch: ""
    onUsableChanged: if (usable && abilities.length === 0) prober.running = true
    Process {
        id: prober
        command: ["env", "LC_ALL=C.UTF-8", "virsh", "-q", "-c", root.uri, "capabilities"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.hostArch = root.find(text, /<arch>([^<]+)/)
                root.abilities = root.blocks(text, "guest").filter(g => /<os_type>hvm/.test(g))
                    .map(g => ({ arch: root.find(g, /<arch name='([^']+)'/), fast: /<domain type='kvm'/.test(g) }))
                    .filter(a => ["aarch64", "x86_64"].includes(a.arch))
                    .sort((a, b) => (b.arch === root.hostArch) - (a.arch === root.hostArch))
            }
        }
    }

    // libvirt arrêté ou refusé : on guette son retour
    Timer {
        interval: 3000
        running: root.watched && !root.usable && root.problem !== "loading"
        repeat: true
        onTriggered: root.refresh(false)
    }

    // Une adresse arrive quelques secondes après le branchement : on la guette sur la page des cartes
    Timer {
        interval: 4000
        running: root.watched && root.usable && (root.view === "nics" || root.view === "storage") && root.jobs === 0
        repeat: true
        onTriggered: root.refresh(false)
    }

    // ── Mesures en direct, et changements d'état ──

    property var stats: ({})        // { nom: { cpu, memory, read, write, down, up, history } }
    Process {
        running: root.watched && root.usable
        command: ["sh", "-c", `export LC_ALL=C.UTF-8 LANGUAGE=
            while :; do printf '@%s\\n' "$(date +%s%N)"; virsh -q -c "$1" domstats --state --cpu-total --balloon --interface --block || exit; printf '\\036\\n'; sleep 2; done`, "sh", root.uri]
        stdout: SplitParser {
            splitMarker: "\x1e\n"
            onRead: text => root.measure(text)
        }
        // Le service s'est arrêté
        onExited: if (root.watched) root.refresh(false)
    }
    property var previous: ({})
    property string signature: ""
    function measure(text) {
        const time = Number((text.match(/^@(\d+)/) || [])[1]) / 1e9
        const next = {}
        const raw = {}
        let sign = ""
        for (const block of text.split(/^Domain: '/m).slice(1)) {
            const name = block.slice(0, block.indexOf("'\n"))
            const v = key => Number((block.match(new RegExp("^  " + key + "=(\\d+)", "m")) || [])[1] || 0)
            const sum = re => (block.match(re) || []).reduce((t, l) => t + Number(l.split("=")[1]), 0)
            const state = v("state\\.state")
            sign += name + ":" + state + ";"
            if (state !== 1)
                continue
            const now = { time: time, cpu: v("cpu\\.time") / 1e9, read: sum(/block\.\d+\.rd\.bytes=\d+/g), write: sum(/block\.\d+\.wr\.bytes=\d+/g), down: sum(/net\.\d+\.rx\.bytes=\d+/g), up: sum(/net\.\d+\.tx\.bytes=\d+/g) }
            const old = previous[name]
            raw[name] = now
            if (!old || now.cpu < old.cpu || now.time <= old.time)
                continue
            const machine = machines.find(m => m.name === name)
            const rate = k => Math.max(0, (now[k] - old[k]) / (now.time - old.time))
            const cpu = Math.min(100, rate("cpu") * 100 / (machine ? machine.cores : 1))
            // Mémoire vraiment occupée dans la machine si elle la donne, sinon celle prise à l'ordinateur
            const inside = v("balloon\\.usable") > 0 ? v("balloon\\.available") - v("balloon\\.usable") : v("balloon\\.rss")
            next[name] = { cpu: cpu, memory: inside * 1024, read: rate("read"), write: rate("write"), down: rate("down"), up: rate("up"),
                history: (stats[name] ? stats[name].history : []).concat([cpu]).slice(-60) }
        }
        previous = raw
        stats = next
        if (sign !== signature && signature !== "")
            refresh(false)
        signature = sign
    }

    // ── Actions ──

    property int jobs: 0
    property var busy: ({})         // { cible: ce qui est en cours }

    function mark(key, text) {
        const next = Object.assign({}, busy)
        if (text === "")
            delete next[key]
        else
            next[key] = text
        busy = next
    }

    // Lance une commande ; plusieurs peuvent tourner, mais une seule par cible.
    // options : input (entrée standard), folder, done (texte), success (fonction)
    function run(key, label, command, options) {
        if (busy[key])
            return false
        const o = options || {}
        mark(key, label)
        jobs++
        const job = jobType.createObject(root, { key: key, command: command, input: o.input || "", done: o.done || "", success: o.success || null })
        if (o.folder)
            job.workingDirectory = o.folder
        job.running = true
        return true
    }
    Component {
        id: jobType

        Process {
            id: job
            property string key
            property string input
            property string done
            property var success
            property var tail: []

            function note(line) {
                const clean = line.replace(/\x1b\[[0-9;]*[A-Za-z]/g, "").replace(/.*\r(?=.)/, "").trim()
                if (clean === "")
                    return
                // Précision d'un script, qui remplace le message de réussite
                if (clean.startsWith("##")) {
                    done = clean.slice(2)
                    return
                }
                // Étape annoncée par un script
                if (clean.startsWith("@@")) {
                    root.mark(key, clean.slice(2))
                    return
                }
                tail = tail.concat([clean]).slice(-12)
            }
            stdinEnabled: input !== ""
            onStarted: {
                if (input !== "") {
                    write(input)
                    stdinEnabled = false
                }
            }
            stdout: SplitParser {
                onRead: line => job.note(line)
            }
            stderr: SplitParser {
                onRead: line => job.note(line)
            }
            onExited: code => Qt.callLater(() => {
                root.jobs--
                root.mark(key, "")
                if (code !== 0)
                    root.tell(root.explain(tail), true)
                else if (done !== "")
                    root.tell(done, false)
                if (code === 0 && success)
                    success()
                root.refresh(true)
                job.destroy()
            })
        }
    }

    // Les erreurs les plus courantes, en clair
    function explain(tail) {
        const all = tail.join("\n")
        let m
        if (/kvm_arch_init_vcpu|kvm_init_vcpu/.test(all))
            return "Le processeur refuse l’accélération : garde la machine sur les cœurs performants, ou recrée-la en mode émulé"
        if (/network '([^']+)' is not active/.test(all))
            return "Le réseau « " + all.match(/network '([^']+)' is not active/)[1] + " » est arrêté : démarre-le dans l’onglet Réseaux"
        if (/already in use by interface|is already in use by/.test(all) && /[Nn]etwork/.test(all))
            return "Cette plage d’adresses est déjà utilisée par une autre carte de l’ordinateur"
        if (/qdisc kind is unknown/.test(all))
            return "Le noyau de l’ordinateur ne sait pas limiter le débit : retire la limite dans « Réseau »"
        if (/there is an existing dhcp host entry/.test(all))
            return "Cette adresse ou ce nom est déjà réservé à une autre machine"
        if (/Cannot get interface MTU|No such device|Cannot find.*bridge/.test(all))
            return "Cette carte de l’ordinateur n’existe plus"
        if (/Cannot allocate memory|cannot set up guest memory/.test(all))
            return "Pas assez de mémoire libre pour cette machine"
        if ((m = all.match(/Cannot access storage file '([^']+)'/)) || (m = all.match(/Could not open '([^']+)'/)))
            return "Disque ou ISO inaccessible : " + m[1]
        if (/No space left|not enough free space|insufficient space/i.test(all))
            return "Plus assez de place sur le disque"
        if (/Failed to get "(write|consistent read)" lock/.test(all))
            return "Ce disque est déjà utilisé par une autre machine"
        if (/shrink|smaller than/i.test(all))
            return "Un disque peut grandir, pas rétrécir"
        if (/CPU topology doesn't match|topology/.test(all))
            return "Ce nombre de cœurs ne va pas avec la disposition réglée dans la machine"
        if (/Invalid target domain state 'disk-snapshot'/.test(all))
            return "Cette version de libvirt ne sait pas revenir à un instantané de disque pris machine allumée"
        if (/snapshot.*(not supported|unsupported)|domain moment|has \d+ snapshot/i.test(all))
            return "Impossible à cause des instantanés de cette machine : supprime-les d’abord"
        if (/Migration disabled: vhost-user|migrat[a-z]* .*virtiofs|virtiofs.*migrat/i.test(all))
            return "Impossible machine allumée avec un dossier partagé : éteins-la d’abord"
        if (/virtiofs does not yet support read-only/.test(all))
            return "Cette version de libvirt ne sait pas partager en lecture seule : ajoute « ro » au montage dans la machine"
        if (/virtiofsd.*(No such file|cannot execute|Unable to find)|Unable to find a satisfying virtiofsd/i.test(all))
            return "Il manque « virtiofsd » : sudo dnf install virtiofsd"
        if (/filesystem target '[^']*' specified twice/.test(all))
            return "Un dossier porte déjà ce nom dans cette machine"
        if (/target '[^']*' duplicated|already exists.*target|target .* already exists/i.test(all))
            return "Cet emplacement est déjà pris par un autre disque"
        if (/readonly \w+ disks are not supported/.test(all))
            return "Un disque SATA ne peut pas être en lecture seule : choisis virtio ou SCSI"
        if (/io='native' needs/.test(all))
            return "Les accès « native » demandent le cache « none » ou « directsync »"
        if (/io_uring.*(not supported|not permitted)|io_uring/.test(all))
            return "« io_uring » n’est pas disponible ici : choisis « threads »"
        if (/(sata|ide|IDE|SATA).*(not supported|controllers)/.test(all))
            return "Cette machine n’accepte pas ce bus : choisis virtio, SCSI ou USB"
        const line = tail.filter(l => !/^(See|Domain|If it did not|Creating|Starting install|Allocating|WARNING|  )/.test(l)).pop() || "La commande a échoué"
        return line.replace(/^(error|ERROR):? *(internal error: |operation failed: |Requested operation is not valid: |unsupported configuration: )?/, "")
    }

    function virsh(item, label, args, done) {
        return run(item.key, label, ["env", "LC_ALL=C.UTF-8", "LANGUAGE=", "virsh", "-q", "-c", uri].concat(args), { done: done })
    }
    function start(m) {
        if (m.sleeping)
            virsh(m, "Réveil…", ["dompmwakeup", m.key], m.name + " réveillée")
        else if (m.paused)
            virsh(m, "Reprise…", ["resume", m.key], m.name + " reprise")
        else
            virsh(m, m.saved ? "Restauration…" : "Démarrage…", ["start", m.key], m.name + " démarrée")
    }
    // Demande au système invité de s'éteindre : il peut prendre son temps, ou ignorer la demande
    function stop(m) {
        virsh(m, "Extinction…", ["shutdown", m.key], "Extinction demandée à " + m.name + ". Si elle l’ignore : « Forcer l’arrêt »")
    }
    function toggle(m) {
        if (m.running && !m.paused)
            stop(m)
        else
            start(m)
    }
    function reboot(m) {
        virsh(m, "Redémarrage…", ["reboot", m.key], "Redémarrage demandé à " + m.name)
    }
    function pause(m) {
        virsh(m, "Pause…", ["suspend", m.key], m.name + " en pause")
    }
    // Enregistre la mémoire sur le disque et libère l'ordinateur ; reprend au prochain démarrage
    function save(m) {
        virsh(m, "Enregistrement…", ["managedsave", m.key], "État de " + m.name + " enregistré")
    }
    function forget(m) {
        virsh(m, "Oubli de l’état…", ["managedsave-remove", m.key], m.name + " démarrera à neuf")
    }
    function kill(m) {
        virsh(m, "Arrêt forcé…", ["destroy", m.key], m.name + " arrêtée de force")
    }
    function remove(m, withDisks) {
        run(m.key, "Suppression…", script("remove").concat([m.key, withDisks ? "disks" : "keep"]), { done: withDisks ? m.name + " et ses disques supprimés" : m.name + " retirée, disques gardés" })
    }
    function create(f, success) {
        return run("new", "Préparation…", script("create").concat([f.name, f.source, String(f.memory), String(f.cores), String(f.disk), f.network, f.arch, f.fast ? "kvm" : "qemu"]), {
            done: f.name + " créée", success: () => {
                wantedName = f.name
                page = 0
                success()
                openScreen(f.name)
            }
        })
    }
    function edit(m, changes, success) {
        return run(m.key, "Modification…", script("edit").concat([m.key], changes), { done: "Réglages enregistrés" + (m.running ? ", complets au prochain démarrage" : ""), success: success })
    }

    // Écran dans une fenêtre à part ; le panneau s'efface pour lui laisser la place
    function openScreen(id) {
        Quickshell.execDetached(["sh", "-c", `if command -v virt-viewer >/dev/null; then exec virt-viewer --connect "$1" --attach --wait "$2"
            else exec virt-manager --connect "$1" --show-domain-console "$2"; fi`, "sh", uri, id])
        DockPanel.close()
    }
    function openConsole(m) {
        Quickshell.execDetached(VirtConfig.terminal.concat(["sh", "-c", 'echo "Entrée pour réveiller la console, Ctrl+] pour la quitter"; exec virsh -c "$1" console "$2"', "sh", uri, m.key]))
        DockPanel.close()
    }

    // ── Instantanés de la machine dépliée ──

    property var snapshots: []
    property string snapshotsOf: ""
    onSelectedKeyChanged: {
        if (machines.some(m => m.key === selectedKey))
            readSnapshots()
    }
    function readSnapshots() {
        if (snapshotsOf !== selectedKey)
            snapshots = []
        snapshotsOf = selectedKey
        historian.running = false
        historian.command = script("snapshots").concat([selectedKey, "list"])
        historian.running = true
    }
    Process {
        id: historian
        stdout: StdioCollector {
            onStreamFinished: {
                const part = text.split("\x1e")
                root.snapshots = part.slice(1).filter(x => x.includes("<domainsnapshot")).map(x => ({
                    name: root.find(x, /<name>([^<]*)/),
                    time: Number(root.find(x, /<creationTime>(\d+)/)) * 1000,
                    full: !/<memory snapshot='no'/.test(x.slice(0, x.indexOf("<domain "))),
                    current: root.find(x, /<name>([^<]*)/) === part[0].trim()
                })).sort((a, b) => b.time - a.time)
            }
        }
    }
    function snapshot(m) {
        const name = Qt.formatDateTime(new Date(), "yyyy-MM-dd_HH'h'mm'm'ss")
        run(m.key, "Instantané…", script("snapshots").concat([m.key, "create", name]), { done: "Instantané pris" })
    }
    function revert(m, s) {
        run(m.key, "Retour en arrière…", script("snapshots").concat([m.key, "revert", s.name]), { done: m.name + " est revenue à cet instantané" })
    }
    function removeSnapshot(m, s) {
        run(m.key, "Suppression…", script("snapshots").concat([m.key, "delete", s.name]), { done: "Instantané supprimé" })
    }

    // ── Disques et réseaux ──

    function removeDisk(d) {
        run(d.key, "Suppression…", script("remove-volume").concat([d.key]), { done: d.name + " supprimé" })
    }
    // Réglages d'un disque ou d'un dossier partagé
    function storage(m, label, list, done, success) {
        return run(m.key, label, script("storage").concat([m.key]), { input: list.join("\x1e"), done: done, success: success })
    }
    // Création, copie, conversion, import, export
    function volume(key, label, args, done, success) {
        return run(key, label, script("volume").concat(args), { done: done, success: success })
    }
    function quoted(text) {
        return "'" + text.replace(/'/g, "'\\''") + "'"
    }
    // La vérification lit le fichier lui-même, réservé au compte de libvirt : mot de passe demandé
    function checkDisk(d, repair) {
        asRoot("sudo qemu-img check " + (repair ? "-r all " : "") + "-f " + d.format + " " + quoted(d.key))
    }
    function installSharing() {
        asRoot("sudo dnf install virtiofsd")
    }
    function toggleStore(s) {
        run("store:" + s.name, "…", ["env", "LC_ALL=C.UTF-8", "virsh", "-q", "-c", uri, s.active ? "pool-destroy" : "pool-start", s.name], {})
    }
    // Au démarrage, rebranche les machines déjà allumées
    function toggleNetwork(n) {
        if (n.active)
            virsh(n, "Arrêt…", ["net-destroy", n.key], "Réseau " + n.name + " arrêté")
        else
            steps(n.key, "Démarrage…", "", ["start-net " + n.name], "Réseau " + n.name + " démarré")
    }
    function steps(key, label, machine, list, done, success) {
        return run(key, label, script("nics").concat([machine]), { input: list.join("\x1e"), done: done, success: success })
    }
    // Enregistre la carte d'une machine, avec son adresse et son DNS dans le réseau.
    // nic vide : nouvelle carte
    function saveNic(m, nic, form, success) {
        return steps(m.key, "Réglage du réseau…", m.key, Nics.plan(m, nic, form, networks), nic ? "Carte réseau enregistrée" : "Carte réseau ajoutée", success)
    }
    function removeNic(m, nic, success) {
        return steps(m.key, "Retrait de la carte…", m.key, Nics.removal(m, nic, networks), "Carte réseau retirée", success)
    }
    // Débranche puis rebranche le câble : le système redemande son adresse
    function bounceNic(m, nic) {
        steps(m.key, "Rebranchement…", m.key, ["bounce " + nic.mac], "Câble rebranché : le système redemande son adresse")
    }
    function saveNetwork(n, form, success) {
        return steps(n.key, "Enregistrement…", "", ["define-net " + n.name + "\n" + Nics.writeNetwork(n.config, form), "restart-net " + n.name], "Réseau " + n.name + " réglé", success)
    }
    function applyNetwork(n) {
        steps(n.key, "Application…", "", ["restart-net " + n.name], "Réseau " + n.name + " à jour")
    }
    function autostartNetwork(n) {
        virsh(n, "…", ["net-autostart", n.key].concat(n.autostart ? ["--disable"] : []), "")
    }
    function createNetwork(name) {
        run("network", "Création…", script("network").concat(["create", name]), { done: "Réseau " + name + " créé" })
    }
    function removeNetwork(n) {
        run(n.key, "Suppression…", script("network").concat(["remove", n.key]), { done: "Réseau " + n.name + " supprimé" })
    }

    // Choisit un fichier, ou un dossier (what : "folder"), avec zenity ou kdialog, puis appelle done(chemin)
    property var picked: null
    function pick(done, what) {
        if (picker.running)
            return
        picked = done
        picker.command = ["sh", "-c", `if command -v zenity >/dev/null; then
                if [ "$1" = folder ]; then zenity --file-selection --directory; else zenity --file-selection --file-filter='ISO ou disque | *.iso *.ISO *.qcow2 *.img *.raw *.vmdk *.vdi *.vhdx *.vhd'; fi
            elif command -v kdialog >/dev/null; then
                if [ "$1" = folder ]; then kdialog --getexistingdirectory "$HOME"; else kdialog --getopenfilename "$HOME" '*.iso *.ISO *.qcow2 *.img *.raw *.vmdk *.vdi *.vhdx *.vhd'; fi
            else exit 3; fi`, "sh", what || "file"]
        picker.running = true
    }
    Process {
        id: picker
        onRunningChanged: root.picking = running
        stdout: StdioCollector {
            onStreamFinished: if (text.trim() !== "") root.picked(text.trim())
        }
        onExited: code => {
            if (code === 3)
                root.tell("Installe « zenity » pour parcourir, ou écris le chemin", true)
        }
    }
    function path(text) {
        return text.trim().replace(/^file:\/\//, "").replace(/^~(?=\/)/, Quickshell.env("HOME"))
    }

    // ── Mise en mots ──

    function units(text) {
        return text.trim().replace(".", ",").replace(/([\d,]+)\s*([KMGT]?)i?B/, (all, n, u) => n + " " + (u === "" ? "o" : u + "o"))
    }
    function size(bytes) {
        const u = ["o", "Ko", "Mo", "Go", "To"]
        let i = 0
        while (bytes >= 1024 && i < u.length - 1) {
            bytes /= 1024
            i++
        }
        return (i > 1 && bytes < 10 && bytes % 1 > 0.05 ? bytes.toFixed(1).replace(".", ",") : Math.round(bytes)) + " " + u[i]
    }
    function giga(mega) {
        return mega < 1024 ? mega + " Mo" : (mega % 1024 === 0 ? mega / 1024 : (mega / 1024).toFixed(1)).toString().replace(".", ",") + " Go"
    }
    function stateText(m) {
        return busy[m.key] ? busy[m.key] : m.sleeping ? "En veille" : m.paused ? "En pause" : m.state === 4 ? "S’éteint" : m.running ? "Allumée" + (m.ip !== "" ? "  ·  " + m.ip : "")
            : m.crashed ? "Plantée" : m.saved ? "État enregistré" : "Éteinte"
    }
    function kanji(m) {
        return m.crashed ? "危" : m.paused ? "休" : m.running ? "動" : "眠"
    }

    // ── Divers ──

    function copy(text) {
        copier.text = text
        copier.command = ["sh", "-c", 'command -v wl-copy >/dev/null && printf %s "$1" | wl-copy', "sh", text]
        copier.running = true
        tell("Copié : " + text, false)
    }
    Process {
        id: copier
        property string text: ""
        onExited: code => {
            if (code !== 0)
                Quickshell.clipboardText = text
        }
    }
    // Commande root dans un terminal, où taper son mot de passe
    function asRoot(command) {
        Quickshell.execDetached(VirtConfig.terminal.concat(["sh", "-c", 'echo "$1"; echo; sh -c "$1"; echo; echo "Entrée pour fermer"; read -r _', "sh", command]))
    }
    // Bouton de l'écran d'erreur
    function fix() {
        const sockets = "for s in virtqemud virtnetworkd virtstoraged virtnodedevd virtsecretd; do sudo systemctl enable --now $s.socket; done"
        asRoot(problem === "missing" ? "sudo dnf install @virtualization virt-install virt-viewer && " + sockets
            : problem === "denied" ? "sudo usermod -aG libvirt " + Quickshell.env("USER")
            : "if systemctl cat virtqemud.socket >/dev/null 2>&1; then " + sockets + "; else sudo systemctl enable --now libvirtd; fi")
    }

    IpcHandler {
        target: "virt"

        function toggle(): void {
            DockPanel.toggleFromShortcut("virt")
        }
    }
}
