import QtQuick
import qs.components
import qs.config
import qs.services

// Horloge du panneau central. Un clic la change en lanceur ; les flèches replient les modules
Box {
    id: root
    required property string screenName
    property bool launching: false

    width: 420
    height: launching ? 414 : 200
    color: Theme.ink
    border.width: 1
    border.color: Theme.line

    Behavior on height {
        NumberAnimation {
            duration: 340
            easing.type: Easing.OutBack
            easing.overshoot: 0.8
        }
    }

    // Au bord de l'horloge, et inclinées avec elle : processeur au-dessus, mémoire en dessous
    HubBars {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.top
        anchors.bottomMargin: 1
        values: SystemStats.cpuHistory
        visible: Hub.open.includes("music")
    }
    HubBars {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: 1
        values: SystemStats.ramHistory
        down: true
        visible: Hub.open.includes("system") && !root.launching
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: root.launching ? Qt.ArrowCursor : Qt.PointingHandCursor
        onClicked: if (!root.launching) Launcher.focusSearch(root.screenName)
    }

    Item {
        width: parent.width
        height: 200
        opacity: root.launching ? 0 : 1
        visible: opacity > 0

        Behavior on opacity {
            NumberAnimation {
                duration: 140
            }
        }

        Column {
            anchors.centerIn: parent
            spacing: 11

            DotText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(Time.now, "HH:mm")
                dot: 9
                gap: 3
                ghost: 0.08
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                topPadding: 3
                text: Time.now.toLocaleDateString(Qt.locale("fr_FR"), "dddd").toUpperCase() + " · " + Qt.formatDate(Time.now, "dd.MM.yyyy")
                font.letterSpacing: 2.8
                color: Theme.mutedColor
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 14

                Label {
                    text: (NetworkState.kind === "none" ? "HORS LIGNE" : NetworkState.typeLabel.toUpperCase() + (NetworkState.kind === "wifi" ? " " + NetworkState.percent + " %" : ""))
                        + (Weather.available ? "  ·  " + Weather.temperature + " " + Weather.description.toUpperCase() : "")
                    width: Math.min(implicitWidth, Battery.available ? 250 : 340)
                    elide: Text.ElideRight
                }
                // Batterie : cinq blocs
                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    visible: Battery.available

                    Repeater {
                        model: 5

                        Rectangle {
                            required property int index
                            width: 7
                            height: 11
                            color: Math.ceil(Battery.level * 5) > index ? (Battery.charging || Battery.percent <= Theme.batteryLowLevel ? Theme.vermilion : Theme.ivory) : Viseur.rest
                        }
                    }
                }
                Label {
                    visible: Battery.available
                    text: Battery.percent
                }
            }
        }

        // Modules : plein quand il est déplié, orange quand il est choisi
        Repeater {
            model: [["music", 90, 193, -1], ["system", -90, 193, 181], ["mixer", 0, -1, 83], ["notices", 180, 387, 83]]

            Item {
                id: arrow
                required property var modelData
                readonly property bool aim: true
                readonly property bool flat: modelData[1] % 180 !== 0
                x: modelData[2]
                y: modelData[3]
                width: 34
                height: flat ? 20 : 34

                Sign {
                    anchors.centerIn: parent
                    text: "left"
                    rotation: arrow.modelData[1]
                    color: Hub.chosen === arrow.modelData[0] ? Theme.vermilion : Hub.open.includes(arrow.modelData[0]) ? Theme.ivory : Viseur.half
                    font.pixelSize: 11
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Hub.pick(arrow.modelData[0])
                }
            }
        }
    }

    HubLauncher {
        anchors.fill: parent
        opacity: root.launching ? 1 : 0
        visible: opacity > 0
        enabled: root.launching
        active: root.launching
    }
    Brackets {
        lit: root.launching || Hub.chosen === ""
    }
}
