import QtQuick
import qs.components
import qs.config
import qs.services

// Panneau Tailscale : en-tête et interrupteur, quatre pages, messages en bas
Item {
    id: root
    property int page: 0
    // Ce qui empêche d'aller plus loin : [kanji, titre, explication, bouton]
    readonly property var obstacle: ({
            missing: ["無", "Tailscale n’est pas installé", "Dans un terminal : sudo dnf install tailscale", ""],
            stopped: ["眠", "Le service est arrêté", "Il démarrera ensuite avec l’ordinateur.", "Démarrer"],
            login: ["鍵", "Aucun compte connecté", Tailscale.loggingIn ? "Termine la connexion dans ton navigateur." : "La page de connexion s’ouvrira dans ton navigateur.", Tailscale.loggingIn ? "Annuler" : "Se connecter"]
        })[Tailscale.problem !== "" ? Tailscale.problem : Tailscale.needsLogin ? "login" : ""] || null

    function solve() {
        if (Tailscale.problem === "stopped")
            Tailscale.startService()
        else if (Tailscale.loggingIn)
            Tailscale.cancelLogin()
        else
            Tailscale.login()
    }

    // Échap ferme le panneau quand il a le clavier
    Keys.onEscapePressed: DockPanel.name = ""

    // ── En-tête ──
    DecodeText {
        id: seal
        x: 16
        y: 9
        text: "網"
        tone: Tailscale.on ? Theme.vermilion : Theme.mutedColor
        font.pixelSize: 40
        font.weight: Irezumi.brushWeight
    }
    Column {
        anchors.left: seal.right
        anchors.leftMargin: 12
        anchors.right: power.left
        anchors.rightMargin: 12
        anchors.verticalCenter: seal.verticalCenter
        spacing: 3

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: Tailscale.self && Tailscale.usable ? Tailscale.shortName(Tailscale.self) : "Tailscale"
            color: Theme.textColor
            font.family: Irezumi.titleFont
            font.pixelSize: 17
            font.weight: Font.Bold
        }
        Text {
            width: parent.width
            elide: Text.ElideRight
            text: !Tailscale.usable ? "Réseau privé" : Tailscale.starting ? "Connexion…" : !Tailscale.on ? "Déconnecté"
                : Tailscale.exit !== null ? Tailscale.ip + "  →  " + Tailscale.exitName(Tailscale.exit) : Tailscale.ip
            color: Tailscale.on && Tailscale.exit !== null ? Theme.gold : Theme.mutedColor
            font.family: Theme.monoFont
            font.pixelSize: Theme.smallFontSize

            MouseArea {
                anchors.fill: parent
                enabled: Tailscale.on && Tailscale.ip !== ""
                cursorShape: Qt.PointingHandCursor
                onClicked: Tailscale.copy(Tailscale.ip)
            }
        }
    }
    Toggle {
        id: power
        anchors.right: parent.right
        anchors.rightMargin: 18
        anchors.verticalCenter: seal.verticalCenter
        visible: Tailscale.usable
        enabled: !Tailscale.working
        on: Tailscale.on || Tailscale.starting
        onClicked: Tailscale.setPower(!on)
    }

    // ── Droits : à régler une fois ──
    CutRect {
        id: rights
        readonly property bool needed: Tailscale.problem === "" && !Tailscale.allowed
        x: 16
        anchors.top: seal.bottom
        anchors.topMargin: 10
        width: parent.width - 34
        height: needed ? 48 : 0
        visible: needed
        radius: 10
        color: Theme.lacquer
        border.width: 1
        border.color: Theme.vermilion

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.right: allow.left
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            wrapMode: Text.WordWrap
            text: "Tailscale n’obéit qu’à root. Autorise ton compte, une seule fois."
            color: Theme.textColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.smallFontSize
        }
        Chip {
            id: allow
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            text: "Autoriser"
            selected: true
            onClicked: Tailscale.authorize()
        }
    }

    // ── Pages ──
    Row {
        id: tabs
        x: 16
        anchors.top: rights.bottom
        anchors.topMargin: rights.needed ? 10 : 2
        spacing: 6
        visible: root.obstacle === null

        Repeater {
            model: ["Appareils", "Sortie", "Réglages", "Compte"]

            Chip {
                required property string modelData
                required property int index
                text: modelData + (index === 0 && Tailscale.on ? "  " + Tailscale.onlineCount : "")
                selected: root.page === index
                onClicked: root.page = index
            }
        }
    }

    Loader {
        id: content
        x: root.page === 0 ? 8 : 18
        anchors.top: tabs.bottom
        anchors.topMargin: 12
        anchors.bottom: status.top
        anchors.bottomMargin: 8
        width: parent.width - x - (root.page === 0 ? 10 : 20)
        visible: root.obstacle === null
        sourceComponent: [devices, exit, settings, account][root.page]
        onLoaded: appear.restart()

        NumberAnimation on opacity {
            id: appear
            from: 0
            to: 1
            duration: 220
            easing.type: Easing.OutCubic
        }
    }
    ScrollMark {
        x: parent.width - 8
        offset: content.y
        page: content.visible ? content.item : null
    }
    Component { id: devices; TailscaleDevices {} }
    Component { id: exit; TailscaleExit {} }
    Component { id: settings; TailscaleSettings {} }
    Component { id: account; TailscaleAccount {} }

    // ── Rien à afficher pour l'instant ──
    Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 20
        visible: root.obstacle !== null
        spacing: 10

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.obstacle ? root.obstacle[0] : ""
            color: Theme.line
            font.family: Irezumi.brushFont
            font.pixelSize: 84
            font.weight: Irezumi.brushWeight
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.obstacle ? root.obstacle[1] : ""
            color: Theme.textColor
            font.family: Theme.fontFamily
            font.pixelSize: 15
            font.weight: Font.DemiBold
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 300
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: root.obstacle ? root.obstacle[2] : ""
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: 12
        }
        ActionButton {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.obstacle !== null && root.obstacle[3] !== ""
            text: root.obstacle ? root.obstacle[3] : ""
            primary: true
            onClicked: root.solve()
        }
    }

    // ── Message, ou alerte de Tailscale ──
    Text {
        id: status
        x: 18
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 10
        width: parent.width - 36
        wrapMode: Text.WordWrap
        maximumLineCount: 3
        elide: Text.ElideRight
        text: Tailscale.message !== "" ? Tailscale.message : Tailscale.usable && Tailscale.health.length > 0 ? "⚠ " + Tailscale.health[0] : Tailscale.usable && Tailscale.tailnet !== "" ? Tailscale.tailnet : " "
        color: Tailscale.message !== "" && Tailscale.failed ? Theme.vermilion : Tailscale.message === "" && Tailscale.health.length > 0 ? Theme.gold : Theme.mutedColor
        font.family: Theme.fontFamily
        font.pixelSize: Theme.smallFontSize
    }
}
