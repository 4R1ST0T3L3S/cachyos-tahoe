// Control Center slider: capsule track, white fill, glyph on the left.
import QtQuick

Item {
    id: s
    property real value: 0.5
    property string glyph: ""
    signal moved(real v)
    implicitWidth: 280
    implicitHeight: 26

    function clamp(v) { return Math.max(0, Math.min(1, v)); }

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: Qt.rgba(1, 1, 1, 0.14)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.08)
        Rectangle {
            height: parent.height
            width: Math.max(height, parent.width * s.value)
            radius: height / 2
            color: "white"
            Behavior on width { enabled: !ma.pressed; NumberAnimation { duration: 120 } }
        }
    }
    Text {
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        text: s.glyph
        font.family: Theme.iconFont
        font.pixelSize: 13
        color: s.value * track.width > 26 ? "#48484a" : "white"
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        onPressed: m => s.moved(s.clamp(m.x / width))
        onPositionChanged: m => { if (pressed) s.moved(s.clamp(m.x / width)); }
        onWheel: w => s.moved(s.clamp(s.value + (w.angleDelta.y > 0 ? 0.05 : -0.05)))
    }
}
