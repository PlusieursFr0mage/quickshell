pragma Singleton
import Quickshell

// Réglages du panneau Docker
Singleton {
    // Terminal pour entrer dans un conteneur et pour les commandes qui demandent ton mot de passe
    readonly property var terminal: ["kitty"]
    // Lignes de journal lues à l'ouverture
    readonly property int logLines: 500
    // Dossier proposé pour un nouveau fichier compose
    readonly property string composeFolder: Quickshell.env("HOME") + "/docker"
}
