pragma Singleton
import Quickshell
import QtQuick

Singleton {

    // Épaisseur de chaque bord (la barre et le dock en font partie)
    readonly property int topSize: 36
    readonly property int leftSize: 56
    readonly property int rightSize: 8
    readonly property int bottomSize: 8
    readonly property int radius: 15
    readonly property int backgroundSize: topSize - 8
    readonly property int backgroundRadius: 5
    readonly property int backgroundGap: 20


    // Accès par nom de bord : Theme.edges["top"]
    readonly property var edges: ({
        top: topSize,
        bottom: bottomSize,
        left: leftSize,
        right: rightSize
    })

    // Couleurs (#AARRGGBB)
    readonly property color tint: "#EE080808"
    readonly property color textColor: "#ffffff"
    readonly property color hover: "#20ffffff"
    readonly property color background: "#161616"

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
    readonly property int barStatsMarginLeft: 64     // distance au bord gauche de l'écran

    readonly property color cpuColor: "#89b4fa"
    readonly property color ramColor: "#fab387"
    readonly property color gridColor: "#20ffffff"
    readonly property color mutedColor: "#99cdd6f4"

    // Média (barre)
    readonly property int barMediaMaxWidth: 200      // largeur max du texte
    readonly property int barMediaMarginLeft: 350  // distance au bord droit de l'écran
    readonly property color mediaColor: "#cba6f7"

    // Bureaux niri (barre)
    readonly property color workspaceColor: "#a6e3a1"

    // Batterie (barre)
    readonly property int barBatteryMarginRight: 16
    readonly property int batteryLowLevel: 20          // % : orange en dessous
    readonly property int batteryCriticalLevel: 10     // % : rouge en dessous
    readonly property color batteryCharging: "#a6e3a1"
    readonly property color batteryLow: "#fab387"
    readonly property color batteryCritical: "#f38ba8"
    readonly property int barWorkspaceCount: 8       // nombre de points affichés

    // Application au premier plan (barre)
    readonly property int barFocusMarginLeft: 350    // distance au bord gauche de l'écran
    readonly property int barFocusMaxWidth: 100     // largeur max du texte

    // Réseau (barre)
    readonly property int barNetworkGap: 20          // distance à la batterie
    readonly property int barNetworkMaxWidth: 160    // largeur max du texte
    readonly property color networkGood: "#a6e3a1"
    readonly property color networkFair: "#fab387"
    readonly property color networkPoor: "#f38ba8"
}
