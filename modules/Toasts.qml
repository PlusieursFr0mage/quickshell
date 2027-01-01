import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.components
import qs.config
import qs.services

// Avis qui viennent d'arriver, quelques secondes en haut à droite. Le pointeur dessus les retient
PanelWindow {
    id: root
    visible: Notices.recent.length > 0 && Hub.mode !== "hub"
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "viseur-avis"
    anchors {
        top: true
        right: true
    }
    margins {
        top: 34
        right: 34
    }
    implicitWidth: 360
    implicitHeight: Math.max(1, column.height)

    Column {
        id: column
        width: parent.width
        spacing: 10

        Repeater {
            model: Notices.recent

            NoticeCard {
                id: card
                required property var modelData
                width: column.width
                notice: modelData

                Brackets {}
                HoverHandler {
                    id: over
                }
                Timer {
                    running: !over.hovered
                    interval: card.modelData.expireTimeout > 0 ? Math.max(3000, card.modelData.expireTimeout) : 6000
                    onTriggered: Notices.drop(card.modelData)
                }
            }
        }
    }
}
