import QtQuick
import qs.components
import qs.config
import qs.services

// Machines virtuelles ; un clic déplie les mesures, les instantanés et les actions
DockerList {
    owner: Virt
    values: Virt.machines
    empty: "Aucune machine. Avec « Nouvelle », installe un système depuis une image ISO."

    delegate: VirtMachine {
        required property var modelData
        width: ListView.view.width
        machine: modelData
    }
}
