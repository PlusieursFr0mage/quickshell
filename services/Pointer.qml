pragma Singleton
import Quickshell
import QtQuick
import qs.config

// Place de la souris sur l'écran, par rapport au centre : de -0,5 à 0,5. Le fond et le voile la renseignent
Singleton {
    id: root
    property string output: ""
    property real x: 0
    property real y: 0

    function follow(screenName, point, width, height) {
        if (!Viseur.parallax || width < 1 || height < 1)
            return
        output = screenName
        x = Math.max(-0.5, Math.min(0.5, point.x / width - 0.5))
        y = Math.max(-0.5, Math.min(0.5, point.y / height - 0.5))
    }
}
