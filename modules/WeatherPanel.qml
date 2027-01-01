import QtQuick
import qs.components
import qs.config
import qs.services

// Contenu du panneau météo
Item {
    id: content

    // Grand dessin du temps
    Sign {
        anchors.right: parent.right
        anchors.rightMargin: 18
        anchors.top: parent.top
        anchors.topMargin: 20
        text: Weather.sign
        font.pixelSize: 60
    }

    Text {
        id: place
        x: 16
        y: 18
        width: 170
        elide: Text.ElideRight
        text: Weather.city !== "" ? Weather.city : "Météo"
        color: Theme.mutedColor
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.weight: Font.Medium
    }

    DotText {
        id: degrees
        x: 16
        anchors.top: place.bottom
        anchors.topMargin: 12
        text: Weather.temperature.replace("–", "-")
        dot: 5
        gap: 1.5
    }

    Text {
        id: words
        x: 16
        anchors.top: degrees.bottom
        anchors.topMargin: 12
        width: 170
        elide: Text.ElideRight
        text: Weather.description
        color: Theme.textColor
        font.family: Theme.fontFamily
        font.pixelSize: 14
        font.weight: Font.DemiBold
    }

    // Minimum et maximum du jour
    Text {
        anchors.right: parent.right
        anchors.rightMargin: 20
        anchors.baseline: words.baseline
        visible: Weather.available
        text: Weather.available ? "↓" + Math.round(Weather.now.min) + "°  ↑" + Math.round(Weather.now.max) + "°" : ""
        color: Theme.mutedColor
        font.family: Theme.monoFont
        font.pixelSize: 12
    }

    Rectangle {
        id: rule
        x: 16
        anchors.top: words.bottom
        anchors.topMargin: 14
        width: parent.width - 36
        height: 1
        color: Theme.line
    }

    Row {
        anchors.left: rule.left
        anchors.right: rule.right
        anchors.top: rule.bottom
        anchors.topMargin: 12

        Repeater {
            model: Weather.available ? [
                ["Ressenti", Math.round(Weather.now.feels) + "°"],
                ["Humidité", Math.round(Weather.now.humidity) + " %"],
                ["Vent", Math.round(Weather.now.wind) + " km/h"]
            ] : []

            Column {
                required property var modelData
                width: rule.width / 3
                spacing: 3

                Text {
                    text: modelData[0]
                    color: Theme.mutedColor
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.smallFontSize
                }
                Text {
                    text: modelData[1]
                    color: Theme.textColor
                    font.family: Theme.monoFont
                    font.pixelSize: 13
                    font.weight: Font.Medium
                }
            }
        }
    }
}
