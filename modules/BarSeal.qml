import QtQuick
import qs.components
import qs.config

// Logo de la barre : une pivoine aux couleurs du thème, au-dessus du dock
Item {
    width: Theme.leftSize
    height: Theme.topSize

    PeonyIcon {
        anchors.centerIn: parent
    }
}
