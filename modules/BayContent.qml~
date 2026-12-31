import QtQuick

// Contenu d'un panneau du dock : garde sa place dans l'angle et se révèle en fondu, un peu après le panneau
Item {
    id: root
    property bool shown: false

    anchors.bottom: parent.bottom
    x: -18
    opacity: 0
    visible: opacity > 0
    enabled: shown

    states: State {
        name: "shown"
        when: root.shown
        PropertyChanges {
            root.opacity: 1
            root.x: 0
        }
    }
    transitions: [
        Transition {
            to: "shown"
            SequentialAnimation {
                PauseAnimation { duration: 190 }
                ParallelAnimation {
                    NumberAnimation { property: "opacity"; duration: 300; easing.type: Easing.OutCubic }
                    NumberAnimation { property: "x"; duration: 450; easing.type: Easing.OutQuint }
                }
            }
        },
        Transition {
            from: "shown"
            NumberAnimation { property: "opacity"; duration: 240; easing.type: Easing.OutCubic }
            NumberAnimation { property: "x"; duration: 420; easing.type: Easing.InOutCubic }
        }
    ]
}
