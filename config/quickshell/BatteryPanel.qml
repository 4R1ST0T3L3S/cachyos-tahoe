// Battery menu: level, power source, power mode.
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower

ColumnLayout {
    id: b
    signal done()
    spacing: 0
    readonly property var dev: UPower.displayDevice
    readonly property real pct: dev ? (dev.percentage > 1 ? dev.percentage / 100 : dev.percentage) : 0

    function hm(s) { const h = Math.floor(s / 3600), m = Math.round((s % 3600) / 60); return h + ":" + (m < 10 ? "0" : "") + m; }

    RowLayout {
        Layout.fillWidth: true
        Layout.margins: 8
        Layout.bottomMargin: 2
        Text { Layout.fillWidth: true; text: "Batería"; color: Theme.text; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.Bold; renderType: Text.NativeRendering }
        Text { text: Math.round(b.pct * 100) + " %"; color: Theme.textDim; font.family: Theme.font; font.pixelSize: 13; renderType: Text.NativeRendering }
    }
    Text {
        Layout.leftMargin: 8; Layout.bottomMargin: 7
        text: "Fuente de alimentación: " + (UPower.onBattery ? "Batería" : "Adaptador de corriente") +
              (UPower.onBattery && b.dev?.timeToEmpty > 0 ? "  ·  quedan " + b.hm(b.dev.timeToEmpty) :
               !UPower.onBattery && b.dev?.timeToFull > 0 ? "  ·  llena en " + b.hm(b.dev.timeToFull) : "")
        color: Theme.textDim; font.family: Theme.font; font.pixelSize: 12; renderType: Text.NativeRendering
    }
    MenuList {
        Layout.fillWidth: true
        minWidth: 270
        items: [
            { sep: true },
            { header: true, text: "Modo de energía" },
            { text: "Ahorro de energía", checked: Sys.profile === "Quiet", action: () => Sys.setProfile("Quiet") },
            { text: "Equilibrado", checked: Sys.profile === "Balanced", action: () => Sys.setProfile("Balanced") },
            { text: "Alto rendimiento", checked: Sys.profile === "Performance", action: () => Sys.setProfile("Performance") },
            { sep: true },
            { text: "Ajustes de batería…", action: () => Sys.sh("command -v rog-control-center >/dev/null && exec rog-control-center; exec alacritty --hold -e powerprofilesctl") }
        ]
        onTriggered: b.done()
    }
}
