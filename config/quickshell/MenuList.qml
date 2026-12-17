// macOS dropdown menu items. items: [{ text, action, shortcut, checked, enabled, sep, header }]
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: list
    property var items: []
    property real minWidth: 230
    readonly property bool hasChecks: items.some(i => i.checked !== undefined)
    signal triggered()
    spacing: 0

    Item { implicitWidth: list.minWidth; implicitHeight: 0 }

    Repeater {
        model: list.items
        delegate: Item {
            id: row
            required property var modelData
            readonly property bool sep: !!modelData.sep
            readonly property bool header: !!modelData.header
            readonly property bool on: !sep && !header && modelData.enabled !== false
            Layout.fillWidth: true
            implicitHeight: sep ? 11 : (header ? 22 : 24)
            implicitWidth: sep ? 0 : label.implicitWidth + shortcut.implicitWidth + (list.hasChecks ? 50 : 36)

            Rectangle {
                visible: row.sep
                anchors.verticalCenter: parent.verticalCenter
                x: 10; width: parent.width - 20; height: 1
                color: Theme.separator
            }
            Rectangle {
                anchors.fill: parent
                radius: 7
                color: Theme.accent
                visible: row.on && ma.containsMouse
            }
            Text {
                visible: row.modelData.checked === true
                x: 9
                anchors.verticalCenter: parent.verticalCenter
                text: "✓"
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: Theme.menuFontSize
                font.weight: Font.DemiBold
            }
            Text {
                id: label
                visible: !row.sep
                x: list.hasChecks ? 26 : 12
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.text ?? ""
                color: row.header ? Theme.textDim : (row.on ? Theme.text : Qt.rgba(1, 1, 1, 0.35))
                font.family: Theme.font
                font.pixelSize: row.header ? 12 : Theme.menuFontSize
                font.weight: row.header ? Font.DemiBold : Font.Normal
                renderType: Text.NativeRendering
            }
            Text {
                id: shortcut
                visible: !row.sep && !!row.modelData.shortcut
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.shortcut ?? ""
                color: Theme.textDim
                font.family: Theme.font
                font.pixelSize: Theme.menuFontSize
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: ma
                anchors.fill: parent
                hoverEnabled: true
                enabled: row.on
                onClicked: { list.triggered(); row.modelData.action?.(); }
            }
        }
    }
}
