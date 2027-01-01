pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Codes d'appairage. Quickshell ne sait pas y répondre lui-même :
// bluetoothctl sert d'agent, on lit ses questions et on lui envoie les réponses.
Singleton {
    id: root

    // "" | confirm | accept | service | pin | passkey | show
    property string kind: ""
    property string code: ""
    property int typed: 0            // chiffres déjà tapés sur le clavier distant
    property bool ready: false
    property string buffer: ""

    readonly property bool asking: kind !== ""

    function start() {
        buffer = ""
        ctl.running = true
    }

    function stop() {
        clear()
        ctl.running = false
    }

    function answer(text) {
        if (asking && kind !== "show")
            ctl.write(text + "\n")
        clear()
    }

    function clear() {
        kind = ""
        code = ""
        typed = 0
    }

    function ask(newKind, newCode) {
        kind = newKind
        code = newCode
    }

    function read(chunk) {
        buffer = (buffer + chunk).slice(-2000)
        // Le gris (1;30) entoure les chiffres déjà tapés : à lire avant d'enlever les couleurs
        const passkey = /Passkey: \x1b\[1;30m(\d*)\x1b\[1;37m(\d*)/
        const shown = (buffer.match(new RegExp(passkey, "g")) || [""]).pop().match(passkey)
        const text = buffer.replace(/\x1b\[[0-9;]*[A-Za-z]/g, "").replace(/[\x01\x02\r]/g, "")
        let m
        // bluetoothctl réaffiche ses questions : seule compte celle qui suit son annonce « Request… »

        if (!ready && /Agent registered/.test(text)) {
            ready = true
            ctl.write("default-agent\n")
        }
        if ((m = text.match(/Request confirmation[^]*\[agent\] Confirm passkey (\d+) \(yes\/no\)/)))
            ask("confirm", m[1])
        else if (/Request authorization[^]*\[agent\] Accept pairing \(yes\/no\)/.test(text))
            ask("accept", "")
        else if (/Authorize service\n[^]*\[agent\] Authorize service \S+ \(yes\/no\)/.test(text))
            ask("service", "")
        else if (/Request PIN code[^]*\[agent\] Enter PIN code:/.test(text))
            ask("pin", "")
        else if (/Request passkey[^]*\[agent\] Enter passkey/.test(text))
            ask("passkey", "")
        else if ((m = text.match(/\[agent\] PIN code: (\S+)\n/)))
            ask("show", m[1])
        else if (shown) {
            ask("show", shown[1] + shown[2])
            typed = shown[1].length
        } else if (/Request canceled/.test(text))
            clear()
        else
            return
        buffer = ""
    }

    Process {
        id: ctl
        command: ["bluetoothctl", "--agent", "KeyboardDisplay"]
        stdinEnabled: true

        // Les questions n'ont pas de retour à la ligne : on lit le flux brut
        stdout: SplitParser {
            splitMarker: ""
            onRead: data => root.read(data)
        }
        onExited: {
            root.ready = false
            root.clear()
        }
    }
}
