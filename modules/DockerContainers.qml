import QtQuick
import qs.config
import qs.services

// Conteneurs, rangés par projet Compose ; un clic déplie les mesures et les actions
DockerList {
    values: Projects.rows
    empty: "Aucun conteneur. Avec « Nouveau », lance une image ou ouvre un fichier Docker Compose."

    delegate: Loader {
        id: line
        required property var modelData
        width: ListView.view.width
        sourceComponent: modelData.container ? container : modelData.project ? project : alone

        Component {
            id: container
            DockerContainer {
                container: line.modelData.container
            }
        }
        Component {
            id: project
            DockerProject {
                project: line.modelData.project
            }
        }
        Component {
            id: alone
            Item {
                height: 34

                Text {
                    x: 10
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 6
                    text: "Hors projet"
                    color: Theme.mutedColor
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.smallFontSize
                }
            }
        }
    }
}
