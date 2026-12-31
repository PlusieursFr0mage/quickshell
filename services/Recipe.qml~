pragma Singleton
import Quickshell
import QtQuick

// Traduit un conteneur en formulaire, et le formulaire en conteneur
Singleton {
    id: root

    // Découpe une commande comme le ferait un terminal (guillemets compris)
    function words(text) {
        const out = []
        const re = /\s*((?:"[^"]*"|'[^']*'|[^\s"'])+)/g
        let m
        while ((m = re.exec(text)) !== null)
            out.push(m[1].replace(/"([^"]*)"|'([^']*)'/g, (all, a, b) => a !== undefined ? a : b))
        return out
    }
    function sentence(list) {
        return (list || []).map(w => w === "" || /[\s"']/.test(w) ? (w.includes("'") ? '"' + w + '"' : "'" + w + "'") : w).join(" ")
    }
    function lines(text) {
        return text.split("\n").map(l => l.trim()).filter(l => l !== "" && !l.startsWith("#"))
    }
    function list(text) {
        return text.split(/[\s,;]+/).filter(t => t !== "")
    }

    // « [adresse:]port:portDuConteneur[/udp] », ou null
    function port(text) {
        const m = text.match(/^(?:(?:(\d+\.\d+\.\d+\.\d+|\[[0-9a-fA-F:]+\]):)?(\d{0,5}):)?(\d{1,5})(?:\/(tcp|udp|sctp))?$/)
        if (!m || Number(m[2] || 0) > 65535 || Number(m[3]) > 65535 || Number(m[3]) === 0)
            return null
        return { ip: (m[1] || "").replace(/[\[\]]/g, ""), host: m[2] || "", port: m[3], proto: m[4] || "tcp" }
    }
    function portText(p) {
        const ip = p.ip === "" || p.ip === "0.0.0.0" || p.ip === "::" ? "" : (p.ip.includes(":") ? "[" + p.ip + "]" : p.ip) + ":"
        return (ip !== "" || p.host !== "" ? ip + p.host + ":" : "") + p.port + (p.proto === "tcp" ? "" : "/" + p.proto)
    }

    // « 512m », « 1.5g » → octets ; 0 si vide, -1 si illisible
    function bytes(text) {
        if (text.trim() === "")
            return 0
        const m = text.trim().toLowerCase().replace(",", ".").match(/^(\d+(?:\.\d+)?)\s*([kmg]?)[bo]?$/)
        return m ? Math.round(Number(m[1]) * ({ "": 1, k: 1024, m: 1048576, g: 1073741824 })[m[2]]) : -1
    }
    function bytesText(n) {
        return !n ? "" : n % 1073741824 === 0 ? n / 1073741824 + "g" : Math.round(n / 1048576) + "m"
    }

    function empty() {
        return { name: "", image: "", ports: "", env: "", volumes: "", restart: "unless-stopped", memory: "", cpus: "", network: "", command: "" }
    }

    // Ce qui vient de l'image n'est pas montré : seulement ce qui a été réglé
    function fromContainer(raw, image) {
        const base = image && image.Config ? image.Config : {}
        const seen = {}
        const ports = []
        const bindings = raw.HostConfig.PortBindings || {}
        for (const key in bindings)
            for (const b of bindings[key] || []) {
                const text = portText({ ip: b.HostIp || "", host: b.HostPort || "", port: key.split("/")[0], proto: key.split("/")[1] || "tcp" })
                if (!seen[text])
                    ports.push(text)
                seen[text] = true
            }
        return {
            name: raw.Name.replace(/^\//, ""),
            image: raw.Config.Image,
            ports: ports.join(", "),
            env: (raw.Config.Env || []).filter(e => !(base.Env || []).includes(e)).join("\n"),
            // Les volumes sans nom suivent tout seuls (voir toBody)
            volumes: (raw.HostConfig.Binds || []).filter(b => !/^[0-9a-f]{64}:/.test(b)).join("\n"),
            restart: raw.HostConfig.RestartPolicy && raw.HostConfig.RestartPolicy.Name ? raw.HostConfig.RestartPolicy.Name : "no",
            memory: bytesText(raw.HostConfig.Memory),
            cpus: raw.HostConfig.NanoCpus ? String(raw.HostConfig.NanoCpus / 1e9) : "",
            network: raw.HostConfig.NetworkMode || "",
            command: same(raw.Config.Cmd, base.Cmd) ? "" : sentence(raw.Config.Cmd)
        }
    }

    // Premier problème du formulaire ; vide si tout est bon
    function problem(f) {
        if (f.image.trim() === "" || /\s/.test(f.image.trim()))
            return "Donne le nom d’une image, par exemple nginx:alpine"
        if (f.name.trim() !== "" && !/^[a-zA-Z0-9][a-zA-Z0-9_.-]+$/.test(f.name.trim()))
            return "Nom invalide : lettres, chiffres, tirets et points seulement"
        const badPort = list(f.ports).find(p => port(p) === null)
        if (badPort !== undefined)
            return "Port illisible : « " + badPort + " ». Exemple : 8080:80"
        const badEnv = lines(f.env).find(e => !/^[^=\s]+(=|$)/.test(e))
        if (badEnv !== undefined)
            return "Variable illisible : « " + badEnv + " ». Exemple : TZ=Europe/Paris"
        const badVolume = lines(f.volumes).find(v => !/^[^:]+:\/[^:]*(:[a-zA-Z,]+)?$/.test(v))
        if (badVolume !== undefined)
            return "Volume illisible : « " + badVolume + " ». Exemple : /home/moi/site:/data"
        const memory = bytes(f.memory)
        if (memory < 0 || memory > 0 && memory < 6291456)
            return "Mémoire invalide : 512m ou 2g (6m au minimum)"
        if (f.cpus.trim() !== "" && !(Number(f.cpus.replace(",", ".")) > 0))
            return "Nombre de processeurs invalide : 1.5 par exemple"
        return ""
    }

    // « ~/ » n'est compris que par un terminal
    function volume(text) {
        return text.replace(/^~(?=\/)/, Quickshell.env("HOME"))
    }

    // Arguments de « docker run »
    function runArguments(f) {
        const a = ["run", "-d"]
        if (f.name.trim() !== "")
            a.push("--name", f.name.trim())
        for (const p of list(f.ports))
            a.push("-p", p)
        for (const e of lines(f.env))
            a.push("-e", e)
        for (const v of lines(f.volumes))
            a.push("-v", volume(v))
        if (f.restart !== "no")
            a.push("--restart", f.restart)
        if (f.memory.trim() !== "")
            a.push("--memory", String(bytes(f.memory)))
        if (f.cpus.trim() !== "")
            a.push("--cpus", f.cpus.trim().replace(",", "."))
        if (f.network !== "")
            a.push("--network", f.network)
        return a.concat([f.image.trim()], words(f.command))
    }

    // Changements applicables sans recréer : nom, redémarrage, limites (mais pas les retirer)
    function live(before, after) {
        const hot = ["name", "restart", "memory", "cpus"]
        return Object.keys(before).every(k => before[k] === after[k] || hot.includes(k))
            && !(before.memory !== "" && after.memory === "") && !(before.cpus !== "" && after.cpus === "")
    }
    function updateArguments(before, after) {
        const a = []
        if (before.restart !== after.restart)
            a.push("--restart", after.restart)
        if (before.memory !== after.memory)
            a.push("--memory", String(bytes(after.memory)), "--memory-swap", String(bytes(after.memory) * 2))
        if (before.cpus !== after.cpus)
            a.push("--cpus", after.cpus.trim().replace(",", "."))
        return a
    }

    function same(a, b) {
        return JSON.stringify(a || null) === JSON.stringify(b || null)
    }

    // Configuration complète pour l'API de Docker : l'ancienne, plus les champs modifiés
    function toBody(raw, image, before, f) {
        const base = image && image.Config ? image.Config : {}
        const c = JSON.parse(JSON.stringify(raw.Config))
        const h = JSON.parse(JSON.stringify(raw.HostConfig))

        // Les valeurs reprises de l'ancienne image laissent place à celles de la nouvelle
        for (const key of ["Cmd", "Entrypoint", "WorkingDir", "User", "Healthcheck", "StopSignal", "Shell", "Volumes"])
            if (same(c[key], base[key]))
                delete c[key]
        c.Env = lines(f.env)
        const labels = {}
        for (const key in c.Labels || {})
            if ((base.Labels || {})[key] !== c.Labels[key])
                labels[key] = c.Labels[key]
        c.Labels = labels
        c.Image = f.image.trim()
        if (f.command !== before.command) {
            if (words(f.command).length > 0)
                c.Cmd = words(f.command)
            else
                delete c.Cmd
        }
        // Nom d'hôte donné par Docker (identifiant), ou imposé par le réseau partagé
        if (c.Hostname === raw.Id.slice(0, 12) || /^(host|container:)/.test(f.network))
            delete c.Hostname
        delete c.MacAddress

        if (f.ports !== before.ports) {
            const exposed = {}
            for (const key in c.ExposedPorts || {})
                if (!(h.PortBindings || {})[key] || (base.ExposedPorts || {})[key])
                    exposed[key] = {}
            h.PortBindings = {}
            for (const text of list(f.ports)) {
                const p = port(text)
                const key = p.port + "/" + p.proto
                exposed[key] = {}
                h.PortBindings[key] = (h.PortBindings[key] || []).concat([{ HostIp: p.ip, HostPort: p.host }])
            }
            c.ExposedPorts = exposed
        }

        h.Binds = lines(f.volumes).map(v => volume(v))
        // Volumes sans nom : créés avec le conteneur, ils contiennent peut-être des données
        const taken = h.Binds.map(b => b.split(":")[1]).concat((h.Mounts || []).map(m => m.Target))
        const removed = lines(before.volumes).map(b => b.split(":")[1])
        for (const m of raw.Mounts || [])
            if (m.Type === "volume" && !taken.includes(m.Destination) && !removed.includes(m.Destination))
                h.Binds.push(m.Name + ":" + m.Destination + (m.RW ? "" : ":ro"))

        if (f.restart !== before.restart)
            h.RestartPolicy = { Name: f.restart, MaximumRetryCount: 0 }
        if (f.memory !== before.memory) {
            h.Memory = bytes(f.memory)
            h.MemorySwap = h.Memory * 2
        }
        if (f.cpus !== before.cpus)
            h.NanoCpus = Math.round(Number(f.cpus.trim().replace(",", ".") || 0) * 1e9)

        const ends = {}
        if (f.network !== before.network) {
            h.NetworkMode = f.network === "" ? "bridge" : f.network
        } else if (!/^(host|none|container:)/.test(h.NetworkMode)) {
            const nets = raw.NetworkSettings.Networks || {}
            for (const name in nets)
                ends[name] = {
                    IPAMConfig: nets[name].IPAMConfig, Links: nets[name].Links, DriverOpts: nets[name].DriverOpts,
                    Aliases: (nets[name].Aliases || []).filter(a => a !== raw.Id.slice(0, 12))
                }
        }
        return JSON.stringify(Object.assign(c, { HostConfig: h, NetworkingConfig: { EndpointsConfig: ends } }))
    }
}
