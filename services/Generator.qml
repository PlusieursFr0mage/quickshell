pragma Singleton
import Quickshell
import QtQuick

// Transforme les couleurs de matugen en thème, et un thème en fichiers pour chaque application
Singleton {
    // ── Calculs de couleur ──
    function rgb(hex) {
        return [1, 3, 5].map(i => parseInt(hex.substr(i, 2), 16))
    }
    function mix(a, b, t) {
        const x = rgb(a), y = rgb(b)
        return "#" + x.map((v, i) => Math.round(v + (y[i] - v) * t).toString(16).padStart(2, "0")).join("")
    }
    function luminance(hex) {
        const [r, g, b] = rgb(hex).map(v => {
            v /= 255
            return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4)
        })
        return 0.2126 * r + 0.7152 * g + 0.0722 * b
    }
    function contrast(a, b) {
        const x = luminance(a), y = luminance(b)
        return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05)
    }
    // Blanc si possible, noir si l'accent est trop clair
    function textOn(hex) {
        return contrast(hex, "#ffffff") >= 3.4 ? "#ffffff" : "#000000"
    }
    function hsl(hex) {
        const [r, g, b] = rgb(hex).map(v => v / 255)
        const max = Math.max(r, g, b), min = Math.min(r, g, b), d = max - min, l = (max + min) / 2
        let h = 0
        if (d > 0)
            h = max === r ? ((g - b) / d + 6) % 6 : max === g ? (b - r) / d + 2 : (r - g) / d + 4
        const s = d === 0 ? 0 : d / (1 - Math.abs(2 * l - 1))
        return [Math.round(h * 60), Math.round(s * 100), Math.round(l * 100)]
    }

    // Teintes de la coloration syntaxique et des encadrés, rapprochées de l'accent
    readonly property var hues: ({
        dark: { orange: "#e08a45", green: "#9db068", cyan: "#86b3a8", blue: "#86a5c0", purple: "#b197b8", pink: "#dd9a94" },
        light: { orange: "#a3530f", green: "#566a1e", cyan: "#2f6b5f", blue: "#35597a", purple: "#6f4c79", pink: "#9c4a44" }
    })

    // Sortie de « matugen --json hex » (versions 3 et 4) vers nos couleurs
    function fromMatugen(json, mode) {
        const role = (name, m) => {
            const v = json.colors[name] ? json.colors[name][m || mode] : json.colors[m || mode][name]
            return typeof v === "string" ? v : v.color
        }
        const dark = mode === "dark"
        const c = dark ? {
            ink: mix(role("surface_container_lowest"), "#000000", 0.55),
            lacquer: role("surface_container_lowest"),
            raised: role("surface_container_low"),
            hover: role("surface_container"),
            line: role("surface_container_high"),
            lineStrong: role("outline_variant"),
            // Entre l'accent pastel du mode sombre et l'accent soutenu du mode clair
            accent: mix(role("primary", "light"), role("primary", "dark"), 0.35)
        } : {
            ink: role("surface_container_high"),
            lacquer: role("surface"),
            raised: role("surface_container_low"),
            hover: role("surface_container_highest"),
            line: mix(role("surface_container_highest"), role("outline_variant"), 0.5),
            lineStrong: role("outline_variant"),
            accent: role("primary")
        }
        c.text = role("on_surface")
        c.muted = role("on_surface_variant")
        c.faint = role("outline")
        c.accentText = textOn(c.accent)
        c.link = role("primary")
        c.gold = role("tertiary")
        c.alert = dark ? "#ef5a4c" : "#c42a20"
        c.warn = dark ? "#d9a441" : "#8a5d0c"
        for (const k in hues[mode])
            c[k] = mix(hues[mode][k], c.link, 0.25)
        return c
    }

    // ── Fichiers des applications ──

    function obsidian(t) {
        const c = t.colors, [h, s, l] = hsl(c.accent)
        const names = { ink: "ink", lacquer: "lacquer", raised: "raised", hover: "hover", line: "line", "line-strong": "lineStrong",
            text: "text", ash: "muted", faint: "faint", gold: "gold", link: "link", orange: "orange", green: "green",
            cyan: "cyan", blue: "blue", purple: "purple", pink: "pink" }
        return "/* irogami:début */\n/* " + t.name.replace(/\*\//g, "") + ", généré par Irogami */\n"
            + "body {\n\t--accent-h: " + h + ";\n\t--accent-s: " + s + "%;\n\t--accent-l: " + l + "%;\n}\n"
            + ".theme-dark,\n.theme-light {\n"
            + Object.keys(names).map(k => "\t--ryoku-" + k + ": " + c[names[k]] + ";").join("\n")
            + "\n\t--text-on-accent: " + c.accentText + ";\n}\n/* irogami:fin */"
    }

    function umbriel(t) {
        const c = t.colors
        return "# Généré par Irogami : " + t.name + "\n[colors]\n"
            + 'background = "' + c.lacquer + 'ff"\ntext_primary = "' + c.text + 'ff"\ntext_muted = "' + c.muted + 'ff"\n'
            + 'accent_primary = "' + c.accent + 'ff"\naccent_secondary = "' + c.gold + 'ff"\n'
            + '\n[colors.border]\nfocused = "' + c.accent + 'ff"\nunfocused = "' + c.line + 'ff"\nouter = "' + c.ink + 'ff"\n'
            + '\n[colors.overview]\nbadge = "' + c.accent + 'ff"'
    }

    function kitty(t) {
        const c = t.colors
        const lines = [["background", c.lacquer], ["foreground", c.text], ["cursor", c.accent], ["cursor_text_color", c.accentText],
            ["selection_background", c.accent], ["selection_foreground", c.accentText], ["url_color", c.link],
            ["active_border_color", c.accent], ["inactive_border_color", c.line],
            ["active_tab_background", c.accent], ["active_tab_foreground", c.accentText],
            ["inactive_tab_background", c.ink], ["inactive_tab_foreground", c.muted], ["tab_bar_background", c.ink]]
        const normal = [c.line, c.alert, c.green, c.warn, c.blue, c.purple, c.cyan, c.muted]
        const toward = t.mode === "dark" ? "#ffffff" : "#000000"
        normal.forEach((v, i) => lines.push(["color" + i, v]))
        normal.forEach((v, i) => lines.push(["color" + (i + 8), i === 0 ? c.faint : i === 7 ? c.text : mix(v, toward, 0.2)]))
        return "# Généré par Irogami : " + t.name + "\n" + lines.map(l => l.join(" ")).join("\n")
    }

    function gtk(t) {
        const c = t.colors
        const names = {
            accent_color: c.link, accent_bg_color: c.accent, accent_fg_color: c.accentText,
            window_bg_color: c.lacquer, window_fg_color: c.text, view_bg_color: c.lacquer, view_fg_color: c.text,
            headerbar_bg_color: c.ink, headerbar_fg_color: c.text, headerbar_backdrop_color: c.ink,
            sidebar_bg_color: c.ink, sidebar_fg_color: c.text, sidebar_backdrop_color: c.ink,
            secondary_sidebar_bg_color: c.ink, secondary_sidebar_fg_color: c.text,
            card_bg_color: c.raised, card_fg_color: c.text, popover_bg_color: c.raised, popover_fg_color: c.text,
            dialog_bg_color: c.lacquer, dialog_fg_color: c.text,
            destructive_color: c.alert, warning_color: c.warn, error_color: c.alert, success_color: c.green,
            theme_bg_color: c.lacquer, theme_fg_color: c.text, theme_base_color: c.lacquer, theme_text_color: c.text,
            theme_selected_bg_color: c.accent, theme_selected_fg_color: c.accentText, borders: c.line
        }
        return "/* Généré par Irogami : " + t.name.replace(/\*\//g, "") + " | mode: " + t.mode + " */\n"
            + Object.keys(names).map(k => "@define-color " + k + " " + names[k] + ";").join("\n")
    }
}
