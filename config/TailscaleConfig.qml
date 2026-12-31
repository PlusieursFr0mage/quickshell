pragma Singleton
import Quickshell

// Réglages du panneau Tailscale
Singleton {
    // Terminal pour SSH et les commandes qui demandent ton mot de passe
    readonly property var terminal: ["kitty"]
    // Nom d'utilisateur pour SSH. Vide : le même que sur cet ordinateur
    readonly property string sshUser: ""
    // Dossier des fichiers reçus. Vide : ton dossier de téléchargements
    readonly property string downloads: ""
}
