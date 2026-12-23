import QtQuick
import qs.components
import qs.services

// Heure, à l'extrémité droite de la barre
BarText {
    text: Qt.formatDateTime(Time.now, "HH:mm")
}
