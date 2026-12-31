import QtQuick

// Formulaire qui défile s'il est plus haut que sa place
Item {
    id: root
    default property alias content: column.data
    property alias spacing: column.spacing

    Flickable {
        id: flick
        anchors.fill: parent
        contentHeight: column.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: column
            width: parent.width - 8
            spacing: 14
        }
    }
    ScrollMark {
        x: parent.width - 3
        offset: flick.y
        page: flick
    }
}
