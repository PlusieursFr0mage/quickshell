pragma Singleton
import Quickshell
import Quickshell.Services.Notifications
import QtQuick

// Avis des applications. Si un autre programme (mako, dunst…) les reçoit déjà, il garde la main
Singleton {
    id: root
    readonly property var list: server.trackedNotifications.values.slice().reverse()
    property var recent: []             // affichés un instant en haut à droite

    function drop(n) {
        recent = recent.filter(r => r !== n)
    }
    function clear() {
        recent = []
        server.trackedNotifications.values.slice().forEach(n => n.dismiss())
    }

    NotificationServer {
        id: server
        keepOnReload: true
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: false
        onNotification: n => {
            n.tracked = true
            if (!Look.quiet || n.urgency === NotificationUrgency.Critical)
                root.recent = [n].concat(root.recent).slice(0, 4)
            n.closed.connect(() => root.drop(n))
        }
    }
}
