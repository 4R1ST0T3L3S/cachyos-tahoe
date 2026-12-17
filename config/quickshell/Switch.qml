// macOS toggle switch.
import QtQuick

Rectangle {
    id: sw
    property bool checked: false
    signal toggled()
    implicitWidth: 32
    implicitHeight: 19
    radius: height / 2
    color: checked ? Theme.accent : Qt.rgba(1, 1, 1, 0.18)
    Behavior on color { ColorAnimation { duration: 150 } }
    Rectangle {
        width: parent.height - 4; height: width; radius: width / 2
        y: 2
        x: sw.checked ? parent.width - width - 2 : 2
        color: "white"
        Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
    }
    MouseArea { anchors.fill: parent; onClicked: sw.toggled() }
}
