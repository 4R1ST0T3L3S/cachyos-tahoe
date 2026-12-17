#!/usr/bin/env bash
# Traffic lights on every window: builds and enables the hyprbars plugin with
# hyprpm for the Hyprland you are running. Run it from inside Hyprland, and
# again after a Hyprland update if the traffic lights disappear.
set -euo pipefail
[[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]] || { echo "Ejecútalo desde dentro de Hyprland."; exit 1; }
command -v hyprpm >/dev/null || sudo pacman -S --needed --noconfirm hyprpm cmake meson cpio pkgconf git base-devel
hyprpm update
hyprpm list 2>/dev/null | grep -q hyprland-plugins || hyprpm add https://github.com/hyprwm/hyprland-plugins
hyprpm enable hyprbars
hyprpm reload -n
echo "Semáforo activado. Se cargará solo cada vez que entres (hyprland.lua ejecuta 'hyprpm reload -n')."
