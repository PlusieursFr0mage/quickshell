import QtQuick
import qs.components
import qs.config
import qs.services

// Réglages de l'adaptateur
Column {
    id: root
    readonly property var adapter: Devices.adapter

    SettingRow {
        width: parent.width
        sign: "eye"
        title: "Visible par les autres appareils"
        detail: on ? "Ils voient « " + root.adapter.name + " » tant que cette fenêtre est ouverte"
            : "Pour appairer depuis un téléphone, par exemple"
        on: root.adapter !== null && root.adapter.discoverable
        onToggled: {
            root.adapter.pairable = true
            root.adapter.discoverable = !root.adapter.discoverable
        }
    }

    // Nom : lecture seule, Quickshell ne permet pas de le changer
    SettingRow {
        width: parent.width
        sign: "tag"
        title: root.adapter ? root.adapter.name : ""
        detail: "Nom de cet ordinateur en Bluetooth"
        hasToggle: false
    }

    Repeater {
        model: Devices.adapters.length > 1 ? Devices.adapters : []

        SettingRow {
            required property var modelData
            width: root.width
            sign: "device"
            title: "Adaptateur " + modelData.adapterId
            detail: modelData.name
            on: modelData === root.adapter
            onToggled: Devices.adapterId = modelData.adapterId
        }
    }
}
