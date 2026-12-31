import QtQuick

// Pastille qui demande un second clic, pendant quatre secondes
Chip {
    id: root
    property string label: ""
    property string question: ""
    signal confirmed()

    text: selected ? question : label
    onClicked: {
        if (selected)
            confirmed()
        selected = !selected
    }

    Timer {
        running: root.selected
        interval: 4000
        onTriggered: root.selected = false
    }
}
