import QtQuick
import qs.config

// Ondes de recherche autour du dessin
Item {
    id: root
    property bool running: false
    implicitWidth: 34
    implicitHeight: 34

    Repeater {
        model: 2

        Rectangle {
            id: wave
            required property int index
            anchors.centerIn: parent
            width: 34
            height: 34
            color: "transparent"
            border.width: 1
            border.color: Theme.vermilion
            opacity: 0

            SequentialAnimation {
                running: root.running
                loops: Animation.Infinite
                onStopped: wave.opacity = 0

                PauseAnimation { duration: wave.index * 800 }
                ParallelAnimation {
                    NumberAnimation { target: wave; property: "scale"; from: 0.35; to: 1; duration: 1600; easing.type: Easing.OutCubic }
                    NumberAnimation { target: wave; property: "opacity"; from: 1; to: 0; duration: 1600 }
                }
                PauseAnimation { duration: (1 - wave.index) * 800 }
            }
        }
    }

    Sign {
        anchors.centerIn: parent
        text: "search"
        color: root.running ? Theme.vermilion : Theme.mutedColor
        font.pixelSize: 15
    }
}
