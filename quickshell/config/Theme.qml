pragma Singleton
import Quickshell
import QtQuick

// Thème Ryoku : noir, ivoire, vermillon et or. Source unique des couleurs, polices et tailles.
Singleton {

    // ── Palette ─────────────────────────────────────────────
    readonly property color ink: "#000000"            // fond
    readonly property color ivory: "#e8e0cf"          // texte principal
    readonly property color muted: "#aeab94"          // texte secondaire
    readonly property color vermilion: "#e2342a"      // accent, sélection, enregistrement
    readonly property color gold: "#d9a441"           // accent secondaire
    readonly property color frameTint: "#ad000000"    // cadre : noir à 68 %
    readonly property color line: "#24e8e0cf"         // traits : ivoire à 14 %
    readonly property color menuBg: "#f2050404"       // menus déroulants
    readonly property color hover: "#1ae8e0cf"        // survol : ivoire à 10 %

    // ── Polices (noms tels qu'affichés par fc-list) ─────────
    readonly property string fontFamily: "Inter"
    readonly property string monoFont: "JetBrains Mono"
    readonly property string kanjiFont: "Noto Sans CJK JP"
    readonly property string clockFont: "Romildo Demo"
    readonly property int fontSize: 13
    readonly property int smallFontSize: 11

    // ── Cadre ───────────────────────────────────────────────
    readonly property int topSize: 44                 // barre
    readonly property int leftSize: 60                // dock
    readonly property int rightSize: 8
    readonly property int bottomSize: 8
    readonly property int radius: 18                  // coins intérieurs

    readonly property var edges: ({
        top: topSize,
        bottom: bottomSize,
        left: leftSize,
        right: rightSize
    })

    // ── Barre ───────────────────────────────────────────────
    readonly property int barPadding: 14              // marge du groupe de droite
    readonly property int barGap: 14                  // espace entre les éléments
    readonly property int barFocusMarginLeft: 14      // distance entre les espaces et l'application au focus
    readonly property int barFocusMaxWidth: 220

    readonly property int sealSize: 25                // sceau 力

    readonly property int barWorkspaceCount: 8
    readonly property var workspaceGlyphs: ["一", "二", "三", "四", "五", "六", "七", "八"]
    readonly property int workspaceSize: 24
    readonly property int workspaceRadius: 6

    readonly property int barMediaMaxWidth: 180

    // Moniteur CPU/RAM
    readonly property int statsDuration: 10           // secondes affichées
    readonly property int statsInterval: 500          // ms entre deux mesures
    readonly property int statsSamples: Math.round(statsDuration * 1000 / statsInterval) + 1
    readonly property int barGraphWidth: 54
    readonly property int barGraphHeight: 20
    readonly property color cpuColor: vermilion
    readonly property color ramColor: gold
    readonly property color gridColor: line

    // Réseau
    readonly property color networkGood: ivory
    readonly property color networkFair: gold
    readonly property color networkPoor: vermilion

    // Batterie
    readonly property int batteryLowLevel: 20
    readonly property int batteryCriticalLevel: 10
    readonly property color batteryNormal: ivory
    readonly property color batteryLow: gold
    readonly property color batteryCritical: vermilion

    // OBS
    readonly property string obsWebSocketUrl: "ws://127.0.0.1:4455"
    readonly property string obsIcon: "/home/asahi/.config/quickshell/obs.svg"   // vide = icône du système
    readonly property int obsIconSize: 17
    readonly property color obsRecording: vermilion

    // ── Recherche (lanceur façon Spotlight) ─────────────────
    readonly property int barSearchWidth: 320
    readonly property int barSearchHeight: 30
    readonly property int barSearchRadius: 9
    readonly property int launcherRowHeight: 36
    readonly property int launcherMaxResults: 7
    readonly property int menuRadius: 12
    readonly property int menuItemRadius: 7

    readonly property string searchEngineName: "Google"
    readonly property string searchUrl: "https://www.google.com/search?q=%s"
    readonly property string searchBrowserId: "helium"            // nom cherché parmi les applications
    readonly property var searchBrowserFallback: ["helium"]       // commande si l'application est introuvable
    readonly property string appImageDir: "/home/asahi/Apps"      // chemin complet du dossier d'AppImages

    // ── Dock ────────────────────────────────────────────────
    readonly property int dockItemSize: 40
    readonly property int dockItemRadius: 11
    readonly property int dockSpacing: 10

    // ── Widgets de bureau ───────────────────────────────────
    readonly property int widgetMargin: 40            // distance au dock
    readonly property int widgetBottomMargin: 40      // distance au bas de l'écran
    readonly property int widgetRadius: 24
    readonly property color glassTint: frameTint
    readonly property color glassBorder: line
    readonly property int clockFontSize: 88
}
