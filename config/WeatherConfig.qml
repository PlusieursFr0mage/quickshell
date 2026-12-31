pragma Singleton
import Quickshell

// Réglages de la météo
Singleton {
    // Ta ville, par exemple "Lyon" ou "Saint-Étienne".
    // Vide : trouvée d'après ton adresse Internet, souvent approximative (et fausse avec un VPN)
    readonly property string city: ""

    readonly property int refreshMinutes: 15
    readonly property bool openAtStart: false     // panneau déjà sorti au démarrage

    // Taille du panneau, sans la bordure
    readonly property int panelWidth: 300
    readonly property int panelHeight: 210
}
