pragma Singleton
import Quickshell
import QtQuick
import QtWebSockets
import qs.config

Singleton {
    id: root

    // État exposé
    property bool connected: false        // connecté et identifié auprès d'OBS
    property bool authRequired: false     // OBS demande un mot de passe (non géré)
    property bool recording: false
    property bool paused: false
    property string timecode: ""          // "00:01:23"

    function send(op, data) {
        socket.sendTextMessage(JSON.stringify({ op: op, d: data }))
    }

    function request(type) {
        send(6, { requestType: type, requestId: type })
    }

    function toggleRecording() {
        request(recording ? "StopRecord" : "StartRecord")
    }

    function reset() {
        connected = false
        authRequired = false
        recording = false
        paused = false
        timecode = ""
    }

    function handle(msg) {
        switch (msg.op) {
        case 0: // Hello : on s'identifie (impossible si OBS exige un mot de passe)
            if (msg.d.authentication) {
                authRequired = true
                return
            }
            send(1, { rpcVersion: 1, eventSubscriptions: 64 })   // 64 = événements de sortie
            break
        case 2: // Identified
            connected = true
            request("GetRecordStatus")
            break
        case 5: // Événement
            if (msg.d.eventType === "RecordStateChanged") {
                recording = msg.d.eventData.outputActive
                paused = msg.d.eventData.outputState === "OBS_WEBSOCKET_OUTPUT_PAUSED"
                if (!recording)
                    timecode = ""
                else
                    request("GetRecordStatus")
            }
            break
        case 7: // Réponse
            if (msg.d.requestType === "GetRecordStatus" && msg.d.requestStatus.result) {
                recording = msg.d.responseData.outputActive
                paused = msg.d.responseData.outputPaused
                timecode = recording ? msg.d.responseData.outputTimecode.split(".")[0] : ""
            }
            break
        }
    }

    WebSocket {
        id: socket
        url: Theme.obsWebSocketUrl
        active: true

        onTextMessageReceived: message => {
            try {
                root.handle(JSON.parse(message))
            } catch (e) {
                console.warn("OBS : message illisible", e)
            }
        }
        onStatusChanged: {
            if (socket.status !== WebSocket.Open)
                root.reset()
        }
    }

    // Reconnexion automatique tant qu'OBS n'est pas lancé
    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: {
            if (socket.status !== WebSocket.Open && socket.status !== WebSocket.Connecting) {
                socket.active = false
                socket.active = true
            }
        }
    }

    // Durée de l'enregistrement, actualisée chaque seconde
    Timer {
        interval: 1000
        running: root.connected && root.recording
        repeat: true
        onTriggered: root.request("GetRecordStatus")
    }
}
