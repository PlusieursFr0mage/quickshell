import QtQuick
import Quickshell
import qs.components
import qs.services

// Liste de réseaux ; les lignes restent en place quand le signal change
ListView {
    id: root
    property var networks: []

    clip: true
    spacing: 4
    boundsBehavior: Flickable.StopAtBounds
    model: ScriptModel {
        objectProp: "key"
        values: root.networks
    }

    delegate: NetworkRow {
        required property var modelData
        width: root.width
        network: modelData
        selected: Wifi.selectedKey === modelData.key
        onClicked: Wifi.selectedKey = modelData.key
    }

    // Garde la sélection au clavier visible
    Connections {
        target: Wifi

        function onSelectedKeyChanged() {
            const i = root.networks.findIndex(n => n.key === Wifi.selectedKey)
            if (i >= 0)
                root.positionViewAtIndex(i, ListView.Contain)
        }
    }

    displaced: Transition {
        NumberAnimation { property: "y"; duration: 220; easing.type: Easing.OutCubic }
    }
    move: displaced
}
