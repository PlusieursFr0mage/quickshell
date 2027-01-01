import QtQuick
import qs.components
import qs.config
import qs.services

// Thèmes fournis et thèmes enregistrés dans ~/.config/irogami/themes
Item {
    GridView {
        id: grid
        anchors.fill: parent
        anchors.rightMargin: -14
        clip: true
        cellWidth: Math.floor(width / 2)
        cellHeight: Math.round((cellWidth - 14) * 0.62) + 44
        model: Themes.saved

        delegate: Item {
            id: cell
            required property var modelData
            width: grid.cellWidth
            height: grid.cellHeight

            ThemeCard {
                width: parent.width - 14
                height: parent.height - 14
                theme: cell.modelData
                selected: Themes.draft !== null && Themes.draft.name === theme.name && Themes.draft.colors.accent === theme.colors.accent
                active: Themes.active !== null && Themes.active.name === theme.name && Themes.active.colors.accent === theme.colors.accent
                onClicked: Themes.draft = theme
                onApplied: Themes.apply(theme)
                onRemoved: Themes.remove(theme)
            }
        }
    }
}
