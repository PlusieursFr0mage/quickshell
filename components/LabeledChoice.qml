import QtQuick

// Rangée de choix avec son intitulé au-dessus
Column {
    id: root
    property alias title: label.text
    property alias options: choice.options
    property alias value: choice.value
    signal chosen(string value)

    spacing: 7

    FormLabel {
        id: label
    }
    Choice {
        id: choice
        onChosen: value => root.chosen(value)
    }
}
