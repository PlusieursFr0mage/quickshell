import QtQuick
import qs.components
import qs.config
import qs.services

// Horloge de bureau : rectangle de verre flouté, en bas à gauche, police Romildo
WidgetWindow {
    anchors {
        bottom: true
        left: true
    }
    margins {
        bottom: Theme.bottomSize + Theme.widgetBottomMargin
        left: Theme.leftSize + Theme.widgetMargin
    }
    implicitWidth: time.implicitWidth + 56
    implicitHeight: time.implicitHeight + 28

    Text {
        id: time
        anchors.centerIn: parent
        text: Qt.formatDateTime(Time.now, "HH:mm")
        color: Theme.ivory
        font.family: Theme.clockFont
        font.pixelSize: Theme.clockFontSize
    }
}
