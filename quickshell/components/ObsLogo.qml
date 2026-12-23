import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects
import qs.config

// Logo d'OBS : grisé au repos, en couleur avec un point rouge qui pulse en enregistrement
Item {
    id: root
    property bool recording: false

    readonly property string source: Theme.obsIcon !== ""
        ? "file://" + Theme.obsIcon
        : Quickshell.iconPath("com.obsproject.Studio", true)

    implicitWidth: Theme.obsIconSize
    implicitHeight: Theme.obsIconSize

    IconImage {
        height: Theme.obsIconSize
        width: Theme.obsIconSize
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        visible: root.source !== ""
        source: root.source
        opacity: root.recording ? 1 : 0.45

        layer.enabled: true
        layer.effect: MultiEffect {
            saturation: root.recording ? 0 : -1
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 200
            }
        }


        // Point rouge d'enregistrement
        Rectangle {
            id: dot
            visible: root.recording
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.rightMargin: -2
            anchors.topMargin: -2
            width: 8
            height: 8
            radius: 4
            color: Theme.obsRecording
            border.width: 1
            border.color: "#cc000000"

            SequentialAnimation on opacity {
                running: dot.visible
                loops: Animation.Infinite

                NumberAnimation {
                    to: 0.35
                    duration: 700
                }
                NumberAnimation {
                    to: 1
                    duration: 700
                }
            }
        }
    }
}
