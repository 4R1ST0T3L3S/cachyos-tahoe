// Centered glass alert for Restart / Shut Down / Log Out, like macOS.
import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: dlg
    property string action: ""          // "reboot" | "poweroff" | "logout" | ""
    signal dismissed()
    readonly property var info: ({
        reboot:   { title: "¿Seguro que quieres reiniciar el ordenador ahora?", button: "Reiniciar", cmd: ["systemctl", "reboot"] },
        poweroff: { title: "¿Seguro que quieres apagar el ordenador ahora?", button: "Apagar", cmd: ["systemctl", "poweroff"] },
        logout:   { title: "¿Seguro que quieres salir de todas las aplicaciones y cerrar la sesión?", button: "Cerrar sesión", cmd: ["hyprctl", "dispatch", "exit"] }
    })[action] ?? null

    visible: info !== null
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-popup"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    implicitWidth: card.width + 60
    implicitHeight: card.height + 60

    RectangularShadow { anchors.fill: card; radius: card.radius; blur: 30; offset.y: 10; color: Qt.rgba(0, 0, 0, 0.35) }
    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 280
        height: col.implicitHeight + 36
        radius: 26
        color: Theme.glass
        border.width: 1
        border.color: Theme.glassRim
        focus: true
        Keys.onEscapePressed: dlg.dismissed()
        Keys.onReturnPressed: { Quickshell.execDetached(dlg.info.cmd); dlg.dismissed(); }

        ColumnLayout {
            id: col
            anchors.horizontalCenter: parent.horizontalCenter
            y: 20
            width: parent.width - 40
            spacing: 14
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: ""
                color: "white"; font.family: Theme.iconFont; font.pixelSize: 34
            }
            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: dlg.info?.title ?? ""
                color: Theme.text; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.Bold
                renderType: Text.NativeRendering
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Repeater {
                    model: [ { t: "Cancelar", main: false }, { t: dlg.info?.button ?? "", main: true } ]
                    Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: 30
                        radius: 15
                        color: modelData.main ? Theme.accent : Qt.rgba(1, 1, 1, 0.16)
                        Text {
                            anchors.centerIn: parent
                            text: parent.modelData.t
                            color: "white"; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.Medium
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: { if (parent.modelData.main) Quickshell.execDetached(dlg.info.cmd); dlg.dismissed(); }
                        }
                    }
                }
            }
        }
    }
}
