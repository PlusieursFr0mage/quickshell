import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Interfaces Wi-Fi de l'ordinateur ; celle qui est cochée sert aux autres pages
Flickable {
    id: root
    contentHeight: column.height
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    Column {
        id: column
        width: root.width

        Repeater {
            model: ScriptModel {
                objectProp: "name"
                values: Wifi.interfaces
            }

            Column {
                id: card
                required property var modelData
                readonly property bool current: modelData.name === Wifi.ifaceName
                readonly property bool linked: modelData.state === "connected"
                width: column.width
                bottomPadding: 20

                SettingRow {
                    width: parent.width
                    sign: "cpu"
                    title: card.modelData.name
                    detail: ({
                            connected: "Connectée à " + card.modelData.connection,
                            connecting: "Connexion à " + card.modelData.connection + "…",
                            disconnected: "Aucun réseau",
                            unavailable: "Indisponible",
                            unmanaged: "Non gérée par NetworkManager"
                        })[card.modelData.state] || card.modelData.state
                    on: card.current
                    // Une seule interface : rien à choisir
                    hasToggle: Wifi.interfaces.length > 1
                    onToggled: Wifi.chosen = card.modelData.name
                }

                Item {
                    width: 1
                    height: 10
                }

                Column {
                    x: 40
                    width: parent.width - 40
                    spacing: 4

                    InfoRow { width: parent.width; title: "Adresse IP"; value: card.modelData.cidr }
                    InfoRow { width: parent.width; title: "IPv6"; value: card.modelData.ip6 }
                    InfoRow { width: parent.width; title: "Passerelle"; value: card.modelData.gateway }
                    InfoRow { width: parent.width; title: "DNS"; value: card.modelData.dns }
                    InfoRow { width: parent.width; title: "Adresse MAC"; value: card.modelData.mac }
                    InfoRow { width: parent.width; title: "Pilote"; value: card.modelData.driver }

                    Item {
                        width: 1
                        height: 6
                    }
                    Row {
                        anchors.right: parent.right
                        spacing: 8

                        ActionButton {
                            visible: card.modelData.state === "disconnected"
                            text: "Activer"
                            primary: true
                            onClicked: Wifi.order(["wake", card.modelData.name], card.modelData.name + " est connectée")
                        }
                        ActionButton {
                            visible: card.linked
                            text: "Déconnecter"
                            onClicked: Wifi.order(["down", card.modelData.name], card.modelData.name + " est déconnectée")
                        }
                        // Redemande une adresse au réseau
                        ActionButton {
                            visible: card.linked
                            text: "Reconnecter"
                            onClicked: Wifi.order(["renew", card.modelData.uuid, card.modelData.name], card.modelData.name + " est reconnectée")
                        }
                        ActionButton {
                            visible: card.linked
                            text: "Adresse IP et DNS"
                            primary: true
                            onClicked: Wifi.openConfig(card.modelData.uuid, card.modelData.connection)
                        }
                    }
                }
            }
        }
    }
}
