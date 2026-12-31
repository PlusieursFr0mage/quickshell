import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Liste commune aux pages des panneaux Docker et machines virtuelles, avec si besoin un champ d'ajout en haut
Item {
    id: root
    property var values: []
    property var owner: Docker      // service qui sait quelle ligne est dépliée
    property alias delegate: list.delegate
    property alias footer: list.footer
    property string empty: ""
    property string addHint: ""
    property string addText: ""
    property bool adding: false
    property var actions: []        // ou des boutons à sa place : [[texte, fonction], …]
    signal added(string text)

    function submit() {
        if (field.text.trim() === "" || adding)
            return
        root.added(field.text.trim())
        field.text = ""
    }

    Item {
        id: adder
        width: parent.width
        height: visible ? 44 : 0
        visible: root.addHint !== "" || root.actions.length > 0

        Row {
            x: 8
            spacing: 6

            Repeater {
                model: root.actions

                Chip {
                    required property var modelData
                    text: "+ " + modelData[0]
                    onClicked: modelData[1]()
                }
            }
        }
        Field {
            id: field
            visible: root.addHint !== ""
            x: 8
            width: parent.width - add.width - 22
            height: 34
            placeholder: root.addHint
            onAccepted: root.submit()
        }
        ActionButton {
            id: add
            visible: root.addHint !== ""
            anchors.right: parent.right
            anchors.rightMargin: 6
            text: root.adding ? "En cours…" : root.addText
            enabled: field.text.trim() !== "" && !root.adding
            onClicked: root.submit()
        }
    }
    ListView {
        id: list
        anchors.top: adder.bottom
        anchors.bottom: parent.bottom
        width: parent.width
        clip: true
        spacing: 2
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel {
            objectProp: "key"
            values: root.values
        }
    }
    // Une ligne dépliée en bas de page remonte pour être vue en entier
    Connections {
        target: root.owner
        function onSelectedKeyChanged() {
            unfold.restart()
        }
    }
    Timer {
        id: unfold
        interval: 280
        onTriggered: {
            const line = list.itemAtIndex(root.values.findIndex(v => v.key === root.owner.selectedKey))
            if (!line || line.y + line.height <= list.contentY + list.height)
                return
            climb.to = Math.min(line.y, line.y + line.height - list.height)
            climb.restart()
        }
    }
    NumberAnimation {
        id: climb
        target: list
        property: "contentY"
        duration: 260
        easing.type: Easing.OutCubic
    }
    ScrollMark {
        x: root.width + 3
        offset: list.y
        page: list
    }
    Text {
        anchors.centerIn: parent
        visible: root.values.length === 0
        width: 280
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: root.empty
        color: Theme.mutedColor
        font.family: Theme.fontFamily
        font.pixelSize: 12
    }
}
