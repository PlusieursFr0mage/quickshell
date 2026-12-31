pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.config

// Docker, par sa commande officielle. Panneau ouvert, la liste se met à jour dès qu'il se passe
// quelque chose. Raccourci : qs ipc call docker toggle
Singleton {
    id: root

    // ── Panneau ──

    readonly property bool watched: DockPanel.name === "docker" && DockState.shown
    property int page: 0            // conteneurs, ports, images, volumes, ménage
    property string view: ""        // "" | logs | edit | compose : grande page, le panneau s'élargit
    property var target: null       // ce que montre cette page
    property string selectedKey: "" // ligne dépliée
    property bool picking: false    // sélecteur de fichier ouvert
    property string wantedName: ""  // à déplier dès qu'il apparaît

    function show(name, what) {
        message = ""
        target = what
        view = name
    }
    function back() {
        view = ""
        target = null
    }
    onWatchedChanged: if (watched) refresh()

    // Panneau fermé, le dock n'a besoin que du nombre de conteneurs actifs ; -1 si Docker est arrêté.
    // On n'interroge Docker que s'il tourne déjà : sinon, la question suffirait à le démarrer
    property int activeCount: -1
    Process {
        id: counter
        command: ["sh", "-c", "pgrep -x dockerd >/dev/null && ids=$(timeout 5 docker ps -q 2>/dev/null) && printf '%s' \"$ids\" | grep -c . || true"]
        stdout: StdioCollector {
            onStreamFinished: root.activeCount = text.trim() === "" ? -1 : Number(text)
        }
    }
    Timer {
        interval: 20000
        running: !root.watched
        repeat: true
        triggeredOnStart: true
        onTriggered: counter.running = true
    }

    // ── État ──

    property string problem: "loading"      // "" | loading | missing | stopped | denied
    property string version: ""
    property string serverError: ""
    property var containers: []
    property var images: []
    property var volumes: []
    property var networks: []
    readonly property bool usable: problem === ""
    readonly property int runningCount: containers.filter(c => c.running).length

    property string message: ""
    property bool failed: false

    function tell(text, isError) {
        message = text
        failed = isError === true
        fade.interval = failed ? 12000 : 5000
        fade.restart()
    }
    Timer {
        id: fade
        onTriggered: root.message = ""
    }

    // ── Lecture ──

    function refresh() {
        if (reader.running)
            reader.again = true
        else
            reader.running = true
    }
    Process {
        id: reader
        property bool again: false
        command: ["sh", Quickshell.shellPath("lib/docker/read.sh")]
        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
        onExited: {
            if (again) {
                again = false
                Qt.callLater(root.refresh)
            }
        }
    }

    function parse(text) {
        if (text === "missing") {
            problem = "missing"
            return
        }
        if (text.startsWith("error\n")) {
            serverError = text.slice(6).trim()
            problem = /permission denied/i.test(serverError) ? "denied" : "stopped"
            containers = []
            return
        }
        const part = text.split("\x1e")
        const read = i => {
            try {
                return JSON.parse(part[i] || "[]") || []
            } catch (e) {
                return []
            }
        }
        const rawContainers = read(1)
        version = part[0]
        networks = read(4).map(n => networkOf(n, rawContainers)).sort((a, b) => a.name.localeCompare(b.name))
        images = read(2).map(i => imageOf(i, rawContainers)).sort((a, b) => a.name.localeCompare(b.name))
        volumes = read(3).map(v => volumeOf(v, rawContainers)).sort((a, b) => (a.anonymous - b.anonymous) || a.name.localeCompare(b.name))
        containers = rawContainers.map(containerOf).sort((a, b) => a.name.localeCompare(b.name))
        Projects.learn(containers)
        activeCount = runningCount
        problem = ""
        const wanted = containers.find(c => c.name === wantedName)
        if (wanted) {
            selectedKey = wanted.key
            wantedName = ""
        }
    }

    function date(text) {
        const t = new Date((text || "").replace(/\.\d+/, "")).getTime()
        return t > 0 ? t : 0
    }

    function containerOf(raw) {
        const labels = raw.Config.Labels || {}
        const state = raw.State.Status
        const nets = raw.NetworkSettings.Networks || {}
        const running = state === "running" || state === "paused" || state === "restarting"
        const live = raw.NetworkSettings.Ports || {}
        const bindings = running && Object.keys(live).length > 0 ? live : raw.HostConfig.PortBindings || {}
        const ports = []
        const inner = []
        for (const key in bindings) {
            const [port, proto] = key.split("/")
            if (!bindings[key] || bindings[key].length === 0) {
                inner.push(key.replace("/tcp", ""))
                continue
            }
            for (const b of bindings[key]) {
                const ip = b.HostIp || ""
                const everywhere = ip === "" || ip === "0.0.0.0" || ip === "::"
                // IPv4 et IPv6 donnent deux lignes pour le même port
                if (!ports.some(p => p.host === b.HostPort && p.port === port && p.proto === (proto || "tcp") && (p.everywhere && everywhere || p.ip === ip)))
                    ports.push({ host: b.HostPort || "", ip: ip, everywhere: everywhere, local: /^127\.|^::1$/.test(ip), port: port, proto: proto || "tcp" })
            }
        }
        if (!running)
            for (const key in raw.Config.ExposedPorts || {})
                if (!bindings[key])
                    inner.push(key.replace("/tcp", ""))
        ports.sort((a, b) => Number(a.host) - Number(b.host))
        return {
            key: raw.Id,
            // Pendant une recréation, l'ancien est mis de côté sous un autre nom
            name: busy[raw.Id] ? raw.Name.slice(1).replace(/-minato-ancien$/, "") : raw.Name.slice(1),
            image: raw.Config.Image,
            imageId: raw.Image,
            state: state,
            running: running,
            paused: state === "paused",
            health: raw.State.Health && raw.State.Health.Status !== "none" ? raw.State.Health.Status : "",
            exitCode: raw.State.ExitCode,
            oom: raw.State.OOMKilled === true,
            error: raw.State.Error || "",
            started: date(raw.State.StartedAt),
            finished: date(raw.State.FinishedAt),
            created: date(raw.Created),
            restarts: raw.RestartCount || 0,
            project: labels["com.docker.compose.project"] || "",
            service: labels["com.docker.compose.service"] || "",
            folder: labels["com.docker.compose.project.working_dir"] || "",
            files: (labels["com.docker.compose.project.config_files"] || "").split(",").filter(f => f !== ""),
            envFile: labels["com.docker.compose.project.environment_file"] || "",
            ports: ports,
            inner: inner,
            hostNetwork: raw.HostConfig.NetworkMode === "host",
            networks: Object.keys(nets).map(n => ({ name: n, ip: nets[n].IPAddress || "" })),
            mounts: (raw.Mounts || []).map(m => ({ type: m.Type, source: m.Type === "volume" ? m.Name : m.Source, path: m.Destination, write: m.RW, anonymous: m.Type === "volume" && /^[0-9a-f]{64}$/.test(m.Name || "") })),
            restart: raw.HostConfig.RestartPolicy ? raw.HostConfig.RestartPolicy.Name || "no" : "no",
            memory: raw.HostConfig.Memory || 0,
            cpus: (raw.HostConfig.NanoCpus || 0) / 1e9,
            disposable: raw.HostConfig.AutoRemove === true,
            raw: raw
        }
    }
    function nameOf(raw) {
        return raw.Name.replace(/^\//, "")
    }
    function imageOf(raw, all) {
        const tags = raw.RepoTags || []
        const digest = (raw.RepoDigests || [])[0]
        return {
            key: raw.Id,
            name: tags[0] || (digest ? digest.split("@")[0] : "Sans nom"),
            tags: tags,
            unnamed: tags.length === 0,
            size: raw.Size || 0,
            created: date(raw.Created),
            ports: Object.keys(raw.Config && raw.Config.ExposedPorts || {}).map(p => p.replace("/tcp", "")),
            users: all.filter(c => c.Image === raw.Id || tags.includes(c.Config.Image)).map(nameOf),
            raw: raw
        }
    }
    function volumeOf(raw, all) {
        const labels = raw.Labels || {}
        return {
            key: raw.Name,
            name: raw.Name,
            anonymous: /^[0-9a-f]{64}$/.test(raw.Name),
            project: labels["com.docker.compose.project"] || "",
            path: raw.Mountpoint || "",
            driver: raw.Driver,
            created: date(raw.CreatedAt),
            users: all.filter(c => (c.Mounts || []).some(m => m.Type === "volume" && m.Name === raw.Name)).map(nameOf)
        }
    }
    function networkOf(raw, all) {
        const ipam = raw.IPAM && raw.IPAM.Config || []
        return {
            key: raw.Id,
            name: raw.Name,
            driver: raw.Driver,
            builtin: ["bridge", "host", "none"].includes(raw.Name),
            internal: raw.Internal === true,
            subnet: ipam.map(c => c.Subnet).filter(s => s).join(", "),
            users: all.filter(c => (c.NetworkSettings.Networks || {})[raw.Name]).map(nameOf)
        }
    }

    // ── En direct ──

    Process {
        id: events
        running: root.watched && root.usable
        command: ["docker", "events", "--format", "{{.Type}} {{.Action}}"]
        stdout: SplitParser {
            // Les tests de santé lancent une commande toutes les quelques secondes : sans intérêt ici
            onRead: line => {
                if (!/ exec_| top$| attach$| resize$/.test(line) && !/^\w+ exec_/.test(line))
                    soon.restart()
            }
        }
        // Le service s'est arrêté
        onExited: if (root.watched) soon.restart()
    }
    Timer {
        id: soon
        interval: 250
        onTriggered: root.refresh()
    }
    // Docker arrêté ou refusé : on guette son retour
    Timer {
        interval: 3000
        running: root.watched && !root.usable && root.problem !== "loading"
        repeat: true
        onTriggered: root.refresh()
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
                root.refresh()
                job.destroy()
            })
        }
    }

    // Les erreurs les plus courantes, en clair
    function explain(tail) {
        const all = tail.join("\n")
        let m
        if ((m = all.match(/(?:Bind for|bind host port for|listen tcp\d?|failed to bind host port|failed to bind port)[^\n]*?:(\d+)[^\n]*(?:already|in use)/)) || (m = all.match(/:(\d+)[^\n]{0,60}(?:port is already allocated|address already in use)/))) {
            const owner = containers.find(c => c.running && c.ports.some(p => p.host === m[1]))
            return "Le port " + m[1] + " est déjà pris" + (owner ? " par « " + owner.name + " »" : " par un autre programme")
        }
        if ((m = all.match(/(?:yaml: )?line (\d+):? *([^\n]*)/)) && /yaml|parse/.test(all))
            return "Fichier illisible, ligne " + m[1] + " : " + m[2]
        if ((m = all.match(/container name "\/?([^"]+)" is already in use/)))
            return "Il existe déjà un conteneur « " + m[1] + " »"
        if (/pull access denied|repository does not exist|manifest unknown|manifest for .* not found|: not found$/m.test(all) && /pull|manifest|resolve reference/.test(all))
            return "Image introuvable, ou privée (docker login)"
        if (/no matching manifest/.test(all))
            return "Cette image n’existe pas pour les processeurs ARM"
        if (/exec format error/.test(all))
            return "Image prévue pour un autre processeur que le tien (ARM)"
        if (/image is being used|image has dependent|must be forced/.test(all))
            return "Image utilisée par un conteneur : supprime-le d’abord"
        if (/volume is in use/.test(all))
            return "Volume utilisé par un conteneur : supprime-le d’abord"
        if (/has active endpoints/.test(all))
            return "Réseau utilisé par un conteneur : arrête-le d’abord"
        if (/Client\.Timeout|no such host|TLS handshake|failed to do request|connection refused.*registry/.test(all))
            return "Téléchargement impossible : vérifie ta connexion"
        const line = tail.filter(l => !/^Run 'docker|^See 'docker|--help/.test(l)).pop() || "La commande a échoué"
        return line.replace(/^(docker: )?(Error response from daemon: |Error: |error: )?/i, "").replace(/^failed to set up container networking: /, "")
    }

    function docker(item, label, args, done) {
        return run(item.key, label, ["docker"].concat(args), { done: done })
    }
    function start(c) {
        docker(c, c.paused ? "Reprise…" : "Démarrage…", [c.paused ? "unpause" : "start", c.key], c.name + " démarré")
    }
    function stop(c) {
        docker(c, "Arrêt…", ["stop", c.key], c.name + " arrêté")
    }
    function restart(c) {
        docker(c, "Redémarrage…", ["restart", c.key], c.name + " redémarré")
    }
    function pause(c) {
        docker(c, "Pause…", ["pause", c.key], c.name + " en pause")
    }
    function kill(c) {
        docker(c, "Arrêt forcé…", ["kill", c.key], c.name + " arrêté de force")
    }
    // Garde les volumes nommés ; ceux sans nom partent avec le conteneur si on le demande
    function remove(c, withVolumes) {
        docker(c, "Suppression…", ["rm", "-f"].concat(withVolumes ? ["-v"] : [], [c.key]), c.name + " supprimé")
    }
    function toggle(c) {
        if (c.running && !c.paused)
            stop(c)
        else
            start(c)
    }

    function create(form, success) {
        return run("new", "Création…", ["docker"].concat(Recipe.runArguments(form)), { done: (form.name.trim() || form.image.trim()) + " lancé", success: () => {
            wantedName = form.name.trim()
            page = 0
            success()
        } })
    }
    // Image d'origine, telle que Docker la décrit
    function imageFor(c) {
        const image = images.find(i => i.key === c.imageId)
        return image ? image.raw : null
    }
    // Applique un formulaire : à chaud si possible, sinon en recréant le conteneur
    function modify(c, before, after, success) {
        const lib = Quickshell.shellPath("lib/docker/recreate.sh")
        const name = after.name.trim() || c.name
        const finish = () => {
            wantedName = name
            success()
        }
        if (Recipe.live(before, after)) {
            const update = Recipe.updateArguments(before, after)
            return run(c.key, "Modification…", ["sh", "-c", `id=$1; old=$2; new=$3; shift 3
                [ $# -eq 0 ] || docker update "$@" "$id" >/dev/null || exit 1
                [ "$old" = "$new" ] || docker rename "$id" "$new"`, "sh", c.key, c.name, name].concat(update), { done: name + " modifié", success: finish })
        }
        return run(c.key, "Recréation…", ["sh", lib, c.key, c.name, name, after.image.trim(), "missing"],
            { input: Recipe.toBody(c.raw, imageFor(c), before, after), done: name + " modifié", success: finish })
    }
    // Télécharge l'image du jour, puis recrée le conteneur à l'identique
    function upgrade(c) {
        const f = Recipe.fromContainer(c.raw, imageFor(c))
        run(c.key, "Mise à jour…", ["sh", Quickshell.shellPath("lib/docker/recreate.sh"), c.key, c.name, c.name, c.image, "always"],
            { input: Recipe.toBody(c.raw, imageFor(c), f, f), done: c.name + " mis à jour", success: () => wantedName = c.name })
    }

    function pull(name, key) {
        run(key || "pull", "Téléchargement…", ["docker", "pull", name], { done: name + " à jour" })
    }
    function removeImage(i) {
        docker(i, "Suppression…", ["image", "rm"].concat(i.tags.length > 0 ? i.tags : [i.key]), i.name + " supprimée")
    }
    function removeVolume(v) {
        docker(v, "Suppression…", ["volume", "rm", v.key], "Volume supprimé")
    }
    function removeNetwork(n) {
        docker(n, "Suppression…", ["network", "rm", n.key], n.name + " supprimé")
    }
    function createVolume(name) {
        run("volume", "Création…", ["docker", "volume", "create", name], { done: "Volume " + name + " créé" })
    }

    // ── Mesures en direct ──

    property var stats: ({})        // { identifiant: { cpu, memory, share, history } }
    Process {
        id: meter
        running: root.watched && root.usable && root.runningCount > 0
        command: ["docker", "stats", "--no-trunc", "--format", "{{.ID}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}\t{{.NetIO}}\t{{.PIDs}}"]
        property var next: ({})
        stdout: SplitParser {
            onRead: line => {
                const c = line.replace(/\x1b\[[0-9;]*[A-Za-z]/g, "").split("\t")
                if (c.length < 6 || !/^[0-9a-f]{64}$/.test(c[0]) || c[1].startsWith("--"))
                    return
                const cpu = parseFloat(c[1])
                const old = root.stats[c[0]]
                meter.next[c[0]] = {
                    cpu: cpu, memory: root.units(c[2].split(" / ")[0]), limit: root.units(c[2].split(" / ")[1] || ""),
                    share: parseFloat(c[3]) || 0, net: c[4].split(" / ").map(root.units), pids: c[5],
                    history: (old ? old.history : []).concat([cpu]).slice(-60)
                }
                if (!publish.running)
                    publish.start()
            }
        }
    }
    Timer {
        id: publish
        interval: 120
        onTriggered: {
            root.stats = Object.assign({}, root.stats, meter.next)
            meter.next = {}
        }
    }

    // ── Mise en mots ──

    // Fait avancer les « depuis 3 min »
    property double now: Date.now()
    Timer {
        interval: 20000
        running: root.watched
        repeat: true
        onTriggered: root.now = Date.now()
    }
    onContainersChanged: now = Date.now()

    // « 3.2MiB » → « 3,2 Mo »
    function units(text) {
        return text.trim().replace(".", ",").replace(/([\d,]+)\s*([kKMGT]?)i?B/, (all, n, u) => n + " " + (u === "" ? "o" : u.toUpperCase() === "K" ? "Ko" : u + "o"))
    }
    function size(bytes) {
        const u = ["o", "Ko", "Mo", "Go", "To"]
        let i = 0
        while (bytes >= 1000 && i < u.length - 1) {
            bytes /= 1000
            i++
        }
        return (i > 1 && bytes < 10 ? bytes.toFixed(1).replace(".", ",") : Math.round(bytes)) + " " + u[i]
    }
    function span(ms) {
        const min = Math.floor(ms / 60000)
        return min < 1 ? "moins d’une minute" : min < 60 ? min + " min" : min < 1440 ? Math.floor(min / 60) + " h" : Math.floor(min / 1440) + " j"
    }
    function stateText(c) {
        if (busy[c.key])
            return busy[c.key]
        if (c.state === "restarting")
            return "Redémarre en boucle (code " + c.exitCode + ")"
        if (c.paused)
            return "En pause"
        if (c.running)
            return (c.health === "unhealthy" ? "En mauvaise santé" : c.health === "starting" ? "Démarre" : "Actif") + " depuis " + span(now - c.started)
        if (c.state === "created")
            return "Jamais démarré"
        if (c.oom)
            return "Arrêté : mémoire dépassée"
        // 137 et 143 : arrêt demandé
        return (crashed(c) ? "Planté (code " + c.exitCode + ")" : "Arrêté") + (c.finished > 0 ? " il y a " + span(now - c.finished) : "")
    }
    function crashed(c) {
        return c.oom || c.state === "restarting" || !c.running && c.state !== "created" && ![0, 137, 143, 130].includes(c.exitCode)
    }
    function kanji(c) {
        return crashed(c) || c.health === "unhealthy" ? "危" : c.paused ? "休" : c.running ? "動" : "眠"
    }

    // ── Ports ──

    readonly property var portList: {
        const out = []
        for (const c of containers)
            for (const p of c.ports)
                out.push(Object.assign({ key: c.key + p.ip + p.host + p.port + p.proto, container: c }, p))
        return out.sort((a, b) => (b.container.running - a.container.running) || Number(a.host) - Number(b.host))
    }
    // Bases de données et autres services qui ne s'ouvrent pas dans un navigateur
    function isWeb(p) {
        return p.proto === "tcp" && !["21", "22", "25", "53", "465", "587", "993", "1433", "1521", "1883", "3306", "5432", "5672", "6379", "9092", "11211", "25565", "27017"].includes(p.port)
    }
    function address(p) {
        const host = p.everywhere || p.local ? "localhost" : p.ip.includes(":") ? "[" + p.ip + "]" : p.ip
        return host + ":" + p.host
    }
    function openPort(p) {
        if (isWeb(p))
            Quickshell.execDetached(["xdg-open", (/^(443|8443|9443)$/.test(p.port) ? "https://" : "http://") + address(p)])
        else
            copy(address(p))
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
    function shell(c) {
        Quickshell.execDetached(DockerConfig.terminal.concat(["docker", "exec", "-it", c.key, "sh", "-c", "command -v bash >/dev/null && exec bash || exec sh"]))
    }
    // Commande root dans un terminal, où taper son mot de passe
    function asRoot(command) {
        Quickshell.execDetached(DockerConfig.terminal.concat(["sh", "-c", 'echo "$1"; sh -c "$1"; echo; echo "Entrée pour fermer"; read -r _', "sh", command]))
    }
    // Bouton de l'écran d'erreur
    function fix() {
        asRoot(problem === "denied" ? "sudo usermod -aG docker " + Quickshell.env("USER") : "sudo systemctl enable --now docker")
    }
    function openFolder(path) {
        Quickshell.execDetached(["xdg-open", path])
    }

    IpcHandler {
        target: "docker"

        function toggle(): void {
            DockPanel.toggleFromShortcut("docker")
        }
    }
}
