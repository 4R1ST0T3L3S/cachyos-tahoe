// macOS Control Center glyph: two stacked toggle pills.
import QtQuick

Item {
    implicitWidth: 16
    implicitHeight: 14
    Repeater {
        model: 2
        Item {
            required property int index
            y: index * 7.6
            width: 16; height: 6.4
            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: "transparent"
                border.width: 1.3
                border.color: "white"
            }
            Rectangle {
                width: 6.4; height: 6.4; radius: 3.2
                x: index === 0 ? parent.width - width : 0
                color: "white"
            }
        }
    }
}
