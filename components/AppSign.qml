import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.config

// Dessin d'une application courante, sinon son vrai logo, sinon son initiale
Item {
    id: root
    property string program: ""         // commande ou identifiant de fenêtre
    property var entry: program !== "" ? DesktopEntries.heuristicLookup(program) || null : null
    property string icon: ""            // nom d'icône de secours
    property color color: Theme.textColor
    property real size: 21

    readonly property string sign: {
        const name = (program + " " + (entry ? entry.id : "")).toLowerCase()
        const known = [["term", /kitty|foot|alacritty|konsole|ghostty|wezterm|terminal/], ["web", /firefox|helium|chrom|browser|zen|brave|vivaldi/], ["folder", /nautilus|thunar|dolphin|nemo|files/],
            ["page", /obsidian|notes|writer|gedit|text-?editor/], ["code", /code|zed|codium|jetbrains|emacs|vim|qtcreator/], ["mail", /mail|thunderbird|outlook|geary/],
            ["vm", /virt-|virt_|qemu/], ["play", /mpv|vlc|celluloid|totem/], ["note", /spotify|rhythmbox|music/], ["record", /obs(?!idian)/], ["image", /gimp|inkscape|loupe|eog/], ["gear", /settings|control-center/]]
            .find(k => k[1].test(name))
        return known ? known[0] : ""
    }
    readonly property string source: {
        for (const name of [entry ? entry.icon : "", icon, program.toLowerCase()]) {
            if (!name)
                continue
            if (name.startsWith("/"))
                return "file://" + name
            const path = Quickshell.iconPath(name, true)
            if (path !== "")
                return path
        }
        return ""
    }

    implicitWidth: size
    implicitHeight: size

    Sign {
        anchors.fill: parent
        visible: root.sign !== ""
        text: root.sign
        color: root.color
        font.pixelSize: root.size
    }
    IconImage {
        anchors.fill: parent
        visible: root.sign === "" && root.source !== ""
        source: visible ? root.source : ""
    }
    Text {
        anchors.centerIn: parent
        visible: root.sign === "" && root.source === ""
        text: (root.entry ? root.entry.name : root.program).charAt(0).toUpperCase()
        color: root.color
        font.family: Viseur.labelFont
        font.pixelSize: root.size * 0.9
    }
}
