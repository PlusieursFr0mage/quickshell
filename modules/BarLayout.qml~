import QtQuick
import qs.components
import qs.services

// Mode de disposition de l'espace affiché sur cet écran ; clic = mode suivant.
// Masqué si Umbriel ne donne pas le mode
Cartouche {
    id: root
    required property string screenName
    readonly property var workspace: Umbriel.forOutput(screenName).find(w => w.is_active) || null

    visible: icon.tiles.length > 0
    pressable: true

    LayoutIcon {
        id: icon
        anchors.verticalCenter: parent.verticalCenter
        layout: root.workspace ? root.workspace.layout : ""
    }

    TapHandler {
        margin: root.padding
        onTapped: Umbriel.nextLayout(root.workspace)
    }
}
