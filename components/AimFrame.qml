import QtQuick
import qs.config

// Cadre orange : suit le pointeur, et se referme sur l'élément visé (ceux qui ont « aim: true »)
Item {
    id: root
    required property Item scene            // où chercher
    property point pointer: Qt.point(0, 0)
    property bool active: false
    property rect target: Qt.rect(0, 0, 60, 60)

    visible: active && Viseur.frame

    function look() {
        if (!visible)
            return
        let item = scene, best = null, p = pointer
        for (let i = 0; i < 40; i++) {
            const child = item.childAt(p.x, p.y)
            if (!child)
                break
            p = item.mapToItem(child, p.x, p.y)
            item = child
            if (child.aim === true && child.enabled)
                best = child
        }
        if (best) {
            const r = best.mapToItem(scene, 0, 0, best.width, best.height)
            target = Qt.rect(r.x - 5, r.y - 5, r.width + 10, r.height + 10)
        } else {
            target = Qt.rect(pointer.x - 30, pointer.y - 30, 60, 60)
        }
    }
    onPointerChanged: look()
    // La page peut changer sous un pointeur immobile
    Timer {
        interval: 150
        repeat: true
        running: root.visible
        onTriggered: root.look()
    }

    Rectangle {
        x: root.target.x
        y: root.target.y
        width: root.target.width
        height: root.target.height
        color: "transparent"
        border.width: 2
        border.color: Theme.vermilion

        component Glide: NumberAnimation {
            duration: 130
            easing.type: Easing.OutCubic
        }
        Behavior on x { Glide {} }
        Behavior on y { Glide {} }
        Behavior on width { Glide {} }
        Behavior on height { Glide {} }
    }
}
