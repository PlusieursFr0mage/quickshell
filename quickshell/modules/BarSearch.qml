import QtQuick
import qs.components
import qs.config
import qs.services

// Champ de recherche permanent de la barre
SearchField {
    id: root
    property string screenName: ""

    width: Theme.barSearchWidth
    height: Theme.barSearchHeight

    text: active ? Launcher.query : ""

    onEdited: value => Launcher.query = value
    onMoveDown: Launcher.moveSelection(1)
    onMoveUp: Launcher.moveSelection(-1)
    onSubmit: Launcher.submit()
    onCancel: Launcher.deactivate()
    onPressed: Launcher.focusSearch(root.screenName)
}
