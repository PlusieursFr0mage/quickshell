pragma Singleton
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import QtQuick

// État du Bluetooth et actions sur les appareils
Singleton {
    id: root

    readonly property bool open: DockPanel.name === "bluetooth"
    property int page: 0                       // 0 appareils, 1 ajouter, 2 réglages
    property BluetoothDevice selected: null    // appareil affiché à droite
    property bool showUnnamed: false
    property string message: ""
    property bool failed: false

    // ── Adaptateur ──

    readonly property var adapters: Bluetooth.adapters.values
    property string adapterId: ""
    readonly property BluetoothAdapter adapter: adapters.find(a => a.adapterId === adapterId) || Bluetooth.defaultAdapter
    readonly property bool blocked: adapter !== null && adapter.state === BluetoothAdapterState.Blocked
    readonly property bool on: adapter !== null && adapter.enabled && !blocked
    readonly property bool scanning: on && adapter.discovering

    // ── Appareils ──

    readonly property var all: adapter ? adapter.devices.values : []
    readonly property var known: all.filter(d => isKnown(d)).sort((a, b) =>
        (b.connected - a.connected) || a.name.localeCompare(b.name))
    readonly property var others: all.filter(d => !isKnown(d))
    readonly property var unnamed: others.filter(d => !hasName(d))
    readonly property var found: others.filter(d => showUnnamed || hasName(d))
    readonly property var list: page === 1 ? found : known
    readonly property int connectedCount: known.filter(d => d.connected).length

    function isKnown(d) {
        return d.paired || d.connected || d.blocked
    }
    // Sans nom, BlueZ donne l'adresse avec des tirets
    function hasName(d) {
        return d.name !== "" && d.name.replace(/-/g, ":").toUpperCase() !== d.address.toUpperCase()
    }

    function tell(text, isError) {
        message = text
        failed = isError === true
        if (text !== "")
            messageTimer.restart()
    }

    function stateText(d) {
        if (d.pairing || d === joining)
            return "Appairage…"
        switch (d.state) {
        case BluetoothDeviceState.Connecting: return "Connexion…"
        case BluetoothDeviceState.Disconnecting: return "Déconnexion…"
        case BluetoothDeviceState.Connected: return "Connecté"
        }
        return d.blocked ? "Bloqué" : d.paired ? "Déconnecté" : "Disponible"
    }
    function isBusy(d) {
        return d.pairing || d === joining || d.state === BluetoothDeviceState.Connecting
            || d.state === BluetoothDeviceState.Disconnecting
    }
    function actionText(d) {
        if (d.pairing || d === joining)
            return "Annuler"
        return d.connected ? "Déconnecter" : d.paired ? "Connecter" : "Appairer"
    }

    // ── Actions ──

    property BluetoothDevice trying: null      // connexion demandée
    property BluetoothDevice joining: null     // appairage demandé

    // Bouton principal : la suite logique pour cet appareil
    function act(d) {
        if (!d || !on)
            return
        if (d.pairing || d === joining) {
            cancelJoin()
        } else if (isBusy(d) || d.blocked) {
            return
        } else if (d.connected) {
            d.disconnect()
        } else if (d.paired) {
            connectTo(d)
        } else {
            join(d)
        }
    }

    function connectTo(d) {
        tell("", false)
        // La recherche ralentit les connexions
        if (adapter.discovering)
            adapter.discovering = false
        d.connect()
        trying = d
    }

    function join(d) {
        if (joining)
            return
        tell("", false)
        joining = d
        if (adapter.discovering)
            adapter.discovering = false
        d.pair()
    }

    function cancelJoin() {
        const d = joining
        joining = null
        Agent.clear()
        if (d && d.pairing)
            d.cancelPair()
        tell("Appairage annulé", false)
        resumeScan()
    }

    function joined() {
        const d = joining
        joining = null
        Agent.clear()
        d.trusted = true        // se reconnectera tout seul
        page = 0
        selected = d
        if (d.connected)
            tell(d.name + " est appairé", false)
        else
            connectTo(d)
    }

    function forget(d) {
        const name = d.name
        if (selected === d)
            selected = null
        d.forget()
        tell(name + " a été oublié", false)
    }

    function rename(d, name) {
        const clean = name.trim()
        if (d && clean !== d.name)
            d.name = clean      // vide : BlueZ remet le nom d'origine
    }

    function setPower(value) {
        if (!adapter)
            return
        tell("", false)
        if (value && blocked)
            unblock.running = true
        else
            adapter.enabled = value
    }

    function resumeScan() {
        if (open && page === 1 && on && !adapter.discovering && !joining)
            adapter.discovering = true
    }

    function select(step) {
        const i = list.indexOf(selected)
        const next = list[Math.max(0, Math.min(list.length - 1, i + step))]
        if (next)
            selected = next
    }

    // La recherche et les codes d'appairage ne marchent que panneau ouvert
    onOpenChanged: {
        if (open) {
            tell("", false)
            Agent.start()
            resumeScan()
            return
        }
        if (joining) {
            const d = joining
            joining = null
            if (d.pairing)
                d.cancelPair()
        }
        if (adapter && adapter.discovering)
            adapter.discovering = false
        if (adapter && adapter.discoverable)
            adapter.discoverable = false
        Agent.stop()
    }

    onPageChanged: {
        selected = null
        if (page === 1)
            resumeScan()
        else if (adapter && adapter.discovering)
            adapter.discovering = false
    }
    onOnChanged: resumeScan()

    Component.onCompleted: {
        if (!open)
            return
        Agent.start()
        resumeScan()
    }

    // ── Suivi des demandes ──

    Connections {
        target: root.trying

        function onStateChanged() {
            const d = root.trying
            if (d.state === BluetoothDeviceState.Connected)
                root.tell(d.name + " est connecté", false)
            else if (d.state === BluetoothDeviceState.Disconnected)
                root.tell(d.name + " ne répond pas : vérifie qu’il est allumé et proche", true)
            else
                return
            root.trying = null
        }
    }

    Connections {
        target: root.joining

        function onPairedChanged() {
            if (root.joining.paired)
                Qt.callLater(root.checkJoin)
        }
        function onPairingChanged() {
            if (!root.joining.pairing)
                joinCheck.restart()
        }
    }

    function checkJoin() {
        if (joining && joining.paired)
            joined()
    }

    // L'état « appairé » peut arriver juste après la fin de l'appel
    Timer {
        id: joinCheck
        interval: 500
        onTriggered: {
            const d = root.joining
            if (!d)
                return
            if (d.paired) {
                root.joined()
                return
            }
            root.joining = null
            Agent.clear()
            root.tell("L’appairage avec " + d.name + " a échoué", true)
            root.resumeScan()
        }
    }

    Timer {
        id: messageTimer
        interval: 6000
        onTriggered: root.message = ""
    }

    // Mode avion ou touche Bluetooth : il faut d'abord lever le blocage
    Process {
        id: unblock
        command: ["sh", "-c", "PATH=$PATH:/usr/sbin:/sbin rfkill unblock bluetooth"]
        onExited: exitCode => {
            if (exitCode === 0)
                powerOn.start()
            else
                root.tell("Bluetooth bloqué : lance « rfkill unblock bluetooth »", true)
        }
    }
    Timer {
        id: powerOn
        interval: 400
        onTriggered: if (root.adapter) root.adapter.enabled = true
    }
}
