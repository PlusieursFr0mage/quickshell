pragma Singleton
import Quickshell
import QtQuick

// Réglages du style viseur. Les couleurs viennent du thème (Theme.qml, Irogami)
Singleton {
    // Fond de l'horloge posée sur une image : 0 transparent, 1 opaque
    readonly property real clockOpacity: 0.72

    readonly property string labelFont: "Share Tech Mono"      // petites étiquettes en capitales
    readonly property string titleFont: "IBM Plex Sans"

    readonly property color rest: Qt.alpha(Theme.ivory, 0.12)  // carrés et barres au repos
    readonly property color alert: Theme.ivory.hslLightness < 0.5 ? "#c4160e" : "#ff4a3d"
    readonly property color half: Qt.alpha(Theme.ivory, 0.45)

    readonly property int batteryLine: 3                       // épaisseur du trait de batterie, tout en haut
    readonly property bool batteryNumber: true                 // pourcentage écrit à côté

    // Place laissée libre par les fenêtres sur les bords de l'écran
    readonly property var margins: ({ top: 26, left: 14 })
    readonly property int workspaces: 8                        // carrés des bureaux, en haut
    readonly property bool parallax: true                      // fond, grille et horloge suivent un peu la souris
    readonly property real travel: 28                          // course du fond, en pixels
    readonly property bool frame: true                         // cadre orange qui suit le pointeur

    // Caractères de DotText : 7 lignes de 5 points, en hexadécimal (NoesiphOS, MIT, © 2026 noesiph)
    readonly property var glyphs: ({
        "0": "0e11131519110e", "1": "040c040404040e", "2": "0e11010204081f", "3": "1f02040201110e", "4": "02060a121f0202",
        "5": "1f101e0101110e", "6": "0608101e11110e", "7": "1f010204080808", "8": "0e11110e11110e", "9": "0e11110f01020c",
        ":": "00000400040000", ".": "00000000000c0c", ",": "000000000c0408", "-": "0000001f000000", "+": "0004041f040400",
        "/": "01020204080810", "%": "18190204081303", " ": "00000000000000", "A": "0e11111f111111", "B": "1e11111e11111e",
        "C": "0e11101010110e", "D": "1c12111111121c", "E": "1f10101e10101f", "F": "1f10101e101010", "G": "0e11101711110f",
        "H": "1111111f111111", "I": "0e04040404040e", "J": "0702020202120c", "K": "11121418141211", "L": "1010101010101f",
        "M": "111b1515111111", "N": "11111915131111", "O": "0e11111111110e", "P": "1e11111e101010", "Q": "0e11111115120d",
        "R": "1e11111e141211", "S": "0f10100e01011e", "T": "1f040404040404", "U": "1111111111110e", "V": "11111111110a04",
        "W": "1111111515150a", "X": "11110a040a1111", "Y": "1111110a040404", "Z": "1f01020408101f", "·": "00000004000000",
        "?": "0e110102040004", "!": "04040404040004", "_": "0000000000001f", "'": "04040800000000", "°": "0c12120c000000"
    })
}
