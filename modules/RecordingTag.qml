import QtQuick
import qs.components
import qs.config
import qs.services

// Enregistrement OBS en cours, avec le bouton pour l'arrêter
Box {
    width: row.width + 24
    height: 34
    color: Theme.ink
    border.width: 1
    border.color: Theme.line

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 14

        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: (Obs.paused ? "EN PAUSE " : "ENREGISTRE ") + Obs.timecode
            color: Viseur.alert
        }
        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: "Arrêter"
            font.underline: true

            MouseArea {
                anchors.fill: parent
                anchors.margins: -8
                cursorShape: Qt.PointingHandCursor
                onClicked: Obs.toggleRecording()
            }
        }
    }
    Brackets {}
}
