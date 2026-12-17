// System state and actions that Quickshell has no service for:
// Wi-Fi (nmcli), Bluetooth (bluetoothctl), brightness (brightnessctl),
// power profile (asusctl on ASUS laptops, otherwise power-profiles-daemon),
// Do Not Disturb (makoctl).
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: sys

    property bool wifiOn: true
    property string ssid: ""
    property int signal: 0
    property bool btOn: false
    property real brightness: 1
    property string profile: "Balanced"
    property bool dnd: false
    property var networks: []      // [{ ssid, signal, secure, active, known }]
    property bool scanning: false

    function run(cmd) { Quickshell.execDetached(cmd); }
    function sh(script) { Quickshell.execDetached(["sh", "-c", script]); }
    function refresh() { if (!statusProc.running) statusProc.running = true; }
    function later() { refreshTimer.restart(); }

    function setWifi(on)  { wifiOn = on; run(["nmcli", "radio", "wifi", on ? "on" : "off"]); later(); }
    function setBt(on)    { btOn = on; sh("timeout 4 bluetoothctl power " + (on ? "on" : "off") + " </dev/null"); later(); }
    // Profiles are named like asusctl's: Quiet / Balanced / Performance.
    function setProfile(p){
        profile = p;
        const ppd = ({ Quiet: "power-saver", Balanced: "balanced", Performance: "performance" })[p];
        sh("if command -v asusctl >/dev/null; then asusctl profile set " + p +
           "; else powerprofilesctl set " + ppd + "; fi");
        later();
    }
    function setDnd(on)   { dnd = on; run(["makoctl", "mode", on ? "-a" : "-r", "dnd"]); }
    function setBrightness(v) {
        brightness = Math.max(0.02, Math.min(1, v));
        brightTimer.restart();
    }

    function scan() {
        if (scanning) return;
        scanning = true;
        scanProc.buf = [];
        scanProc.running = true;
    }

    function connect(net) {
        if (net.active) return;
        if (net.known)
            run(["nmcli", "connection", "up", "id", net.ssid]);
        else if (!net.secure)
            run(["nmcli", "dev", "wifi", "connect", net.ssid]);
        else
            // Password prompt in the same Spotlight-style glass as the launcher.
            sh("p=$(fuzzel --dmenu --password --lines 0 --width 36 --prompt " +
               "'Contraseña de " + net.ssid.replace(/'/g, "") + "  ') && [ -n \"$p\" ] && " +
               "nmcli dev wifi connect '" + net.ssid.replace(/'/g, "'\\''") + "' password \"$p\" " +
               "|| notify-send 'Wi-Fi' 'No se pudo conectar'");
        later();
    }

    function parse(line) {
        const i = line.indexOf("=");
        if (i < 0) return;
        const k = line.slice(0, i), v = line.slice(i + 1);
        if (k === "wifi") wifiOn = (v === "enabled");
        else if (k === "ssid") ssid = v;
        else if (k === "signal") signal = parseInt(v) || 0;
        else if (k === "bt") btOn = (v === "yes");
        else if (k === "bri" && !brightTimer.running) brightness = (parseInt(v) || 100) / 100;
        else if (k === "prof" && v !== "") profile = v;
        else if (k === "dnd") dnd = (v !== "0");
    }

    Process {
        id: statusProc
        command: ["sh", "-c",
            "export LC_ALL=C; " +
            "echo wifi=$(nmcli -t -f WIFI g); " +
            "a=$(nmcli -t -f ACTIVE,SIGNAL,SSID dev wifi | awk -F: '$1==\"yes\"{print $2\":\"$3; exit}'); " +
            "echo signal=${a%%:*}; echo ssid=${a#*:}; " +
            "echo bt=$(timeout 1 bluetoothctl show </dev/null 2>/dev/null | awk '/Powered:/{print $2; exit}'); " +
            "echo bri=$(brightnessctl -m | cut -d, -f4 | tr -d %); " +
            "if command -v asusctl >/dev/null; then echo prof=$(timeout 2 asusctl profile get 2>/dev/null | awk -F': ' '/Active profile/{print $2}'); " +
            "else echo prof=$(powerprofilesctl get 2>/dev/null | sed 's/power-saver/Quiet/;s/balanced/Balanced/;s/performance/Performance/'); fi; " +
            "echo dnd=$(makoctl mode | grep -c dnd)"]
        stdout: SplitParser { onRead: line => sys.parse(line) }
    }

    Process {
        id: scanProc
        property var buf: []
        command: ["sh", "-c",
            "export LC_ALL=C; known=$(nmcli -t -f NAME,TYPE connection show | awk -F: '$2~/wireless/{print $1}'); " +
            "nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID dev wifi list --rescan auto | " +
            "while IFS=: read -r use sig sec ssid; do [ -z \"$ssid\" ] && continue; " +
            "k=0; printf '%s\\n' \"$known\" | grep -Fxq \"$ssid\" && k=1; " +
            "echo \"$use|$sig|$sec|$k|$ssid\"; done"]
        stdout: SplitParser {
            onRead: line => {
                const p = line.split("|");
                if (p.length < 5) return;
                const ssid = p.slice(4).join("|");
                if (scanProc.buf.some(n => n.ssid === ssid)) return;
                scanProc.buf.push({ active: p[0] === "*", signal: parseInt(p[1]) || 0,
                                    secure: p[2] !== "" && p[2] !== "--", known: p[3] === "1", ssid: ssid });
            }
        }
        onExited: {
            sys.networks = scanProc.buf.slice().sort((a, b) => (b.active - a.active) || (b.known - a.known) || (b.signal - a.signal));
            sys.scanning = false;
        }
    }

    Timer { interval: 5000; running: true; repeat: true; triggeredOnStart: true; onTriggered: sys.refresh() }
    Timer { id: refreshTimer; interval: 1500; onTriggered: sys.refresh() }
    Timer {
        id: brightTimer; interval: 60
        onTriggered: sys.run(["brightnessctl", "-q", "set", Math.round(sys.brightness * 100) + "%"])
    }
}
