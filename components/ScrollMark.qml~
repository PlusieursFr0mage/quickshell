import QtQuick
import qs.config

// Repère de défilement, fin et sans clic ; absent quand tout tient dans la page
Rectangle {
    id: root
    required property Flickable page
    property real offset: 0        // haut de la page dans le panneau

    visible: page !== null && page.contentHeight > page.height + 1
    width: 3
    radius: 2
    height: visible ? Math.max(28, page.height * page.height / page.contentHeight) : 0
    y: visible ? offset + (page.contentY - page.originY) / (page.contentHeight - page.height) * (page.height - height) : 0
    color: Theme.line
}
