import QtQuick

// Icône réseau : barres de signal (Wi-Fi), prise Ethernet (LAN), barres grisées (hors ligne)
Item {
    id: root
    property string kind: "none"     // "wifi" | "wired" | "none"
    property real level: 0           // 0 à 1
    property color color: "white"
    property color dimColor: Qt.rgba(color.r, color.g, color.b, 0.25)

    readonly property int bars: Math.ceil(Math.min(1, Math.max(0, level)) * 4)

    implicitWidth: 18
    implicitHeight: 13

    // Barres de signal
    Row {
        visible: root.kind !== "wired"
        anchors.bottom: parent.bottom
        spacing: 2

        Repeater {
            model: 4

            Rectangle {
                required property int index
                anchors.bottom: parent.bottom
                width: 3
                height: 4 + index * 3
                radius: 1
                color: root.kind === "wifi" && index < root.bars ? root.color : root.dimColor
            }
        }
    }

    // Prise Ethernet
    Rectangle {
        visible: root.kind === "wired"
        anchors.fill: parent
        radius: 2
        color: "transparent"
        border.width: 1.5
        border.color: root.color

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 2.5
            spacing: 2

            Repeater {
                model: 4

                Rectangle {
                    width: 2
                    height: 4
                    color: root.color
                }
            }
        }
    }
}
