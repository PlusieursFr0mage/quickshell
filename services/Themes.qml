pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.config

// Thèmes : génération depuis une image, fichiers enregistrés, application aux programmes.
// Les scripts et les thèmes fournis sont ceux d'Irogami, qui sert aussi sans fenêtre (« irogami follow »)
Singleton {
    id: root

    // ── Réglages mémorisés ──
    property bool follow: true             // recalculer le thème quand le fond change
    property bool setWallpaper: true       // appliquer aussi l'image comme fond
    property string mode: "dark"
    property string scheme: "scheme-vibrant"

    // Styles de matugen : [option, nom affiché]
    readonly property var schemes: [
        ["scheme-vibrant", "Vif"],
        ["scheme-tonal-spot", "Équilibré"],
        ["scheme-fidelity", "Fidèle"],
        ["scheme-content", "Contenu"],
        ["scheme-expressive", "Expressif"],
        ["scheme-rainbow", "Arc-en-ciel"],
        ["scheme-fruit-salad", "Fruité"],
        ["scheme-neutral", "Neutre"],
        ["scheme-monochrome", "Monochrome"]
    ]

    // ── Données ──
    property var saved: []                 // thèmes fournis puis enregistrés
    property var active: null              // thème appliqué
    property var draft: null               // thème affiché dans l'aperçu
    property var apps: ({})                // { app: { state, message } }

    property string image: ""              // image choisie
    property var generated: []             // sorties de matugen, une par couleur source
    property int source: 0
    property string message: ""
    property bool failed: false
    readonly property bool busy: matugen.running || writer.running

    readonly property string app: Quickshell.env("HOME") + "/.local/share/irogami"
    readonly property string dataDir: Quickshell.env("HOME") + "/.config/irogami"
    readonly property string launcher: Quickshell.env("HOME") + "/.local/bin/irogami"    // connaît le chemin de matugen
    readonly property string script: app + "/lib/apply.sh"
    readonly property var colorKeys: ["ink", "lacquer", "raised", "hover", "line", "lineStrong", "text", "muted", "faint",
        "accent", "accentText", "link", "gold", "alert", "warn", "orange", "green", "cyan", "blue", "purple", "pink"]

    function tell(text, isError) {
        message = text
        failed = isError === true
    }

    // ── Depuis un fond d'écran ──

    function pickImage(path) {
        image = path
        source = 0
        generate()
    }

    function generate() {
        if (image === "")
            return
        if (matugen.running) {
            matugen.again = true   // le choix a changé pendant le calcul
            return
        }
        // matugen propose jusqu'à 4 couleurs sources ; la version 3 n'a pas l'option
        matugen.command = [launcher, "exec", "sh", "-c",
            'command -v matugen >/dev/null || { echo "matugen est introuvable" >&2; exit 1; }; '
            + 'n=0; for i in 0 1 2 3; do o=$(matugen image "$1" -t "$2" --json hex --dry-run -q --source-color-index $i </dev/null 2>/dev/null) || break; '
            + 'printf "%s\\036" "$o"; n=1; done; [ $n = 1 ] || exec matugen image "$1" -t "$2" --json hex --dry-run -q </dev/null',
            "sh", image, scheme]
        matugen.running = true
    }

    function readGenerated(text) {
        const list = []
        for (const part of text.split("\x1e")) {
            const start = part.indexOf("{")
            if (start < 0)
                continue
            try {
                list.push(JSON.parse(part.slice(start)))
            } catch (e) {
                console.warn("matugen : sortie illisible")
            }
        }
        generated = list
        if (list.length > 0)
            buildDraft()
    }

    function buildDraft() {
        const json = generated[source] || generated[0]
        if (!json)
            return
        draft = {
            name: image.split("/").pop().replace(/\.[^.]+$/, "").replace(/[-_]+/g, " "),
            mode: mode,
            colors: Generator.fromMatugen(json, mode),
            origin: { image: image, scheme: scheme, index: source }
        }
        tell("", false)
    }

    function setMode(value) {
        mode = value
        if (draft && draft.origin)
            buildDraft()
        saveSettings()
    }

    function setScheme(value) {
        scheme = value
        saveSettings()
        generate()
    }

    function setSource(index) {
        source = index
        buildDraft()
    }

    // ── Fichiers de thème ──

    function readThemes(text) {
        const list = []
        const parts = text.split("\x1e")
        for (let i = 0; i + 1 < parts.length; i += 2) {
            const path = parts[i].trim()
            try {
                const t = JSON.parse(parts[i + 1])
                if (t.colors)
                    list.push(complete(t, path))
            } catch (e) {
                tell("Fichier illisible : " + path.split("/").pop(), true)
            }
        }
        saved = list
    }

    // Un fichier peut ne donner que quelques couleurs : le reste vient de Ryoku ou de Washi
    function complete(t, path) {
        const mode = t.mode === "light" ? "light" : "dark"
        const base = saved.concat(defaults).find(x => x.mode === mode) || defaults[0]
        const c = {}
        for (const k of colorKeys)
            c[k] = /^#[0-9a-f]{6}$/i.test(t.colors[k] || "") ? t.colors[k].toLowerCase() : base.colors[k]
        if (t.colors.accent && !t.colors.accentText)
            c.accentText = Generator.textOn(c.accent)
        if (t.colors.accent && !t.colors.link)
            c.link = mode === "dark" ? Generator.mix(c.accent, "#ffffff", 0.2) : c.accent
        return {
            name: String(t.name || path.split("/").pop().replace(/\.json$/, "")),
            mode: mode, colors: c, origin: t.origin || null, path: path,
            own: path.startsWith(dataDir)
        }
    }

    readonly property var defaults: [
        { mode: "dark", colors: { ink: "#000000", lacquer: "#0b0908", raised: "#141210", hover: "#1a1917", line: "#262420", lineStrong: "#3b3831",
            text: "#e8e0cf", muted: "#aeab94", faint: "#7d7a6b", accent: "#e2342a", accentText: "#ffffff", link: "#ee5a4f", gold: "#d9a441",
            alert: "#e2342a", warn: "#d9a441", orange: "#e08a45", green: "#9db068", cyan: "#86b3a8", blue: "#86a5c0", purple: "#b197b8", pink: "#dd9a94" } },
        { mode: "light", colors: { ink: "#e8e0cf", lacquer: "#f7f2e7", raised: "#efe8d9", hover: "#ddd4c0", line: "#d6ccb7", lineStrong: "#b8ad95",
            text: "#1b1714", muted: "#5c5546", faint: "#7a7262", accent: "#c42a20", accentText: "#ffffff", link: "#b8241b", gold: "#8a5d0c",
            alert: "#c42a20", warn: "#8a5d0c", orange: "#a3530f", green: "#566a1e", cyan: "#2f6b5f", blue: "#35597a", purple: "#6f4c79", pink: "#9c4a44" } }
    ]

    function serialize(t) {
        return JSON.stringify({ name: t.name, mode: t.mode, origin: t.origin || undefined, colors: t.colors }, null, 4)
    }

    function save(name) {
        const clean = name.trim()
        if (!draft || clean === "")
            return
        const file = clean.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "") || "theme"
        const t = Object.assign({}, draft, { name: clean })
        draft = t
        files.exec(["sh", "-c", 'mkdir -p "$1/themes" && printf "%s\\n" "$3" > "$1/themes/$2.json"',
            "sh", dataDir, file, serialize(t)])
        tell("Enregistré dans ~/.config/irogami/themes/" + file + ".json", false)
    }

    function remove(theme) {
        if (theme.own)
            files.exec(["rm", "-f", "--", theme.path])
    }

    // ── Application ──

    function apply(t) {
        if (!t || writer.running)
            return
        const fromImage = t.origin && t.origin.image
        // Un thème fixe n'arrête pas le suivi : il vaut jusqu'au prochain changement de fond
        const args = ["current", serialize(t), "settings", settingsText()]
        const on = app => apps[app] && apps[app].state === "on"
        if (on("obsidian"))
            args.push("obsidian", Generator.obsidian(t))
        if (on("umbriel"))
            args.push("umbriel", Generator.umbriel(t))
        if (on("kitty"))
            args.push("kitty", Generator.kitty(t))
        if (on("gtk"))
            args.push("gtk", Generator.gtk(t))
        if (apps.matugen && apps.matugen.state === "ready" && useMatugen)
            args.push("matugen", (fromImage ? ["image", t.origin.image, t.mode, t.origin.scheme, t.origin.index]
                : ["color", t.colors.accent, t.mode, "scheme-tonal-spot", 0]).join("\t"))
        if (fromImage && setWallpaper)
            args.push("wallpaper", t.origin.image)
        active = t
        writer.command = [launcher, "exec", "sh", script, "run"].concat(args)
        writer.running = true
    }

    function readResult(text) {
        const errors = text.split("\n").map(l => l.split("\t")).filter(l => l[1] === "error")
        if (errors.length > 0)
            tell(errors.map(l => l[0] + " : " + l[2]).join("   "), true)
        else if (/^current\t/m.test(text))
            tell("« " + active.name + " » est appliqué", false)
        for (const e of errors)
            console.warn("irogami : " + e[0] + " : " + e[2])
    }

    // ── Applications ──

    property bool useMatugen: true

    function readStatus(text) {
        const next = {}
        for (const line of text.split("\n")) {
            const [app, state, info] = line.split("\t")
            if (app)
                next[app] = { state: state, message: info || "" }
        }
        apps = next
    }

    function toggleApp(app) {
        if (app === "matugen") {
            useMatugen = !useMatugen
            saveSettings()
            return
        }
        if (linker.running || !apps[app])
            return
        linker.linking = apps[app].state === "off" ? app : ""
        linker.command = ["sh", script, linker.linking !== "" ? "link" : "unlink", app]
        linker.running = true
    }

    // Écrit tout de suite les couleurs dans l'application qu'on vient de relier
    function linkDone(app, text) {
        const error = text.split("\n").map(l => l.split("\t")).find(l => l[1] === "error")
        if (error) {
            tell(error[2], true)
            return
        }
        const t = active || saved[0]
        if (app !== "" && t && Generator[app])
            writer.exec(["sh", script, "run", app, Generator[app](t)])
        else
            statusQuery.running = true
        tell("", false)
    }

    // ── Réglages ──

    function settingsText() {
        return JSON.stringify({ follow: follow, setWallpaper: setWallpaper, mode: mode, scheme: scheme, useMatugen: useMatugen }, null, 4)
    }
    function saveSettings() {
        settingsWriter.exec(["sh", script, "run", "settings", settingsText()])
    }
    function readActive() {
        try {
            active = JSON.parse(currentFile.text())
        } catch (e) {}
    }
    function readSettings() {
        try {
            const s = JSON.parse(settingsFile.text())
            follow = s.follow !== false
            setWallpaper = s.setWallpaper !== false
            useMatugen = s.useMatugen !== false
            mode = s.mode === "light" ? "light" : "dark"
            scheme = s.scheme || scheme
        } catch (e) {}
        readActive()
    }

    // À chaque ouverture : les fichiers ont pu changer entre-temps
    function refresh() {
        readSettings()
        draft = active
        message = ""
        statusQuery.running = true
        themeQuery.running = true
    }

    Component.onCompleted: refresh()
    Connections {
        target: DockPanel
        function onNameChanged() {
            if (DockPanel.name === "themes")
                root.refresh()
        }
    }

    FileView {
        id: settingsFile
        path: root.dataDir + "/settings.json"
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.readSettings()
        printErrors: false
    }
    FileView {
        id: currentFile
        path: root.dataDir + "/current.json"
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.readActive()
        printErrors: false
    }

    Process {
        id: matugen
        property string errors: ""
        property bool again: false

        stdout: StdioCollector {
            onStreamFinished: root.readGenerated(text)
        }
        stderr: StdioCollector {
            onStreamFinished: matugen.errors = text.trim()
        }
        onExited: exitCode => {
            if (again) {
                again = false
                Qt.callLater(root.generate)
                return
            }
            if (exitCode !== 0 && root.generated.length === 0)
                root.tell(errors.split("\n")[0] || "matugen a échoué", true)
        }
    }

    Process {
        id: writer

        stdout: StdioCollector {
            onStreamFinished: root.readResult(text)
        }
        onExited: statusQuery.running = true
    }

    Process {
        id: linker
        property string linking: ""

        stdout: StdioCollector {
            onStreamFinished: root.linkDone(linker.linking, text)
        }
    }

    Process {
        id: settingsWriter
    }

    Process {
        id: files
        onExited: themeQuery.running = true
    }

    Process {
        id: statusQuery
        command: [root.launcher, "exec", "sh", root.script, "status"]

        stdout: StdioCollector {
            onStreamFinished: root.readStatus(text)
        }
    }

    // Chaque thème : chemin, séparateur, contenu, séparateur
    Process {
        id: themeQuery
        command: ["sh", "-c",
            'for f in "$1"/*.json "$2"/themes/*.json; do [ -f "$f" ] && { printf "%s\\036" "$f"; cat "$f"; printf "\\036"; }; done',
            "sh", root.app + "/presets", root.dataDir]

        stdout: StdioCollector {
            onStreamFinished: root.readThemes(text)
        }
    }
}
