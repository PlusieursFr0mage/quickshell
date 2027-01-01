import QtQuick
import qs.config
import qs.services

// Batterie, tout en haut de l'écran : valeurs communes aux deux styles, « reglette » et « cadre » (Look.battery).
// Couleur d'accent du thème, ou blanc quand le panneau central est ouvert ; rouge quand elle est presque vide
Item {
    id: root
    property bool menu: false           // panneau central ouvert sur cet écran
    readonly property int thick: Viseur.batteryLine
    readonly property int percent: Battery.percent
    readonly property bool low: !Battery.pluggedIn && percent <= Theme.batteryLowLevel
    property real level: Math.max(0, Math.min(1, Battery.level))
    property color tone: low ? Viseur.alert : menu ? Theme.ivory : Theme.vermilion
    readonly property color spark: menu ? Theme.vermilion : Theme.ivory
    // Le nombre ; en thème clair, du noir se perdrait sur une image sombre
    readonly property color ink: low || Look.light && !menu ? tone : Theme.ivory
    property real reach: 0              // éclat de la charge, de 0 à 1 le long du trait

    height: 28
    visible: Battery.available && BarState.shown

    Behavior on level {
        NumberAnimation {
            duration: 600
            easing.type: Easing.OutCubic
        }
    }
    Behavior on tone {
        ColorAnimation {
            duration: 300
        }
    }

    Loader {
        anchors.fill: parent
        sourceComponent: Look.battery === "cadre" ? frame : ruler
    }
    Component {
        id: ruler
        BatteryRuler {
            host: root
        }
    }
    Component {
        id: frame
        BatteryFrame {
            host: root
        }
    }

    // Un passage toutes les six secondes : l'écran n'est pas redessiné sans arrêt
    SequentialAnimation {
        running: Battery.charging && root.visible
        loops: Animation.Infinite
        onStopped: root.reach = 0

        NumberAnimation {
            target: root
            property: "reach"
            from: 0
            to: 1
            duration: 1800
            easing.type: Easing.InOutQuad
        }
        PauseAnimation {
            duration: 4200
        }
    }
}
