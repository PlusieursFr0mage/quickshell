pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Projets Docker Compose : ceux des conteneurs présents, plus ceux déjà vus et retirés depuis
Singleton {
    id: root

    property var known: []          // [{ name, folder, files, envFile }]
    readonly property var list: known.map(p => {
        const members = Docker.containers.filter(c => c.project === p.name)
        return Object.assign({}, p, {
            key: "project:" + p.name,
            members: members,
            running: members.filter(c => c.running).length
        })
    }).sort((a, b) => (b.members.length > 0) - (a.members.length > 0) || a.name.localeCompare(b.name))

    // Lignes de la page : chaque projet suivi de ses conteneurs, puis les conteneurs isolés
    readonly property var rows: {
        const out = []
        for (const p of list) {
            out.push({ key: p.key, project: p, container: null })
            for (const c of p.members)
                out.push({ key: c.key, project: null, container: c })
        }
        const alone = Docker.containers.filter(c => c.project === "")
        if (alone.length > 0 && list.length > 0)
            out.push({ key: "alone", project: null, container: null })
        return out.concat(alone.map(c => ({ key: c.key, project: null, container: c })))
    }

    FileView {
        id: store
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/quickshell-docker/projects.json"
        blockLoading: true
        printErrors: false
    }
    Component.onCompleted: {
        try {
            known = JSON.parse(store.text())
        } catch (e) {
            // Premier lancement
        }
    }
    function save(next) {
        if (JSON.stringify(next) === JSON.stringify(known))
            return
        known = next
        store.setText(JSON.stringify(next, null, 2))
    }

    function learn(containers) {
        const next = known.slice()
        for (const c of containers) {
            if (c.project === "" || c.files.length === 0)
                continue
            const p = { name: c.project, folder: c.folder, files: c.files, envFile: c.envFile }
            const i = next.findIndex(k => k.name === c.project)
            if (i < 0)
                next.push(p)
            else
                next[i] = p
        }
        save(next)
    }
    function forget(p) {
        save(known.filter(k => k.name !== p.name))
    }

    // Projet d'après un fichier choisi
    function fromFile(path) {
        const folder = path.replace(/\/[^\/]*$/, "")
        const known_ = known.find(p => p.files.includes(path))
        const name = folder.split("/").pop().toLowerCase().replace(/[^a-z0-9_-]/g, "").replace(/^[_-]+/, "") || "projet"
        return known_ || { name: name, folder: folder, files: [path], envFile: "" }
    }

    function options(p) {
        const a = ["-p", p.name, "--project-directory", p.folder]
        for (const f of p.files)
            a.push("-f", f)
        for (const f of (p.envFile || "").split(",").filter(f => f !== ""))
            a.push("--env-file", f)
        return a
    }
    function compose(p, label, args, done) {
        return Docker.run("project:" + p.name, label, ["sh", Quickshell.shellPath("lib/docker/compose.sh")].concat(options(p), args), { done: done })
    }
    // Démarre ce qui existe, ou crée ce qui manque
    function up(p) {
        compose(p, "Démarrage…", ["up", "-d"], p.name + " démarré")
    }
    function stop(p) {
        compose(p, "Arrêt…", ["stop"], p.name + " arrêté")
    }
    function restart(p) {
        compose(p, "Redémarrage…", ["restart"], p.name + " redémarré")
    }
    // Retire conteneurs et réseau ; les volumes et le fichier restent
    function down(p) {
        compose(p, "Suppression…", ["down"], "Conteneurs de " + p.name + " supprimés, données gardées")
    }
    function upgrade(p) {
        Docker.run("project:" + p.name, "Mise à jour…", ["sh", "-c", 'lib=$1; shift; sh "$lib" "$@" pull --ignore-buildable && sh "$lib" "$@" up -d', "sh", Quickshell.shellPath("lib/docker/compose.sh")].concat(options(p)), { done: p.name + " à jour" })
    }
    // Vérifie le nouveau contenu, l'enregistre, puis relance si demandé
    function write(p, rank, text, launch, success) {
        return Docker.run("project:" + p.name, "Vérification…", ["sh", Quickshell.shellPath("lib/docker/save-compose.sh"), p.files[rank], String(rank)].concat(options(p)), {
            input: text.endsWith("\n") ? text : text + "\n",
            done: "Enregistré (l’ancienne version est en .bak)",
            success: () => {
                if (!known.some(k => k.name === p.name))
                    save(known.concat([{ name: p.name, folder: p.folder, files: p.files, envFile: p.envFile }]))
                success()
                if (launch)
                    compose(p, "Démarrage…", ["up", "-d", "--remove-orphans"], p.name + " à jour")
            }
        })
    }
}
