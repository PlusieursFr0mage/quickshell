import QtQuick
import qs.config

// Ligne dépliable du panneau Docker : kanji, nom, détail, à droite un contenu libre (side) ;
// un clic montre le reste
CutRect {
    id: root
    property string kanji: ""
    property bool on: false
    property bool alert: false
    property bool busy: false
    property string title: ""
    property string detail: ""
    property bool opened: false
    property alias side: sideRow.data
    default property alias extra: extraColumn.data
    signal clicked()

    height: 52 + (opened ? extraColumn.height + 12 : 0)
    radius: 10
    color: opened ? Theme.hover : mouse.containsMouse ? Theme.lacquer : "transparent"
    clip: true

    Behavior on height {
        NumberAnimation {
            duration: 260
            easing.type: Easing.OutCubic
        }
    }

    // Ligne ouverte : trait lumineux à gauche
    Rectangle {
        y: root.radius
        width: 2
        height: parent.height - y
        visible: root.opened
        color: Theme.vermilion
    }
    MouseArea {
        id: mouse
        width: parent.width
        height: 52
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    Text {
        id: glyph
        x: 10
        y: 13
        width: 24
        horizontalAlignment: Text.AlignHCenter
        text: root.kanji
        color: root.alert ? Theme.gold : root.on ? Theme.vermilion : Theme.mutedColor
        font.family: Theme.kanjiFont
        font.pixelSize: 19
        font.weight: root.on ? Font.Normal : Font.Light

        // Respire pendant une action
        SequentialAnimation on opacity {
            running: root.busy
            loops: Animation.Infinite
            alwaysRunToEnd: true
            NumberAnimation { to: 0.3; duration: 450; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1; duration: 450; easing.type: Easing.InOutSine }
        }
    }
    Column {
        anchors.left: glyph.right
        anchors.leftMargin: 10
        anchors.right: sideRow.left
        anchors.rightMargin: 10
        y: 9
        spacing: 2

        Text {
            width: parent.width
            elide: Text.ElideMiddle
            text: root.title
            color: root.on ? Theme.textColor : Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            font.weight: Font.DemiBold
        }
        Text {
            width: parent.width
            elide: Text.ElideRight
            text: root.detail
            color: root.alert ? Theme.gold : Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.smallFontSize
        }
    }
    Row {
        id: sideRow
        anchors.right: parent.right
        anchors.rightMargin: 10
        height: 52
        spacing: 10
    }
    Column {
        id: extraColumn
        x: 44
        y: 52
        width: parent.width - 56
        visible: root.height > 54
        spacing: 10
    }
}
