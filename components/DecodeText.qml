import QtQuick
import qs.config

// Grand kanji en trait fin, qui se décode en une demi-seconde quand il apparaît
Text {
    id: root
    property color tone: Theme.vermilion
    readonly property string pool: "アカサタナハマヤラワ日月火水木金土"
    property int steps: 0

    color: steps > 0 ? "transparent" : tone
    font.family: Irezumi.brushFont
    font.weight: Irezumi.brushWeight
    onVisibleChanged: steps = visible && Irezumi.effects ? 9 : 0

    Text {
        id: noise
        anchors.fill: parent
        horizontalAlignment: Text.AlignHCenter
        visible: root.steps > 0
        color: root.tone
        font: root.font
    }
    Timer {
        running: root.steps > 0
        repeat: true
        triggeredOnStart: true
        interval: 55
        onTriggered: {
            noise.text = root.pool[Math.floor(Math.random() * root.pool.length)]
            root.steps--
        }
    }
}
