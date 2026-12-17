// macOS 26 Tahoe menu bar for one screen: Apple menu, app menus,
// menu extras (tray, battery, Wi-Fi, Control Center, Spotlight, clock)
// and their Liquid Glass panels.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Services.UPower
import Quickshell.Services.SystemTray
import "icons"

Scope {
    id: root
    required property var modelData

    property string openMenu: ""
    property string confirm: ""
    function toggle(name) { openMenu = (openMenu === name) ? "" : name; }
    function hoverTo(name) { if (openMenu !== "" && openMenu !== name) openMenu = name; }
    function close() { openMenu = ""; }
    // Hyprland 0.57 (Lua config): dispatch takes a Lua expression, e.g. hl.dsp.window.close().
    function hypr(cmd) { Hyprland.dispatch(cmd); }

    // Active app ---------------------------------------------------------
    // Focused window, from Hyprland's event socket ("activewindow>>class,title").
    // Hyprland.activeToplevel stays null on Hyprland 0.57, so track it directly.
    property string activeClass: ""
    readonly property bool hasWindow: activeClass !== ""
    readonly property string appId: activeClass
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "activewindow")
                root.activeClass = event.data.split(",")[0];
        }
    }
    Process {
        running: true
        command: ["sh", "-c", "hyprctl activewindow -j | sed -n 's/^ *\"class\": \"\\(.*\\)\",$/\\1/p'"]
        stdout: SplitParser { onRead: line => root.activeClass = line }
    }
    readonly property var entry: appId === "" ? null : (DesktopEntries.byId(appId) ?? DesktopEntries.heuristicLookup(appId))
    readonly property string appName: {
        if (appId === "") return "Escritorio";
        if (entry && entry.name) return entry.name;
        const tail = appId.split(".").pop();
        return tail.charAt(0).toUpperCase() + tail.slice(1);
    }

    // Menus ----------------------------------------------------------------
    readonly property var appleItems: [
        { text: "Acerca de este ordenador", action: () => Sys.run(["alacritty", "--hold", "-e", "fastfetch"]) },
        { sep: true },
        { text: "Ajustes del sistema…", action: () => Sys.run(["nwg-look"]) },
        { text: "Centro de control", action: () => Qt.callLater(() => root.openMenu = "cc") },
        { sep: true },
        { text: "Forzar salida…", shortcut: "Clic en la ventana", action: () => Sys.run(["hyprctl", "kill"]) },
        { sep: true },
        { text: "Reposo", action: () => Sys.run(["systemctl", "suspend"]) },
        { text: "Reiniciar…", action: () => root.confirm = "reboot" },
        { text: "Apagar equipo…", action: () => root.confirm = "poweroff" },
        { sep: true },
        { text: "Bloquear pantalla", shortcut: "⌘ Esc", action: () => Sys.sh("pidof hyprlock || hyprlock") },
        { text: "Cerrar sesión de " + Quickshell.env("USER") + "…", action: () => root.confirm = "logout" }
    ]
    readonly property var appItems: [
        { text: "Ocultar " + appName, enabled: root.hasWindow, action: () => hypr('hl.dsp.window.move({ workspace = "special:ocultas", follow = false })') },
        { text: "Mostrar ventanas ocultas", action: () => hypr('hl.dsp.workspace.toggle_special("ocultas")') },
        { sep: true },
        { text: "Salir de " + appName, shortcut: "⌘ W", enabled: root.hasWindow, action: () => hypr('hl.dsp.window.close()') }
    ]
    readonly property var fileItems: [
        { text: "Nueva ventana", enabled: entry !== null, action: () => entry.execute() },
        { sep: true },
        { text: "Cerrar ventana", shortcut: "⌘ W", enabled: root.hasWindow, action: () => hypr('hl.dsp.window.close()') }
    ]
    readonly property var windowItems: [
        { text: "Minimizar", enabled: root.hasWindow, action: () => hypr('hl.dsp.window.move({ workspace = "special:ocultas", follow = false })') },
        { text: "Pantalla completa", shortcut: "⌘ F", enabled: root.hasWindow, action: () => hypr('hl.dsp.window.fullscreen()') },
        { text: "Ventana flotante", shortcut: "⌘ T", enabled: root.hasWindow, action: () => hypr('hl.dsp.window.float({ action = "toggle" })') },
        { text: "Centrar", enabled: root.hasWindow, action: () => hypr('hl.dsp.window.center()') },
        { sep: true },
        { text: "Mover al escritorio 1", enabled: root.hasWindow, action: () => hypr('hl.dsp.window.move({ workspace = 1 })') },
        { text: "Mover al escritorio 2", enabled: root.hasWindow, action: () => hypr('hl.dsp.window.move({ workspace = 2 })') },
        { text: "Mover al escritorio 3", enabled: root.hasWindow, action: () => hypr('hl.dsp.window.move({ workspace = 3 })') },
        { sep: true }
    ].concat(minimizedItems)
    // Windows minimised with the yellow button (special:ocultas). Without a
    // Dock, they are listed in Ventana and come back to the current workspace.
    property var minimized: []
    Process {
        id: minProc
        property string buf: ""
        command: ["hyprctl", "clients", "-j"]
        stdout: SplitParser { onRead: line => minProc.buf += line }
        onExited: {
            try {
                root.minimized = JSON.parse(minProc.buf)
                    .filter(c => c.workspace && c.workspace.name === "special:ocultas")
                    .map(c => ({ address: c.address, title: c.title || c.class, cls: c.class }));
            } catch (e) { root.minimized = []; }
            minProc.buf = "";
        }
    }
    function refreshMinimized() { if (!minProc.running) minProc.running = true; }
    function restore(addr) {
        const ws = Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1;
        hypr('hl.dsp.window.move({ workspace = ' + ws + ', window = "address:' + addr + '" })');
        hypr('hl.dsp.focus({ window = "address:' + addr + '" })');
    }
    readonly property var minimizedItems: minimized.length === 0
        ? [ { header: true, text: "Ninguna ventana minimizada" } ]
        : [ { header: true, text: "Ventanas minimizadas" } ].concat(minimized.map(w => ({
              text: w.title.length > 42 ? w.title.slice(0, 41) + "…" : w.title,
              action: () => root.restore(w.address) })))

    readonly property var helpItems: [
        { text: "Atajos de teclado", shortcut: "⌘ K", action: () => Sys.sh("fuzzel --dmenu --prompt 'Atajos  ' --width 62 --lines 22 < $HOME/.config/hypr/atajos.txt") }
    ]

    // Clock -----------------------------------------------------------------
    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }
    readonly property string clockText: {
        const l = Qt.locale("es_ES");
        return (l.toString(now, "ddd d MMM") + "  " + l.toString(now, "H:mm")).replace(/\./g, "");
    }

    // Battery ---------------------------------------------------------------
    readonly property var bat: UPower.displayDevice
    readonly property real batLevel: bat ? (bat.percentage > 1 ? bat.percentage / 100 : bat.percentage) : 0
    readonly property bool charging: bat ? (bat.state === UPowerDeviceState.Charging || bat.state === UPowerDeviceState.FullyCharged || bat.state === UPowerDeviceState.PendingCharge) : false

    // Bar -------------------------------------------------------------------
    PanelWindow {
        id: bar
        screen: root.modelData
        anchors { top: true; left: true; right: true }
        implicitHeight: Theme.barHeight
        exclusiveZone: Theme.barHeight
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "qs-bar"

        RowLayout {
            anchors.left: parent.left
            anchors.leftMargin: 8
            height: parent.height
            spacing: 0
            MenuTitle { id: tApple; text: ""; glyph: true; active: root.openMenu === "apple"; onPressed: root.toggle("apple"); onEntered: root.hoverTo("apple") }
            MenuTitle { id: tApp; text: root.appName; bold: true; active: root.openMenu === "app"; onPressed: root.toggle("app"); onEntered: root.hoverTo("app") }
            MenuTitle { id: tFile; text: "Archivo"; active: root.openMenu === "file"; onPressed: root.toggle("file"); onEntered: root.hoverTo("file") }
            MenuTitle { id: tWin; text: "Ventana"; active: root.openMenu === "window"; onPressed: root.toggle("window"); onEntered: root.hoverTo("window") }
            MenuTitle { id: tHelp; text: "Ayuda"; active: root.openMenu === "help"; onPressed: root.toggle("help"); onEntered: root.hoverTo("help") }
        }

        RowLayout {
            anchors.right: parent.right
            anchors.rightMargin: 6
            height: parent.height
            spacing: 2

            Repeater {
                model: SystemTray.items
                StatusItem {
                    id: trayItem
                    required property var modelData
                    padding: 7
                    IconImage { source: trayItem.modelData.icon; implicitSize: 15 }
                    onPressed: m => {
                        root.close();
                        if (m.button === Qt.RightButton && trayItem.modelData.hasMenu) {
                            const p = trayItem.mapToItem(null, 0, trayItem.height);
                            trayItem.modelData.display(bar, p.x, p.y);
                        } else trayItem.modelData.activate();
                    }
                }
            }
            StatusItem {
                id: sBat
                visible: root.bat !== null && root.bat.isLaptopBattery
                active: root.openMenu === "battery"
                onPressed: root.toggle("battery"); onEntered: root.hoverTo("battery")
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Math.round(root.batLevel * 100) + " %"
                    color: Theme.text; font.family: Theme.font; font.pixelSize: Theme.fontSize - 1; font.weight: Font.Medium
                    renderType: Text.NativeRendering
                }
                BatteryIcon { anchors.verticalCenter: parent.verticalCenter; level: root.batLevel; charging: root.charging }
            }
            StatusItem {
                id: sWifi
                active: root.openMenu === "wifi"
                onPressed: root.toggle("wifi"); onEntered: root.hoverTo("wifi")
                WifiIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    bars: !Sys.wifiOn ? -1 : (Sys.ssid === "" ? 0 : Sys.signal > 66 ? 3 : Sys.signal > 40 ? 2 : 1)
                }
            }
            StatusItem {
                id: sCC
                active: root.openMenu === "cc"
                onPressed: root.toggle("cc"); onEntered: root.hoverTo("cc")
                ControlCenterIcon { anchors.verticalCenter: parent.verticalCenter }
            }
            StatusItem {
                id: sSearch
                onPressed: { root.close(); Sys.run(["fuzzel"]); }
                SearchIcon { anchors.verticalCenter: parent.verticalCenter }
            }
            StatusItem {
                id: sClock
                padding: 9
                active: root.openMenu === "clock"
                onPressed: root.toggle("clock"); onEntered: root.hoverTo("clock")
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.clockText
                    color: Theme.text; font.family: Theme.font; font.pixelSize: Theme.fontSize; font.weight: Font.Medium
                    renderType: Text.NativeRendering
                }
            }
        }
    }

    // Panels ----------------------------------------------------------------
    Popover { id: pApple; screen: root.modelData; anchorItem: tApple; open: root.openMenu === "apple"
        MenuList { items: root.appleItems; onTriggered: root.close() } }
    Popover { id: pApp; screen: root.modelData; anchorItem: tApp; open: root.openMenu === "app"
        MenuList { items: root.appItems; onTriggered: root.close() } }
    Popover { id: pFile; screen: root.modelData; anchorItem: tFile; open: root.openMenu === "file"
        MenuList { items: root.fileItems; onTriggered: root.close() } }
    Popover { id: pWin; screen: root.modelData; anchorItem: tWin; open: root.openMenu === "window"
        onOpenChanged: if (open) root.refreshMinimized()
        MenuList { items: root.windowItems; onTriggered: root.close() } }
    Popover { id: pHelp; screen: root.modelData; anchorItem: tHelp; open: root.openMenu === "help"
        MenuList { items: root.helpItems; onTriggered: root.close() } }

    Popover { id: pBat; screen: root.modelData; anchorItem: sBat; alignRight: true; open: root.openMenu === "battery"
        BatteryPanel { onDone: root.close() } }
    Popover { id: pWifi; screen: root.modelData; anchorItem: sWifi; alignRight: true; open: root.openMenu === "wifi"
        onOpenChanged: if (open) Sys.scan()
        WifiPanel { onDone: root.close() } }
    Popover { id: pCC; screen: root.modelData; anchorItem: sCC; alignRight: true; open: root.openMenu === "cc"
        gap: 5; radius: Theme.panelRadius; pad: 12
        ControlCenter {
            onOpenWifi: root.openMenu = "wifi"
            onLock: { root.close(); Sys.sh("pidof hyprlock || hyprlock"); }
        } }
    Popover { id: pCal; screen: root.modelData; anchorItem: sClock; alignRight: true; open: root.openMenu === "clock"
        gap: 5; radius: Theme.panelRadius; pad: 12
        onOpenChanged: if (open) cal.reset()
        CalendarPanel { id: cal } }

    ConfirmDialog {
        screen: root.modelData
        action: root.confirm
        onDismissed: root.confirm = ""
    }

    // `qs ipc call menubar open cc` (also used by keybinds in hyprland.lua).
    IpcHandler {
        target: "menubar"
        enabled: root.modelData === Quickshell.screens[0]
        function open(name: string): void { root.openMenu = name; }
        function toggle(name: string): void { root.toggle(name); }
        function close(): void { root.close(); }
        function dispatch(cmd: string): void { root.hypr(cmd); }
        function debug(): string { return root.activeClass + " → " + root.appName; }
    }

    // Click outside any panel closes it, like macOS.
    HyprlandFocusGrab {
        active: root.openMenu !== ""
        windows: [bar, pApple, pApp, pFile, pWin, pHelp, pBat, pWifi, pCC, pCal]
        onCleared: root.close()
    }
}
