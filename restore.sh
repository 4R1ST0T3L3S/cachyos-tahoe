#!/usr/bin/env bash
# Puts back what install.sh replaced. With no argument it uses the latest backup;
# pass a folder from ~/.local/share/cachyos-tahoe/backups to pick another one.
# Themes, packages and the login screen are left installed (see README).
set -euo pipefail
ROOT="$HOME/.local/share/cachyos-tahoe/backups"
B="${1:-$(ls -1d "$ROOT"/*/ 2>/dev/null | sort | tail -n 1)}"
B="${B%/}"
[[ -f "$B/MANIFEST" ]] || { echo "No hay ninguna copia en $ROOT"; exit 1; }
echo "Restaurando desde $B"
while read -r kind rel; do
  dst="$HOME/$rel"
  case "$kind" in
    saved) rm -rf "$dst"; mkdir -p "$(dirname "$dst")"; cp -a "$B/files/$rel" "$dst"; echo "  repuesto  ~/$rel" ;;
    new)   rm -rf "$dst"; echo "  quitado   ~/$rel" ;;
  esac
done < "$B/MANIFEST"
# Apply now, but only to the session of the HOME that was restored.
if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" && "$HOME" == "$(getent passwd "$USER" | cut -d: -f6)" ]]; then
  hyprctl reload >/dev/null || true
  # Restart the bar from whatever config is back (a menu bar must not just vanish).
  pkill -x qs 2>/dev/null || true
  [[ -f "$HOME/.config/quickshell/shell.qml" ]] && { setsid qs >/dev/null 2>&1 < /dev/null & }
fi
echo "Hecho. Cierra sesión y vuelve a entrar."
