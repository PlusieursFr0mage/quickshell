import QtQuick
import qs.components
import qs.config
import qs.services

// Module du panneau central : sort de derrière l'horloge, avec un titre en points et une étiquette
Box {
    id: root
    required property string name
    property string title: ""
    property string tag: ""
    property real fromX: 0              // d'où il sort
    property real fromY: 0
    property bool shown: Hub.open.includes(name)
    readonly property bool chosen: Hub.chosen === name
    property alias heading: head        // sous l'en-tête
    default property alias content: inner.data

    width: 420
    color: Theme.ink
    border.width: 1
    border.color: Theme.line
    opacity: shown ? 1 : 0
    visible: opacity > 0
    enabled: shown

    transform: Translate {
        x: root.shown ? 0 : root.fromX
        y: root.shown ? 0 : root.fromY
        Behavior on x { NumberAnimation { duration: 340; easing.type: Easing.OutBack; easing.overshoot: 0.8 } }
        Behavior on y { NumberAnimation { duration: 340; easing.type: Easing.OutBack; easing.overshoot: 0.8 } }
    }
    Behavior on opacity {
        NumberAnimation {
            duration: 200
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: Hub.chosen = root.name
    }
    Item {
        id: inner
        anchors.fill: parent
        anchors.margins: 18

        Item {
            id: head
            width: parent.width
            height: root.title === "" ? 0 : 36

            DotText {
                text: root.title
                color: root.chosen ? Theme.vermilion : Theme.ivory
            }
            Label {
                anchors.right: parent.right
                y: 1
                width: Math.min(implicitWidth, 220)
                elide: Text.ElideRight
                text: root.tag
                color: Theme.mutedColor
            }
        }
    }
    Brackets {
        lit: root.chosen
    }
}
