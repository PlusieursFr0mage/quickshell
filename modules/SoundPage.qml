import QtQuick
import qs.config
import qs.services

// Page défilante : un ou deux groupes de tranches
Flickable {
    id: root
    default property alias groups: column.data

    contentHeight: column.height
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    Column {
        id: column
        width: root.width
        spacing: 14
    }

    // Garde la sélection au clavier visible
    Connections {
        target: Mixer
        enabled: root.visible

        function onSelectedChanged() {
            const i = Mixer.list.indexOf(Mixer.selected)
            if (i < 0 || root.contentHeight <= root.height)
                return
            const y = i * 76
            root.contentY = Math.max(0, Math.min(root.contentHeight - root.height,
                Math.min(Math.max(root.contentY, y + 130 - root.height), y)))
        }
    }

    Rectangle {
        parent: root
        visible: root.contentHeight > root.height
        anchors.right: parent.right
        anchors.rightMargin: -8
        y: root.visibleArea.yPosition * root.height
        width: 3
        height: root.visibleArea.heightRatio * root.height
        color: Theme.line
    }
}
