// Control Center (macOS 26 Tahoe): glass tiles with round toggles,
// Display and Sound sliders, Now Playing when a player is active.
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris

ColumnLayout {
    id: cc
    signal openWifi()
    signal lock()
    spacing: 10
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var player: Mpris.players.values.length > 0 ? Mpris.players.values[0] : null
    readonly property var profileNames: ({ Quiet: "Ahorro", Balanced: "Equilibrado", Performance: "Rendimiento" })

    PwObjectTracker { objects: [cc.sink] }

    component Tile: Rectangle {
        radius: 18
        color: Theme.tile
        border.width: 1
        border.color: Theme.tileRim
    }
    component RoundToggle: Rectangle {
        id: rt
        property string glyph: ""
        property bool on: false
        signal clicked()
        width: 30; height: 30; radius: 15
        color: on ? Theme.accent : Qt.rgba(1, 1, 1, 0.16)
        Behavior on color { ColorAnimation { duration: 150 } }
        Text {
            anchors.centerIn: parent
            text: rt.glyph
            color: "white"
            font.family: Theme.iconFont
            font.pixelSize: 14
        }
        MouseArea { anchors.fill: parent; onClicked: rt.clicked() }
    }
    component ToggleRow: Item {
        id: tr
        property string glyph
        property string title
        property string subtitle
        property bool on
        signal toggled()
        signal opened()
        Layout.fillWidth: true
        implicitHeight: 36
        RoundToggle { id: btn; anchors.verticalCenter: parent.verticalCenter; glyph: tr.glyph; on: tr.on; onClicked: tr.toggled() }
        Column {
            anchors.left: btn.right; anchors.leftMargin: 9
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            Text { text: tr.title; color: Theme.text; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold; renderType: Text.NativeRendering }
            Text { text: tr.subtitle; color: Theme.textDim; font.family: Theme.font; font.pixelSize: 12; elide: Text.ElideRight; width: parent.width; renderType: Text.NativeRendering }
        }
        MouseArea { anchors.fill: parent; anchors.leftMargin: 36; onClicked: tr.opened() }
    }
    component Label: Text {
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: 13
        font.weight: Font.DemiBold
        renderType: Text.NativeRendering
    }

    // Row 1: connectivity tile + Focus / Lock tiles
    RowLayout {
        spacing: 10
        Tile {
            Layout.preferredWidth: 165
            Layout.preferredHeight: 146
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 2
                ToggleRow {
                    glyph: ""; title: "Wi-Fi"
                    subtitle: !Sys.wifiOn ? "Desactivado" : (Sys.ssid !== "" ? Sys.ssid : "Sin conexión")
                    on: Sys.wifiOn
                    onToggled: Sys.setWifi(!Sys.wifiOn)
                    onOpened: cc.openWifi()
                }
                ToggleRow {
                    glyph: ""; title: "Bluetooth"
                    subtitle: Sys.btOn ? "Activado" : "Desactivado"
                    on: Sys.btOn
                    onToggled: Sys.setBt(!Sys.btOn)
                }
                ToggleRow {
                    glyph: ""; title: "Energía"
                    subtitle: cc.profileNames[Sys.profile] ?? Sys.profile
                    on: Sys.profile !== "Quiet"
                    readonly property var order: ["Quiet", "Balanced", "Performance"]
                    onToggled: Sys.setProfile(order[(order.indexOf(Sys.profile) + 1) % 3])
                    onOpened: Sys.setProfile(order[(order.indexOf(Sys.profile) + 1) % 3])
                }
            }
        }
        ColumnLayout {
            spacing: 10
            Tile {
                Layout.preferredWidth: 165
                Layout.preferredHeight: 68
                RowLayout {
                    anchors.fill: parent; anchors.margins: 10; spacing: 9
                    RoundToggle { glyph: ""; on: Sys.dnd; onClicked: Sys.setDnd(!Sys.dnd) }
                    Column {
                        Layout.fillWidth: true
                        Label { text: "No molestar" }
                        Text { text: Sys.dnd ? "Activado" : "Desactivado"; color: Theme.textDim; font.family: Theme.font; font.pixelSize: 12; renderType: Text.NativeRendering }
                    }
                }
            }
            Tile {
                Layout.preferredWidth: 165
                Layout.preferredHeight: 68
                RowLayout {
                    anchors.fill: parent; anchors.margins: 10; spacing: 9
                    RoundToggle { glyph: ""; onClicked: cc.lock() }
                    Label { Layout.fillWidth: true; text: "Bloquear\npantalla"; lineHeight: 0.95 }
                }
            }
        }
    }

    // Display
    Tile {
        Layout.fillWidth: true
        Layout.preferredHeight: 66
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 11; spacing: 7
            Label { text: "Pantalla" }
            GlassSlider {
                Layout.fillWidth: true
                glyph: ""
                value: Sys.brightness
                onMoved: v => Sys.setBrightness(v)
            }
        }
    }

    // Sound
    Tile {
        Layout.fillWidth: true
        Layout.preferredHeight: 66
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 11; spacing: 7
            Label { text: "Sonido" }
            GlassSlider {
                Layout.fillWidth: true
                glyph: (cc.sink?.audio?.muted ?? false) ? "" : ""
                value: cc.sink?.audio?.volume ?? 0
                onMoved: v => { if (cc.sink?.audio) { cc.sink.audio.muted = false; cc.sink.audio.volume = v; } }
            }
        }
    }

    // Now Playing
    Tile {
        visible: cc.player !== null
        Layout.fillWidth: true
        Layout.preferredHeight: 64
        RowLayout {
            anchors.fill: parent; anchors.margins: 10; spacing: 10
            Rectangle {
                Layout.preferredWidth: 44; Layout.preferredHeight: 44
                radius: 9; color: Qt.rgba(1, 1, 1, 0.12); clip: true
                Image { anchors.fill: parent; source: cc.player?.trackArtUrl ?? ""; fillMode: Image.PreserveAspectCrop; visible: status === Image.Ready }
                Text { anchors.centerIn: parent; text: ""; color: Theme.textDim; font.family: Theme.iconFont; font.pixelSize: 16; visible: !(cc.player?.trackArtUrl) }
            }
            Column {
                Layout.fillWidth: true
                Label { width: parent.width; elide: Text.ElideRight; text: cc.player?.trackTitle || "Sin título" }
                Text { width: parent.width; elide: Text.ElideRight; text: cc.player?.trackArtist ?? ""; color: Theme.textDim; font.family: Theme.font; font.pixelSize: 12; renderType: Text.NativeRendering }
            }
            Repeater {
                model: [ { g: "", f: () => cc.player.previous() },
                         { g: cc.player?.isPlaying ? "" : "", f: () => cc.player.togglePlaying() },
                         { g: "", f: () => cc.player.next() } ]
                Text {
                    required property var modelData
                    text: modelData.g; color: "white"
                    font.family: Theme.iconFont; font.pixelSize: 14
                    MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: parent.modelData.f() }
                }
            }
        }
    }
}
