// macOS 26 Tahoe menu bar for Hyprland. Started from hyprland.lua (qs -d).
//@ pragma UseQApplication
import QtQuick
import Quickshell

ShellRoot {
    Variants {
        model: Quickshell.screens
        MenuBar {}
    }
    Switcher {}
}
