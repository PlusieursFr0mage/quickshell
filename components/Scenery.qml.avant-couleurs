import QtQuick
import QtQuick.Window
import qs.config

// Image un peu plus grande que l'écran, qui glisse à l'opposé de la souris. Une nouvelle image
// apparaît en fondu par-dessus la précédente
Item {
    id: root
    property string path: ""
    property real tiltX: 0              // de -0,5 à 0,5
    property real tiltY: 0
    readonly property real travel: Viseur.parallax ? Viseur.travel : 0

    clip: true
    onPathChanged: load()
    Component.onCompleted: load()

    property bool second: false         // quelle image est devant
    function load() {
        const next = second ? first : other
        const url = path === "" ? "" : "file://" + path.split("/").map(encodeURIComponent).join("/")
        if ((second ? other : first).source.toString() === url) {
            next.source = ""        // retour à l'image déjà devant
            return
        }
        next.source = url
        if (url === "" || next.status === Image.Ready)
            second = !second
    }
    function ready(image) {
        // La nouvelle image est prête, et c'est toujours celle demandée
        if (image.status === Image.Ready && image === (second ? first : other))
            second = !second
    }

    Item {
        width: parent.width + 2 * root.travel
        height: parent.height + 2 * root.travel
        x: -root.travel * (1 + 2 * root.tiltX)
        y: -root.travel * (1 + 2 * root.tiltY)

        component Glide: NumberAnimation {
            duration: 420
            easing.type: Easing.OutCubic
        }
        Behavior on x { Glide {} }
        Behavior on y { Glide {} }

        component Picture: Image {
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            // Décodée à la taille de l'écran, pas en pleine résolution
            sourceSize: Qt.size(Math.round(width * Screen.devicePixelRatio), Math.round(height * Screen.devicePixelRatio))
            onStatusChanged: root.ready(this)
        }
        Picture {
            id: first
        }
        Picture {
            id: other
            opacity: root.second ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 600
                }
            }
        }
    }
}
