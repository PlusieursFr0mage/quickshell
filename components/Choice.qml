import QtQuick

// Rangée de choix exclusifs : options = [[valeur, texte], …]
Row {
    id: root
    property var options: []
    property string value: ""
    signal chosen(string value)

    spacing: 6

    Repeater {
        model: root.options

        Chip {
            required property var modelData
            text: modelData[1]
            selected: root.value === modelData[0]
            onClicked: root.chosen(modelData[0])
        }
    }
}
