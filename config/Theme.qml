pragma Singleton
import Quickshell
import QtQuick

Singleton {

    // Épaisseur de chaque bord (la barre et le dock en font partie)
    readonly property int topSize: 32
    readonly property int leftSize: 56
    readonly property int rightSize: 8
    readonly property int bottomSize: 8
    readonly property int radius: 15

    // Accès par nom de bord : Theme.edges["top"]
    readonly property var edges: ({
        top: topSize,
        bottom: bottomSize,
        left: leftSize,
        right: rightSize
    })

    // Couleurs (#AARRGGBB)
    readonly property color tint: "#EA121212"
    readonly property color textColor: "#cdd6f4"
    readonly property color hover: "#20ffffff"

    // Texte et dock
    readonly property int fontSize: 14
    readonly property int dockItemSize: 32
    readonly property int dockSpacing: 10
    readonly property int dockPadding: 12
    
    // Moniteur système (barre)
    readonly property int statsDuration: 10          // secondes affichées
    readonly property int statsInterval: 500         // ms entre deux mesures
    readonly property int statsSamples: Math.round(statsDuration * 1000 / statsInterval) + 1

    readonly property int barGraphWidth: 96
    readonly property int barGraphHeight: 22
    readonly property int barStatsMarginLeft: 16     // distance au bord gauche de l'écran

    readonly property color cpuColor: "#89b4fa"
    readonly property color ramColor: "#fab387"
    readonly property color gridColor: "#20ffffff"
    readonly property color mutedColor: "#99cdd6f4"
}
