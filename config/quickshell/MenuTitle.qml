// A menu bar title ("", app name, Archivo…). Highlighted while its menu is open.
import QtQuick

Item {
    id: t
    property string text: ""
    property bool bold: false
    property bool glyph: false        // Apple logo uses the icon font
    property bool active: false
    signal pressed()
    signal entered()

    implicitWidth: label.implicitWidth + (glyph ? 22 : 20)
    implicitHeight: Theme.barHeight

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 3
        anchors.bottomMargin: 3
        radius: 7
        color: Theme.barHighlight
        visible: t.active
    }
    Text {
        id: label
        anchors.centerIn: parent
        anchors.verticalCenterOffset: t.glyph ? -0.5 : 0
        text: t.text
        color: Theme.text
        font.family: t.glyph ? Theme.iconFont : Theme.font
        font.pixelSize: t.glyph ? 16 : Theme.fontSize
        font.weight: t.bold ? Font.Bold : Font.Medium
        renderType: Text.NativeRendering
    }
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onPressed: t.pressed()
        onEntered: t.entered()
    }
}
