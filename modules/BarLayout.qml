import QtQuick
import qs.components
import qs.services

// Mode de disposition de l'espace affiché sur cet écran ; clic = mode suivant.
// Masqué si Umbriel ne donne pas le mode
LayoutIcon {
    id: root
    required property string screenName
    readonly property var workspace: Umbriel.forOutput(screenName).find(w => w.is_active) || null

    layout: workspace ? workspace.layout : ""
    visible: tiles.length > 0
    opacity: mouse.containsMouse ? 0.7 : 1

    MouseArea {
        id: mouse
        anchors.fill: parent
        anchors.margins: -6
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Umbriel.nextLayout(root.workspace)
    }
}
