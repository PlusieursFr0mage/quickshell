pragma Singleton
import Quickshell
import QtQuick

// Thème Ryoku : noir, ivoire, vermillon et or ; Inter, JetBrains Mono et kanji.
// Tout est opaque. Les noms de propriétés sont ceux de ta configuration.
Singleton {

    // ── Palette Ryoku ───────────────────────────────────────
    readonly property color ink: IroPalette.ink           // fond
    readonly property color ivory: IroPalette.ivory         // texte principal
    readonly property color ash: IroPalette.ash           // texte secondaire
    readonly property color vermilion: IroPalette.vermilion     // actif, sélection, enregistrement
    readonly property color gold: IroPalette.gold          // second accent
    readonly property color line: IroPalette.line          // traits : ivoire à 14 % sur noir
    readonly property color lacquer: IroPalette.lacquer       // cartouches et menus
    readonly property color hover: IroPalette.hover         // survol : ivoire à 10 % sur noir
    readonly property color accentText: IroPalette.accentText    // texte sur fond vermillon

    // ── Polices ─────────────────────────────────────────────
    readonly property string fontFamily: "IBM Plex Sans"
    readonly property string monoFont: "IBM Plex Mono"
    readonly property string kanjiFont: "Noto Sans CJK JP"
    readonly property int fontSize: 13
    readonly property int smallFontSize: 11

    // ── Cadre ───────────────────────────────────────────────
    readonly property int topSize: 44
    readonly property int leftSize: 60
    readonly property int rightSize: 8
    readonly property int bottomSize: 8
    readonly property int radius: 18
    readonly property color tint: ink                // remplissage du cadre
    readonly property color frameEdge: line          // filet le long du bord intérieur

    readonly property var edges: ({
        top: topSize,
        bottom: bottomSize,
        left: leftSize,
        right: rightSize
    })

    // ── Cartouches de la barre ──────────────────────────────
    readonly property int backgroundSize: 30
    readonly property int backgroundRadius: 9
    readonly property int backgroundGap: 20
    readonly property color background: lacquer
    readonly property color glassBorder: line
    readonly property color glassTint: tint
    readonly property color textColor: ivory
    readonly property color mutedColor: ash

    readonly property int sealSize: 25               // sceau 力

    // Disposition : chaque élément se place à côté du précédent
    readonly property int barSpacing: 5             // espace entre deux éléments voisins
    readonly property int barStartMargin: 4          // entre le sceau et le premier élément
    readonly property int barEndMargin: 16           // entre le dernier élément et le bord droit
    readonly property int kanjiTagSize: 13           // petits kanji d'étiquette

    // ── Espaces de travail ──────────────────────────────────
    readonly property int barWorkspaceCount: 8
    readonly property var workspaceGlyphs: ["一", "二", "三", "四", "五", "六", "七", "八"]
    readonly property int workspaceSize: 24
    readonly property int workspaceRadius: 6
    readonly property color workspaceColor: vermilion

    // ── Moniteur système ────────────────────────────────────
    readonly property int statsDuration: 10          // secondes affichées
    readonly property int statsInterval: 500         // ms entre deux mesures
    readonly property int statsSamples: Math.round(statsDuration * 1000 / statsInterval) + 1
    readonly property int barGraphWidth: 96
    readonly property int barGraphHeight: 20
    readonly property color cpuColor: vermilion
    readonly property color ramColor: gold
    readonly property color gridColor: line

    // ── Média ───────────────────────────────────────────────
    readonly property int barMediaMaxWidth: 200
    readonly property color mediaColor: vermilion

    // ── Application au premier plan ─────────────────────────
    readonly property int barFocusMaxWidth: 160

    // ── Batterie ────────────────────────────────────────────
    readonly property int batteryLowLevel: 20
    readonly property int batteryCriticalLevel: 10
    readonly property color batteryCharging: gold
    readonly property color batteryLow: IroPalette.warn
    readonly property color batteryCritical: IroPalette.alert

    // ── Mode de disposition Umbriel ─────────────────────────
    readonly property color layoutMain: vermilion    // fenêtre principale du logo
    readonly property color layoutOther: ash         // autres fenêtres

    // ── Réseau ──────────────────────────────────────────────
    readonly property int barNetworkMaxWidth: 160
    readonly property color networkGood: ivory
    readonly property color networkFair: IroPalette.warn
    readonly property color networkPoor: IroPalette.alert

    // ── OBS ─────────────────────────────────────────────────
    readonly property string obsWebSocketUrl: "ws://127.0.0.1:4455"
    readonly property string obsIcon: "/home/asahi/.config/quickshell/obs.svg"   // vide = icône du système
    readonly property int obsIconSize: 17
    readonly property color obsRecording: IroPalette.alert
    readonly property color menuColor: lacquer

    // ── Recherche ───────────────────────────────────────────
    readonly property int barSearchWidth: 190
    readonly property int barSearchHeight: 30
    readonly property int searchResultsWidth: 320
    readonly property int launcherRowHeight: 36
    readonly property int launcherMaxResults: 7
    readonly property color launcherTint: lacquer
    readonly property color launcherSelection: vermilion
    readonly property int menuRadius: 12
    readonly property int menuItemRadius: 7

    readonly property string searchEngineName: "DuckDuckGo"
    readonly property string searchUrl: "https://duckduckgo.com/?q=!ppx%20%s"
    readonly property string searchBrowserId: "helium"            // nom cherché parmi les applications
    readonly property var searchBrowserFallback: ["helium"]       // commande si l'application est introuvable
    readonly property string appImageDir: "/home/asahi/Apps"      // chemin complet du dossier

    // ── Dock ────────────────────────────────────────────────
    readonly property int dockItemSize: 40
    readonly property int dockItemRadius: 11
    readonly property int dockSpacing: 10
    readonly property int dockPadding: 12
    readonly property int dockAnimationDuration: 520  // ms
    readonly property real dockBounce: 2.2           // force du rebond (1 = léger, 3 = très élastique)

    // ── Widgets de bureau ───────────────────────────────────
    readonly property int widgetRadius: 24
}
