pragma Singleton
import Quickshell

// Réglages du panneau des machines virtuelles
Singleton {
    // Terminal pour la console et pour les commandes qui demandent ton mot de passe
    readonly property var terminal: ["kitty"]
    // Où vivent les machines : "qemu:///system" (celles de virt-manager), ou "qemu:///session"
    // (les tiennes seulement, sans droit particulier, réseau limité)
    readonly property string uri: "qemu:///system"
    // Valeurs proposées pour une nouvelle machine
    readonly property string memory: "4"        // Go
    readonly property string cores: "4"
    readonly property string disk: "40"         // Go
}
