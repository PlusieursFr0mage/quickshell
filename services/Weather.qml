pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.config

// Météo actuelle : position (ville réglée, sinon adresse Internet), puis Open-Meteo.
// Raccourci du panneau : qs ipc call weather toggle
Singleton {
    id: root

    // ── Données ──

    property string city: ""
    property var now: null          // { temperature, feels, humidity, wind, code, day, min, max }
    property var updated: null      // heure de la dernière mesure reçue
    property string problem: ""     // vide tant que tout va bien

    readonly property bool available: now !== null
    readonly property string temperature: available ? Math.round(now.temperature) + "°" : "–°"
    readonly property var sky: describe(available ? now.code : -1)
    readonly property string kind: sky[0]
    readonly property string kanji: sky[1]
    readonly property string description: available ? sky[2] : problem !== "" ? problem : "Chargement…"
    readonly property bool day: !available || now.day

    // Codes météo de l'OMM → [dessin, kanji, texte]
    function describe(code) {
        const day = now === null || now.day
        switch (code) {
        case 0: return ["clear", "晴", day ? "Ciel dégagé" : "Nuit claire"]
        case 1: return ["clear", "晴", "Peu nuageux"]
        case 2: return ["partly", "曇", "Éclaircies"]
        case 3: return ["cloud", "曇", "Couvert"]
        case 45: return ["fog", "霧", "Brouillard"]
        case 48: return ["fog", "霧", "Brouillard givrant"]
        case 51: case 53: case 55: return ["rain", "雨", "Bruine"]
        case 56: case 57: return ["rain", "雨", "Bruine verglaçante"]
        case 61: return ["rain", "雨", "Pluie faible"]
        case 63: return ["rain", "雨", "Pluie"]
        case 65: return ["rain", "雨", "Forte pluie"]
        case 66: case 67: return ["rain", "雨", "Pluie verglaçante"]
        case 71: return ["snow", "雪", "Neige faible"]
        case 73: return ["snow", "雪", "Neige"]
        case 75: return ["snow", "雪", "Forte neige"]
        case 77: return ["snow", "雪", "Neige en grains"]
        case 80: return ["rain", "雨", "Averses faibles"]
        case 81: return ["rain", "雨", "Averses"]
        case 82: return ["rain", "雨", "Fortes averses"]
        case 85: case 86: return ["snow", "雪", "Averses de neige"]
        case 95: case 97: return ["storm", "雷", "Orage"]
        case 96: case 99: return ["storm", "雷", "Orage et grêle"]
        }
        return ["cloud", "空", "Ciel inconnu"]
    }

    // Données anciennes (réveil de l'ordinateur) : on actualise à l'ouverture du panneau
    Connections {
        target: DockPanel

        function onNameChanged() {
            if (DockPanel.name === "weather" && (root.updated === null || Date.now() - root.updated.getTime() > WeatherConfig.refreshMinutes * 60000))
                root.refresh()
        }
    }

    IpcHandler {
        target: "weather"

        function toggle(): void {
            DockPanel.toggleFromShortcut("weather")
        }
        function refresh(): void {
            root.refresh()
        }
    }

    // ── Requêtes ──

    function refresh() {
        if (request.running)
            return
        if (WeatherConfig.city !== "")
            get("city", "https://geocoding-api.open-meteo.com/v1/search?count=1&language=fr&format=json&name=" + encodeURIComponent(WeatherConfig.city))
        else
            get("address", "http://ip-api.com/json?fields=status,city,lat,lon&lang=fr")
    }

    function get(step, url) {
        request.step = step
        request.command = ["curl", "-sfL", "--max-time", "15", url]
        request.running = true
    }

    function fail(text) {
        problem = text
        retry.restart()
    }

    function receive(step, data) {
        if (step === "weather") {
            const c = data.current
            now = {
                temperature: c.temperature_2m,
                feels: c.apparent_temperature,
                humidity: c.relative_humidity_2m,
                wind: c.wind_speed_10m,
                code: c.weather_code,
                day: c.is_day === 1,
                min: data.daily.temperature_2m_min[0],
                max: data.daily.temperature_2m_max[0]
            }
            updated = new Date()
            problem = ""
            return
        }

        const place = step === "city" ? (data.results || [])[0]
            : data.status === "success" ? { name: data.city, latitude: data.lat, longitude: data.lon } : null
        if (!place) {
            fail(step === "city" ? "Ville introuvable" : "Position introuvable")
            return
        }
        // Autre ville : les anciennes valeurs ne valent plus
        if (city !== "" && city !== place.name)
            now = null
        city = place.name
        get("weather", "https://api.open-meteo.com/v1/forecast?latitude=" + place.latitude + "&longitude=" + place.longitude
            + "&current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,wind_speed_10m"
            + "&daily=temperature_2m_max,temperature_2m_min&timezone=auto&forecast_days=1")
    }

    Process {
        id: request
        property string step: ""
        property string body: ""
        stdout: StdioCollector {
            onStreamFinished: request.body = text
        }
        // Après la fin de curl, pour pouvoir enchaîner la requête suivante
        onExited: code => Qt.callLater(root.handle, step, code)
    }

    function handle(step, code) {
        if (code !== 0) {
            fail("Météo injoignable")
            return
        }
        try {
            receive(step, JSON.parse(request.body))
        } catch (e) {
            console.warn("météo : réponse illisible", e)
            fail("Réponse illisible")
        }
    }

    Timer {
        interval: WeatherConfig.refreshMinutes * 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
    // Pas de réseau au démarrage, par exemple
    Timer {
        id: retry
        interval: 60000
        onTriggered: root.refresh()
    }
}
