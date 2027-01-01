import QtQuick
import Quickshell
import qs.components
import qs.services

// Tranches de mixage d'un groupe ; masqué s'il est vide
Column {
    id: root
    property string title: ""
    property var nodes: []
    property bool metering: true

    visible: nodes.length > 0
    spacing: 4

    SectionLabel {
        visible: root.title !== ""
        text: root.title
    }

    Repeater {
        model: ScriptModel {
            values: root.nodes
        }

        NodeRow {
            required property var modelData
            width: root.width
            node: modelData
            selected: Mixer.selected === modelData
            metering: root.metering
            onClicked: Mixer.selected = modelData
        }
    }
}
