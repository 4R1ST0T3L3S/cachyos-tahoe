// Visual constants for the macOS 26 Tahoe menu bar and its glass panels.
// Sizes are logical px on the 1080p panel (≈ Apple's 1x points).
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property string font: "Inter"
    readonly property string iconFont: "JetBrainsMono Nerd Font"

    readonly property int barHeight: 26
    readonly property int fontSize: 13        // menu titles and clock
    readonly property int menuFontSize: 13    // dropdown items

    readonly property color text: "#ffffff"
    readonly property color textDim: Qt.rgba(1, 1, 1, 0.5)
    readonly property color barHighlight: Qt.rgba(1, 1, 1, 0.2)

    // Liquid Glass: dark tint on top of Hyprland's blur, hairline rim.
    readonly property color glass: Qt.rgba(0.11, 0.11, 0.13, 0.58)
    readonly property color glassRim: Qt.rgba(1, 1, 1, 0.18)
    readonly property color glassRimTop: Qt.rgba(1, 1, 1, 0.32)
    readonly property color tile: Qt.rgba(1, 1, 1, 0.08)
    readonly property color tileRim: Qt.rgba(1, 1, 1, 0.10)
    readonly property color separator: Qt.rgba(1, 1, 1, 0.12)
    readonly property color accent: "#0a84ff"
    readonly property color red: "#ff453a"
    readonly property color green: "#30d158"

    readonly property real menuRadius: 12
    readonly property real panelRadius: 24
}
