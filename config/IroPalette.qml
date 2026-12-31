pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Couleurs actives, partagées par la barre, Kabegami et Irogami.
// Lues dans ~/.config/irogami/current.json et mises à jour en direct (fichier écrit par Irogami).
// Les valeurs ci-dessous (thème Ryoku) servent tant que ce fichier n'existe pas.
Singleton {
    id: root

    property color ink: "#000000"            // cadre
    property color lacquer: "#0b0908"        // cartouches, menus
    property color raised: "#141210"
    property color hover: "#1a1917"
    property color line: "#262420"           // filets
    property color lineStrong: "#3b3831"
    property color ivory: "#e8e0cf"          // texte
    property color ash: "#aeab94"            // texte secondaire
    property color faint: "#7d7a6b"
    property color vermilion: "#e2342a"      // accent
    property color accentText: "#ffffff"     // texte posé sur l'accent
    property color gold: "#d9a441"           // second accent
    property color alert: "#e2342a"          // batterie critique, enregistrement…
    property color warn: "#d9a441"           // batterie faible, réseau moyen

    // Passage d'un thème à l'autre en fondu
    Behavior on ink { ColorAnimation { duration: 350 } }
    Behavior on lacquer { ColorAnimation { duration: 350 } }
    Behavior on hover { ColorAnimation { duration: 350 } }
    Behavior on line { ColorAnimation { duration: 350 } }
    Behavior on ivory { ColorAnimation { duration: 350 } }
    Behavior on ash { ColorAnimation { duration: 350 } }
    Behavior on vermilion { ColorAnimation { duration: 350 } }
    Behavior on gold { ColorAnimation { duration: 350 } }

    function read(text) {
        let c
        try {
            c = JSON.parse(text).colors
        } catch (e) {
            return   // fichier absent, ou en cours d'écriture
        }
        const map = {
            ink: "ink", lacquer: "lacquer", raised: "raised", hover: "hover", line: "line",
            lineStrong: "lineStrong", text: "ivory", muted: "ash", faint: "faint", accent: "vermilion",
            accentText: "accentText", gold: "gold", alert: "alert", warn: "warn"
        }
        for (const key in map)
            if (/^#[0-9a-f]{6}$/i.test(c[key] || ""))
                root[map[key]] = c[key]
    }

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.config/irogami/current.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.read(text())
    }

    Component.onCompleted: read(file.text())
}
