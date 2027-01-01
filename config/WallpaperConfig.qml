pragma Singleton
import Quickshell

// Réglages du sélecteur de fonds d'écran (les couleurs et polices viennent de Theme.qml)
Singleton {
    // Dossier des fonds d'écran, chemin complet.
    readonly property string folder: "/home/asahi/Pictures/Wallpapers"
    readonly property int depth: 3                   // sous-dossiers parcourus

    // Transition awww au premier lancement, puis celles proposées (Tab pour changer)
    readonly property string transition: "grow"
    readonly property var transitions: ["grow", "outer", "wipe", "wave", "fade", "left", "random", "none"]
    readonly property real transitionDuration: 1.2   // secondes
    readonly property int transitionFps: 60
    readonly property string resize: "crop"          // crop | fit | stretch | no

    // Tranches
    readonly property int maxWidth: 1500             // largeur maximale du panneau
    readonly property real heightRatio: 0.42         // hauteur des tranches (part de l'écran)
    readonly property int sliceWidth: 104            // tranche au repos
    readonly property int slant: 44                  // inclinaison, en px
    readonly property int gap: 8                     // espace entre deux tranches
}
