import QtQuick
import qs.config
import qs.services

// Indicateur de bureau niri : numéro (ou nom) du bureau actif + un point fixe par emplacement
Item {

    id: root
    implicitWidth: row.implicitWidth + Theme.backgroundGap
    implicitHeight: Theme.backgroundSize
    required property string screenName
    readonly property var list: Niri.forOutput(screenName)
    readonly property var active: list.find(w => w.is_active) || null
    visible: list.length > 0

    Rectangle {

        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: parent.height
        color: Theme.background
        radius: Theme.backgroundRadius

        Row {
            id: row
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.active ? (root.active.name || root.active.idx) : ""
                color: Theme.workspaceColor
                font.family: Theme.fontFamily
                font.pixelSize: 13
                font.weight: Font.Medium
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                Repeater {
                    model: Theme.barWorkspaceCount

                    Rectangle {
                        id: dot
                        required property int index

                        // Bureau n° (index + 1) de cet écran, s'il existe
                        readonly property var workspace: root.list.find(w => w.idx === index + 1)
                        readonly property bool current: !!workspace && workspace.is_active

                        anchors.verticalCenter: parent.verticalCenter
                        width: current ? 16 : 6
                        height: 6
                        radius: 3
                        color: current ? Theme.workspaceColor : Theme.mutedColor
                        opacity: workspace ? 1 : 0.35

                        Behavior on width {
                            NumberAnimation {
                                duration: 150
                                easing.type: Easing.OutCubic
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -4
                            enabled: !!dot.workspace
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Niri.focusWorkspace(dot.index + 1)
                        }
                    }
                }
            }
        }
	}
}
