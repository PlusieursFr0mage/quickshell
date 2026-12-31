pragma Singleton
import Quickshell
import QtQuick

// Réglages du style irezumi. Les couleurs principales viennent du thème (Theme.qml, Irogami)
Singleton {
    readonly property bool cut: true                 // touche sci-fi : angles coupés, jauges segmentées. false : arrondis
    readonly property bool effects: true             // signal, balayage et kanji qui se décode à l'ouverture d'un panneau
    readonly property bool rules: true               // graduations : la journée en bas, le volume à droite
    readonly property bool waves: true               // vagues en bas des panneaux, carpe en filigrane

    // Bordure de la barre, du dock et des panneaux
    readonly property bool border: true
    readonly property color borderColor: Qt.lighter(Theme.line, 1.5)
    readonly property color borderFine: Theme.line

    // Pigments en plus de ceux du thème
    readonly property color indigo: "#66c9e8"        // mesures : mémoire vive, graphiques, ports
    readonly property color green: "#6fe0b4"         // connexion directe

    readonly property bool glow: true                // lueur autour de ce qui est actif

    readonly property string brushFont: Theme.kanjiFont   // grands kanji, en trait fin. "Yuji Boku" et Font.Normal : pinceau
    readonly property int brushWeight: Font.ExtraLight
    readonly property string titleFont: "Chakra Petch"
}
