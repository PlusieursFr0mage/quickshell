import QtQuick
import qs.config

// Page vide : grand dessin et explication
Column {
    id: root
    property string sign: ""
    property string title: ""
    property string detail: ""
    default property alias extra: slot.data

    spacing: 10

    Sign {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.sign
        color: Theme.line
        font.pixelSize: 84
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.title
        color: Theme.textColor
        font.family: Theme.fontFamily
        font.pixelSize: 15
        font.weight: Font.DemiBold
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 340
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: root.detail
        color: Theme.mutedColor
        font.family: Theme.fontFamily
        font.pixelSize: 12
    }
    Item {
        id: slot
        anchors.horizontalCenter: parent.horizontalCenter
        width: childrenRect.width
        height: childrenRect.height + 6
    }
}
