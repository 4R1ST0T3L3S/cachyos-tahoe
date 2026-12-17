#!/usr/bin/env bash
# Set the desktop wallpaper on Hyprland (swaybg) from Dolphin's context menu
# ("Establecer como fondo de pantalla"). The image is copied to
# ~/.config/hypr/fondo-actual.png (converted to PNG so hyprlock reads it too), which hyprland.lua and hyprlock.conf read, so it
# survives reboots and moving/deleting the original.
f="$1"
dest="$HOME/.config/hypr/fondo-actual.png"
case "$(file -b --mime-type -- "$f")" in
  image/*) ;;
  *) notify-send "Fondo de pantalla" "Ese archivo no es una imagen"; exit 1 ;;
esac
magick "$f[0]" "png:$dest.tmp" && mv -f -- "$dest.tmp" "$dest" || { notify-send "Fondo de pantalla" "No se pudo leer la imagen"; exit 1; }
# Blurred, darkened copy for the login screen (ReGreet reads it; same look as hyprlock).
login=/usr/local/share/regreet/fondo-login.png
[ -w "${login%/*}" ] && magick "$dest" -resize 1920x1080^ -gravity center -extent 1920x1080 -blur 0x18 -modulate 75 "png:$login.tmp" \
  && mv -f -- "$login.tmp" "$login"
pkill -x swaybg
setsid swaybg -m fill -i "$dest" >/dev/null 2>&1 &
notify-send -i preferences-desktop-wallpaper "Fondo de pantalla" "$(basename -- "$f")"
