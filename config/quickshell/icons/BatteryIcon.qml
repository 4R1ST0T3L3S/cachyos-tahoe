// macOS battery glyph: rounded body, inner fill, small terminal nub.
import QtQuick
import ".."

Item {
    id: b
    property real level: 1          // 0..1
    property bool charging: false
    readonly property color fillColor: level <= 0.1 && !charging ? Theme.red : "white"

    implicitWidth: 27
    implicitHeight: 13

    Rectangle {
        id: body
        width: 24.5; height: 12.5
        anchors.verticalCenter: parent.verticalCenter
        radius: 3.8
        color: "transparent"
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.42)

        Rectangle {
            x: 2; y: 2
            height: parent.height - 4
            width: Math.max(2, (parent.width - 4) * Math.min(1, b.level))
            radius: 2
            color: b.fillColor
        }
    }
    Rectangle {
        x: body.width + 0.8
        anchors.verticalCenter: body.verticalCenter
        width: 1.6; height: 4.5; radius: 0.8
        color: Qt.rgba(1, 1, 1, 0.42)
    }
    // Charging bolt, cut out of the fill like macOS (dark outline).
    Text {
        visible: b.charging
        anchors.centerIn: body
        text: ""
        font.family: Theme.iconFont
        font.pixelSize: 11
        color: "white"
        style: Text.Outline
        styleColor: Qt.rgba(0, 0, 0, 0.55)
    }
}
