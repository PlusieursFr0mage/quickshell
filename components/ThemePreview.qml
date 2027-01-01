import QtQuick
import qs.config

// Bureau miniature dessiné avec les couleurs d'un thème (c)
Box {
    id: root
    property var c: ({})
    property string image: ""
    readonly property real u: width / 300       // tout suit la largeur

    implicitHeight: width * 0.62
    clip: true
    color: c.ink || "black"
    border.width: 1
    border.color: Theme.line

    // Fond d'écran ou couleur unie
    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        color: root.c.hover || "black"
        clip: true

        Image {
            anchors.fill: parent
            visible: root.image !== ""
            source: root.image === "" ? "" : "file://" + root.image.split("/").map(encodeURIComponent).join("/")
            sourceSize: Qt.size(560, 350)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
    }

    // Bureaux, en haut au milieu
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 3 * root.u

        Repeater {
            model: 6

            Rectangle {
                required property int index
                width: 8 * root.u
                height: (index === 0 ? 8 : index < 3 ? 4 : 2) * root.u
                color: index === 0 ? root.c.text || "white" : root.c.muted || "gray"
            }
        }
    }

    // Dock replié
    Column {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 3 * root.u

        Repeater {
            model: 5

            Rectangle {
                required property int index
                width: (index === 1 ? 8 : 4) * root.u
                height: 16 * root.u
                color: index === 1 ? root.c.text || "white" : root.c.muted || "gray"
            }
        }
    }

    // Fenêtre de notes
    Box {
        x: 40 * root.u
        y: 32 * root.u
        width: 130 * root.u
        height: 118 * root.u
        color: root.c.ink || "black"
        border.width: 1
        border.color: root.c.line || "gray"

        Brackets {
            color: root.c.text || "white"
            length: 10 * root.u
        }

        Column {
            x: 11 * root.u
            y: 11 * root.u
            spacing: 6 * root.u

            Text {
                text: "Dérivées"
                color: root.c.text || "white"
                font.family: Viseur.titleFont
                font.pixelSize: Math.max(1, 13 * root.u)
                font.weight: Font.Medium
            }
            Rectangle {
                width: 18 * root.u
                height: 1.5 * root.u
                color: root.c.accent || "red"
            }
            Text {
                text: "Texte, <font color='" + (root.c.link || "red") + "'>lien</font>"
                    + " et <font color='" + (root.c.gold || "yellow") + "'>#étiquette</font>"
                textFormat: Text.RichText
                color: root.c.text || "white"
                font.family: Theme.fontFamily
                font.pixelSize: Math.max(1, 8 * root.u)
            }
            Text {
                text: "Texte secondaire"
                color: root.c.muted || "gray"
                font.family: Theme.fontFamily
                font.pixelSize: Math.max(1, 8 * root.u)
            }
            Box {
                width: 50 * root.u
                height: 15 * root.u
                color: root.c.accent || "red"

                Text {
                    anchors.centerIn: parent
                    text: "Bouton"
                    color: root.c.accentText || "white"
                    font.family: Theme.fontFamily
                    font.pixelSize: Math.max(1, 7.5 * root.u)
                    font.weight: Font.DemiBold
                }
            }
        }
    }

    // Terminal
    Box {
        x: 180 * root.u
        y: 58 * root.u
        width: 104 * root.u
        height: 80 * root.u
        color: root.c.ink || "black"
        border.width: 1
        border.color: root.c.line || "gray"

        Column {
            x: 9 * root.u
            y: 9 * root.u
            spacing: 5 * root.u

            Repeater {
                model: [[["accent", 8], ["text", 34]], [["blue", 26], ["green", 18]], [["purple", 14], ["orange", 30]],
                    [["cyan", 40]], [["pink", 20], ["gold", 22]], [["faint", 50]]]

                Row {
                    required property var modelData
                    spacing: 4 * root.u

                    Repeater {
                        model: parent.modelData

                        Rectangle {
                            required property var modelData
                            width: modelData[1] * root.u
                            height: 4 * root.u
                            color: root.c[modelData[0]] || "gray"
                        }
                    }
                }
            }
        }
    }
}
