// macOS-style app switcher (⌘Tab), on Alt+Tab.
// Hyprland binds (hyprland.lua) drive it over IPC, so it never takes the
// keyboard away from the focused app:
//   Alt+Tab → next, Alt+Shift+Tab → prev, Alt+Esc → cancel,
//   releasing Alt → commit (focus the selected window).
// One tile per window, most recently used first, from every workspace;
// minimised windows (special:ocultas) are restored onto the current one.
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Widgets

Scope {
    id: sw

    property bool active: false        // between the first Alt+Tab and Alt release
    property bool shown: false         // panel visible (after a short delay, like macOS)
    property bool loading: false
    property bool pendingCommit: false
    property var items: []
    property int index: 0
    property int pendingSteps: 0

    function step(d) {
        if (!active) {
            active = true; loading = true; pendingCommit = false;
            pendingSteps = d; items = [];
            clients.running = true;
            showTimer.restart();
            return;
        }
        if (loading) { pendingSteps += d; return; }
        if (items.length > 0) index = (index + d + items.length) % items.length;
    }
    function commit() {
        if (!active) return;
        if (loading) { pendingCommit = true; return; }
        const it = items[index];
        reset();
        if (!it) return;
        if (it.ws === "special:ocultas") {
            Hyprland.dispatch(`hl.dsp.window.move({ workspace = "${focusedWs}", follow = false, window = "address:${it.address}" })`);
        }
        Hyprland.dispatch(`hl.dsp.focus({ window = "address:${it.address}" })`);
    }
    function reset() { active = false; shown = false; loading = false; pendingCommit = false; showTimer.stop(); }

    property string focusedWs: "1"

    Timer { id: showTimer; interval: 110; onTriggered: if (sw.active) sw.shown = true }

    Process {
        id: clients
        command: ["sh", "-c", "hyprctl clients -j; printf '\\036'; hyprctl activeworkspace -j"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.split("\x1e");
                let list = [];
                try {
                    list = JSON.parse(parts[0]);
                    sw.focusedWs = String(JSON.parse(parts[1]).name ?? "1");
                } catch (e) { list = []; }
                list = list.filter(c => c.mapped && !c.hidden && c.class !== "" && (c.workspace?.name ?? "") !== "")
                           .sort((a, b) => a.focusHistoryID - b.focusHistoryID);
                const count = {};
                for (const c of list) count[c.class] = (count[c.class] ?? 0) + 1;
                sw.items = list.map(c => {
                    const e = DesktopEntries.byId(c.class) ?? DesktopEntries.heuristicLookup(c.class);
                    const tail = c.class.split(".").pop();
                    const name = (e && e.name) ? e.name : tail.charAt(0).toUpperCase() + tail.slice(1);
                    return {
                        address: c.address,
                        ws: c.workspace.name,
                        icon: Quickshell.iconPath((e && e.icon) ? e.icon : c.class.toLowerCase(), "application-x-executable"),
                        label: count[c.class] > 1 && c.title ? `${name} — ${c.title}` : name
                    };
                });
                sw.loading = false;
                const n = sw.items.length;
                if (n === 0) { sw.reset(); return; }
                // Start on the previous window, like macOS.
                sw.index = n > 1 ? ((sw.pendingSteps % n) + n) % n : 0;
                if (sw.pendingCommit) sw.commit();
            }
        }
    }

    IpcHandler {
        target: "switcher"
        function next(): void { sw.step(1); }
        function prev(): void { sw.step(-1); }
        function commit(): void { sw.commit(); }
        function cancel(): void { sw.reset(); }
    }

    PanelWindow {
        id: win
        screen: Quickshell.screens[0]
        visible: sw.shown && sw.items.length > 0
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "qs-switcher"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        readonly property int shadowPad: 40
        // Tahoe sizes on a 1080p panel: 96 px icons in 116 px cells.
        readonly property int maxW: (screen ? screen.width : 1920) - 120
        readonly property int cell: Math.max(56, Math.min(116, Math.floor((maxW - 2 * pad) / Math.max(1, sw.items.length))))
        readonly property int icon: Math.round(cell * 0.83)
        readonly property int pad: 14
        implicitWidth: glass.width + shadowPad * 2
        implicitHeight: glass.height + shadowPad * 2

        RectangularShadow {
            anchors.fill: glass
            radius: glass.radius
            blur: 36
            spread: 0
            offset.y: 10
            color: Qt.rgba(0, 0, 0, 0.45)
        }

        Rectangle {
            id: glass
            anchors.centerIn: parent
            width: row.width + win.pad * 2
            height: win.cell + win.pad * 2 + 30
            radius: 30
            color: Theme.glass
            border.width: 1
            border.color: Theme.glassRim

            // Specular top edge.
            Rectangle {
                anchors { top: parent.top; horizontalCenter: parent.horizontalCenter; topMargin: 1 }
                width: parent.width - 2 * parent.radius
                height: 1
                color: Theme.glassRimTop
            }

            Row {
                id: row
                x: win.pad; y: win.pad
                Repeater {
                    model: sw.items
                    Item {
                        required property var modelData
                        required property int index
                        width: win.cell; height: win.cell
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 2
                            radius: 18
                            color: Qt.rgba(1, 1, 1, 0.16)
                            border.width: 1
                            border.color: Qt.rgba(1, 1, 1, 0.10)
                            visible: index === sw.index
                        }
                        IconImage {
                            anchors.centerIn: parent
                            implicitSize: win.icon
                            source: modelData.icon
                            asynchronous: true
                        }
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            onEntered: sw.index = index
                            onClicked: { sw.index = index; sw.commit(); }
                        }
                    }
                }
            }

            Text {
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 11 }
                width: Math.min(implicitWidth, glass.width - 28)
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
                text: sw.items[sw.index]?.label ?? ""
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 13
                font.weight: Font.Medium
            }
        }
    }
}
