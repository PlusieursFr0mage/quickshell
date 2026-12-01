import QtQuick
import qs.config
import qs.services

Item {
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    height: Theme.topSize

    Text {
        anchors.centerIn: parent
        text: Qt.formatDateTime(Time.now, "ddd d MMM  HH:mm")
        color: Theme.textColor
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }

    BarStats {
        anchors.left: parent.left
        anchors.leftMargin: Theme.barStatsMarginLeft
        anchors.verticalCenter: parent.verticalCenter
    }
}
