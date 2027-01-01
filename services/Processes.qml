pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Moniteur façon htop : processeurs, mémoire, processus. Ne mesure que lorsqu'on le regarde
Singleton {
    id: root
    readonly property bool open: DockPanel.name === "processes"
    readonly property bool watching: open || Hub.mode === "hub" && Hub.open.includes("system")

    // ── Machine ──
    property int ticks: 100             // par seconde
    property int page: 4096             // taille d'une page mémoire (16384 sur Apple Silicon)
    property string user: ""
    property real uptime: 0             // secondes
    property var load: [0, 0, 0]
    property var cores: []              // [{ user, system }], de 0 à 1
    property var memory: ({ total: 0, used: 0, cache: 0, swapTotal: 0, swapUsed: 0 })   // en Kio
    property int tasks: 0
    property int threads: 0
    property int running: 0

    // ── Processus ──
    property var byPid: ({})
    property var last: ({})             // mesure précédente : { ticks par processus, cœurs, uptime }
    property bool ready: false          // deux mesures sont nécessaires pour un pourcentage

    property string sort: "cpu"
    property bool reversed: false
    property bool tree: false
    property bool mine: false
    property string filter: ""
    property int selected: 0

    property string message: ""
    property bool failed: false

    readonly property var top: Object.values(byPid).sort((a, b) => b.cpu - a.cpu || b.res - a.res || a.pid - b.pid)
    readonly property var order: arrange(byPid, sort, reversed, tree, mine, filter)
    readonly property var current: byPid[selected] || null

    function compare(key, flip) {
        const text = key === "user" || key === "command" || key === "state"
        const up = text || key === "pid" || key === "pri" || key === "ni"
        const side = up !== flip ? 1 : -1
        return (a, b) => (text ? a[key].localeCompare(b[key]) : a[key] - b[key]) * side || a.pid - b.pid
    }
    function arrange(all, key, flip, asTree, onlyMine, text) {
        const q = text.trim().toLowerCase()
        const kept = Object.values(all).filter(p => (!onlyMine || p.user === user)
            && (q === "" || p.command.toLowerCase().includes(q) || String(p.pid) === q || p.user.toLowerCase() === q))
        kept.sort(compare(key, flip))
        if (!asTree)
            return kept.map(p => p.pid)
        // Arbre : chaque processus sous son parent, s'il est affiché
        const shown = new Set(kept.map(p => p.pid))
        const children = {}
        for (const p of kept) {
            const parent = shown.has(p.ppid) ? p.ppid : 0
            ;(children[parent] = children[parent] || []).push(p)
        }
        const out = []
        const walk = (pid, depth) => {
            for (const p of children[pid] || []) {
                p.depth = depth
                out.push(p.pid)
                walk(p.pid, depth + 1)
            }
        }
        walk(0, 0)
        return out
    }
    function sortBy(key) {
        reversed = sort === key ? !reversed : false
        sort = key
    }
    function move(step) {
        const i = order.indexOf(selected)
        selected = order.length === 0 ? 0 : order[i < 0 ? 0 : Math.max(0, Math.min(order.length - 1, i + step))]
    }

    // ── Écriture des valeurs, comme htop ──
    function size(kib) {
        if (kib < 1000)
            return Math.round(kib) + "K"
        const m = kib / 1024
        if (m < 1000)
            return (m < 10 ? m.toFixed(1) : Math.round(m)) + "M"
        return (m / 1024).toFixed(m / 1024 < 100 ? 1 : 0) + "G"
    }
    function clock(seconds) {
        const h = Math.floor(seconds / 3600)
        const m = Math.floor(seconds / 60) % 60
        const s = seconds % 60
        const two = n => String(n).padStart(2, "0")
        return h > 0 ? h + "h" + two(m) + ":" + two(Math.floor(s)) : m + ":" + s.toFixed(2).padStart(5, "0")
    }
    function since(seconds) {
        const d = Math.floor(seconds / 86400)
        return (d > 0 ? d + " j " : "") + [Math.floor(seconds / 3600) % 24, Math.floor(seconds / 60) % 60, Math.floor(seconds) % 60]
            .map(n => String(n).padStart(2, "0")).join(":")
    }

    // ── Lecture ──
    function read(text) {
        const parts = {}
        let lines = null
        for (const line of text.split("\n")) {
            if (/^@[a-z]+$/.test(line))
                lines = parts[line.slice(1)] = []
            else if (lines && line !== "")
                lines.push(line)
        }
        if (!parts.statm || !parts.cpu)
            return
        if (parts.fixe) {
            const f = parts.fixe[0].split(" ")
            ticks = Number(f[0]) || 100
            page = Number(f[1]) || 4096
            user = f[2] || ""
        }
        const now = Number(parts.uptime[0].split(" ")[0])
        const elapsed = last.uptime ? now - last.uptime : 0
        const self = Number(parts.soi[0])

        // Processeurs : part du temps depuis la mesure d'avant
        const raw = parts.cpu.filter(l => /^cpu\d/.test(l)).map(l => l.trim().split(/\s+/).slice(1, 9).map(Number))
        cores = raw.map((c, i) => {
            const old = last.cores && last.cores[i] || c
            const d = c.map((v, k) => Math.max(0, v - old[k]))
            const total = d.reduce((a, b) => a + b, 0)
            return total > 0 ? { user: (d[0] + d[1]) / total, system: (d[2] + d[5] + d[6] + d[7]) / total } : { user: 0, system: 0 }
        })

        // Mémoire : même calcul que htop
        const m = {}
        for (const l of parts.mem) {
            const [, key, value] = l.match(/^(\w+):\s+(\d+)/)
            m[key] = Number(value)
        }
        const cache = m.Cached + m.SReclaimable - m.Shmem
        memory = { total: m.MemTotal, used: Math.max(0, m.MemTotal - m.MemFree - m.Buffers - cache), cache: m.Buffers + cache,
            swapTotal: m.SwapTotal, swapUsed: m.SwapTotal - m.SwapFree - (m.SwapCached || 0) }

        const next = {}
        for (const l of parts.ps) {
            // Le nom peut contenir des espaces : il occupe toujours quinze colonnes
            const f = l.match(/^\s*(\d+)\s+(\d+)\s+(\d+)\s+(\S+)\s+(.{15}) ?(.*)$/)
            if (!f)
                continue
            const pid = Number(f[1]), ppid = Number(f[2])
            // Sans les fils du noyau, ni la mesure elle-même
            if (pid === 2 || ppid === 2 || pid === self || ppid === self)
                continue
            next[pid] = { pid: pid, ppid: ppid, threads: Number(f[3]), user: f[4], name: f[5].trim(), command: f[6] || f[5].trim(),
                pri: 0, ni: 0, state: "?", virt: 0, res: 0, shr: 0, cpu: 0, mem: 0, time: 0, depth: 0 }
        }
        const used = {}
        let active = 0
        for (const l of parts.stat) {
            const pid = Number(l.slice(6, l.indexOf("/", 6)))
            const p = next[pid]
            if (!p)
                continue
            const f = l.slice(l.lastIndexOf(")") + 2).split(" ")
            const spent = Number(f[11]) + Number(f[12])
            used[pid] = spent
            p.state = f[0]
            p.pri = Number(f[15])
            p.ni = Number(f[16])
            p.time = spent / ticks
            if (elapsed > 0 && last.used[pid] !== undefined)
                p.cpu = Math.max(0, 100 * (spent - last.used[pid]) / ticks / elapsed)
            if (p.state === "R")
                active++
        }
        for (const l of parts.statm) {
            const p = next[Number(l.slice(6, l.indexOf("/", 6)))]
            if (!p)
                continue
            const f = l.slice(l.indexOf(":") + 1).split(" ").map(v => Number(v) * page / 1024)
            p.virt = f[0]
            p.res = f[1]
            p.shr = f[2]
            p.mem = 100 * p.res / m.MemTotal
        }

        uptime = now
        load = parts.load[0].split(" ").slice(0, 3).map(Number)
        const list = Object.values(next)
        tasks = list.length
        threads = list.reduce((a, p) => a + p.threads, 0) - list.length
        running = active
        ready = elapsed > 0
        last = { uptime: now, cores: raw, used: used }
        byPid = next
    }

    onWatchingChanged: if (watching && !measure.running) {
        // Une mesure trop vieille donnerait une moyenne, pas l'instant présent
        last = {}
        measure.running = true
    }

    Process {
        id: measure
        running: root.watching
        command: ["sh", Quickshell.shellPath("lib/procs.sh")].concat(root.user === "" ? ["fixe"] : [])
        stdout: StdioCollector {
            onStreamFinished: root.read(text)
        }
        onExited: if (root.watching) again.restart()
    }
    // La deuxième mesure vient vite, puis toutes les 1,5 s comme htop
    Timer {
        id: again
        interval: root.ready ? 1500 : 350
        onTriggered: if (root.watching) measure.running = true
    }

    // ── Actions ──
    function tell(text, isError) {
        message = text
        failed = isError === true
        fade.restart()
    }
    function act(what, args) {
        if (doer.running)
            return
        doer.what = what
        doer.command = args
        doer.running = true
    }
    function finish(p, force) {
        if (p)
            act((force ? "Arrêt forcé demandé à " : "Fermeture demandée à ") + p.name, ["sh", "-c", 'kill -s "$1" "$2"', "sh", force ? "KILL" : "TERM", String(p.pid)])
    }
    // Priorité : de -20 (la plus haute) à 19 ; la monter demande les droits administrateur
    function renice(p, step) {
        if (!p)
            return
        const n = Math.max(-20, Math.min(19, p.ni + step))
        act("Priorité de " + p.name + " : " + n, ["renice", "-n", String(n), "-p", String(p.pid)])
    }

    Process {
        id: doer
        property string what: ""
        stderr: StdioCollector {
            id: complaint
        }
        onExited: code => {
            if (code === 0)
                root.tell(doer.what, false)
            else
                root.tell(/permi|permitted|autoris/i.test(complaint.text) ? "Refusé : il faut les droits administrateur" : "Impossible : " + (complaint.text.trim().split("\n").pop() || "code " + code), true)
        }
    }
    Timer {
        id: fade
        interval: 5000
        onTriggered: root.message = ""
    }
    onOpenChanged: {
        message = ""
        if (!open)
            filter = ""
    }
}
