// A right-side menu bar extra (battery, Wi-Fi, Control Center…).
import QtQuick

Item {
    id: s
    default property alias content: holder.data
    property bool active: false
    property real padding: 8
    signal pressed(var mouse)
    signal entered()

    implicitWidth: holder.implicitWidth + padding * 2
    implicitHeight: Theme.barHeight

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 3
        anchors.bottomMargin: 3
        radius: 7
        color: Theme.barHighlight
        visible: s.active
    }
    Row {
        id: holder
        anchors.centerIn: parent
        spacing: 6
    }
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onPressed: mouse => s.pressed(mouse)
        onEntered: s.entered()
    }
}
