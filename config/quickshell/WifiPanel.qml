// Wi-Fi menu: header with switch, networks, settings link.
import "icons"
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: w
    signal done()
    spacing: 0
    Item { implicitWidth: 290; implicitHeight: 0 }

    RowLayout {
        Layout.fillWidth: true
        Layout.margins: 8
        Layout.bottomMargin: 6
        Text { Layout.fillWidth: true; text: "Wi-Fi"; color: Theme.text; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.Bold; renderType: Text.NativeRendering }
        Switch { checked: Sys.wifiOn; onToggled: Sys.setWifi(!Sys.wifiOn) }
    }
    Rectangle { Layout.fillWidth: true; Layout.leftMargin: 8; Layout.rightMargin: 8; height: 1; color: Theme.separator }

    Text {
        visible: Sys.wifiOn
        Layout.leftMargin: 10; Layout.topMargin: 7; Layout.bottomMargin: 2
        text: Sys.scanning && Sys.networks.length === 0 ? "Buscando redes…" : "Redes"
        color: Theme.textDim; font.family: Theme.font; font.pixelSize: 12; font.weight: Font.DemiBold
        renderType: Text.NativeRendering
    }
    Repeater {
        model: Sys.wifiOn ? Sys.networks.slice(0, 9) : []
        delegate: Item {
            id: n
            required property var modelData
            Layout.fillWidth: true
            implicitHeight: 34
            Rectangle { anchors.fill: parent; radius: 8; color: Qt.rgba(1, 1, 1, 0.1); visible: ma.containsMouse }
            Rectangle {
                id: dot
                x: 6; anchors.verticalCenter: parent.verticalCenter
                width: 26; height: 26; radius: 13
                color: n.modelData.active ? Theme.accent : Qt.rgba(1, 1, 1, 0.14)
                WifiIcon {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -1
                    scale: 0.78
                    bars: n.modelData.signal > 66 ? 3 : n.modelData.signal > 40 ? 2 : 1
                }
            }
            Text {
                anchors.left: dot.right; anchors.leftMargin: 9
                anchors.right: lock.left; anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: n.modelData.ssid
                elide: Text.ElideRight
                color: Theme.text; font.family: Theme.font; font.pixelSize: 13
                font.weight: n.modelData.active ? Font.DemiBold : Font.Normal
                renderType: Text.NativeRendering
            }
            Text {
                id: lock
                anchors.right: parent.right; anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                text: n.modelData.secure ? "" : ""
                color: Theme.textDim; font.family: Theme.iconFont; font.pixelSize: 11
            }
            MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; onClicked: { Sys.connect(n.modelData); w.done(); } }
        }
    }
    Rectangle { Layout.fillWidth: true; Layout.leftMargin: 8; Layout.rightMargin: 8; Layout.topMargin: 5; height: 1; color: Theme.separator }
    MenuList {
        Layout.fillWidth: true
        Layout.topMargin: 5
        minWidth: 0
        items: [ { text: "Ajustes de Wi-Fi…", action: () => Sys.run(["nm-connection-editor"]) } ]
        onTriggered: w.done()
    }
}
