import QtQuick
import qs.config

// Texte sur plusieurs lignes, à filet et à chasse fixe
CutRect {
    id: root
    property alias text: edit.text
    property alias edit: edit
    property string placeholder: ""
    property bool readOnly: false

    radius: 9
    color: "transparent"
    border.width: 1
    border.color: edit.activeFocus && !readOnly ? Theme.vermilion : Theme.line

    Flickable {
        id: flick
        anchors.fill: parent
        anchors.margins: 10
        anchors.rightMargin: 14
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        contentWidth: Math.max(width, edit.implicitWidth)
        contentHeight: Math.max(height, edit.implicitHeight)

        // Suit le curseur
        function follow(r) {
            if (contentY > r.y)
                contentY = r.y
            else if (contentY + height < r.y + r.height)
                contentY = r.y + r.height - height
            if (contentX > r.x)
                contentX = Math.max(0, r.x - 20)
            else if (contentX + width < r.x + r.width)
                contentX = r.x + r.width - width + 20
        }

        TextEdit {
            id: edit
            width: Math.max(flick.width, implicitWidth)
            height: Math.max(flick.height, implicitHeight)
            readOnly: root.readOnly
            selectByMouse: true
            activeFocusOnTab: true
            color: Theme.textColor
            selectionColor: Theme.vermilion
            selectedTextColor: Theme.accentText
            font.family: Theme.monoFont
            font.pixelSize: 12
            onCursorRectangleChanged: flick.follow(cursorRectangle)
        }
    }
    Text {
        x: 10
        y: 10
        visible: edit.text === "" && !edit.activeFocus
        text: root.placeholder
        color: Theme.mutedColor
        opacity: 0.7
        font: edit.font
    }
    ScrollMark {
        x: parent.width - 8
        offset: flick.y
        page: flick
    }
}
