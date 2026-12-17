#!/usr/bin/env bash
# cachyos-tahoe: macOS 26 Tahoe "Liquid Glass" look for Hyprland on CachyOS / Arch.
# https://github.com/4R1ST0T3L3S/cachyos-tahoe
#
#   ./install.sh                 install everything (asks before the optional parts)
#   ./install.sh -y              same, answering yes to the optional parts
#   ./install.sh --dry-run       show what would be done, change nothing
#   ./install.sh --greeter       also switch the login screen to greetd + ReGreet
#   ./install.sh --no-firefox    leave Firefox alone
#   ./install.sh --no-greeter    leave the login screen alone
#   ./install.sh --no-packages   skip pacman/AUR (you installed the dependencies yourself)
#
# Every file it replaces is first copied to ~/.local/share/cachyos-tahoe/backups/<date>;
# ./restore.sh puts them back.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$HOME/.local/share/cachyos-tahoe/backups/$STAMP"
MANIFEST="$BACKUP/MANIFEST"
WORK="$(mktemp -d -t cachyos-tahoe.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT

YES=0 DRY=0 GREETER=0 FIREFOX=1 PACKAGES=1 NOGREETER=0
for a in "$@"; do
  case "$a" in
    -y|--yes)      YES=1 ;;
    --dry-run)     DRY=1 ;;
    --greeter)     GREETER=1 ;;
    --no-firefox)  FIREFOX=0 ;;
    --no-greeter)  NOGREETER=1 ;;
    --no-packages) PACKAGES=0 ;;
    -h|--help)     sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Opción desconocida: $a (usa --help)"; exit 1 ;;
  esac
done

# ---------- helpers ----------
bold=$'\e[1m' dim=$'\e[2m' red=$'\e[31m' grn=$'\e[32m' ylw=$'\e[33m' rst=$'\e[0m'
step() { printf '\n%s==> %s%s\n' "$bold" "$*" "$rst"; }
info() { printf '    %s\n' "$*"; }
warn() { printf '    %s! %s%s\n' "$ylw" "$*" "$rst"; }
die()  { printf '%sError: %s%s\n' "$red" "$*" "$rst" >&2; exit 1; }
run()  { if ((DRY)); then printf '    %s[dry-run] %s%s\n' "$dim" "$*" "$rst"; else "$@"; fi; }
ask()  { ((YES)) && return 0; local r; read -r -p "    $* [s/N] " r; [[ "$r" =~ ^[sSyY]$ ]]; }
have() { command -v "$1" >/dev/null 2>&1; }

# Copy $1 to $2, saving whatever was at $2 first (files or whole directories).
put() {
  local src="$1" dst="$2" rel="${2#"$HOME"/}"
  if ((DRY)); then info "${dim}[dry-run] $src -> $dst$rst"; return; fi
  mkdir -p "$BACKUP" "$(dirname "$dst")"
  if [[ -e "$dst" ]]; then
    mkdir -p "$BACKUP/files/$(dirname "$rel")"
    cp -a "$dst" "$BACKUP/files/$rel"
    echo "saved $rel" >> "$MANIFEST"
    [[ -d "$dst" ]] && rm -rf "$dst"
  else
    echo "new $rel" >> "$MANIFEST"
  fi
  cp -a "$src" "$dst"
}
# Save a file that is edited in place (kwriteconfig6, user.js…) before touching it.
save() {
  local f="$1" rel="${1#"$HOME"/}"
  ((DRY)) && return
  mkdir -p "$BACKUP"
  grep -qxF "saved $rel" "$MANIFEST" 2>/dev/null && return
  grep -qxF "new $rel" "$MANIFEST" 2>/dev/null && return
  if [[ -e "$f" ]]; then
    mkdir -p "$BACKUP/files/$(dirname "$rel")"; cp -a "$f" "$BACKUP/files/$rel"
    echo "saved $rel" >> "$MANIFEST"
  else
    echo "new $rel" >> "$MANIFEST"
  fi
}
kw() { run kwriteconfig6 "$@"; }

# ---------- checks ----------
step "Comprobaciones"
[[ $EUID -eq 0 ]] && die "ejecútalo con tu usuario, no como root (pedirá sudo cuando haga falta)."
have pacman || die "solo funciona en CachyOS / Arch Linux (no encuentro pacman)."
# Only touch the running session when installing into the real HOME of this user.
IN_HYPR=0
[[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" && "$HOME" == "$(getent passwd "$USER" | cut -d: -f6)" ]] && IN_HYPR=1
if pacman -Q hyprland >/dev/null 2>&1; then
  hv="$(pacman -Q hyprland | awk '{print $2}')"
  [[ "$(vercmp "$hv" 0.57)" -lt 0 ]] && die "hace falta Hyprland 0.57 o superior (config en Lua); tienes $hv. Actualiza con: sudo pacman -Syu"
  info "Hyprland $hv"
else
  info "Hyprland no está instalado: se instalará."
fi
((IN_HYPR)) && info "Sesión de Hyprland activa: se aplicará al momento." \
            || warn "No estás dentro de Hyprland: el semáforo de las ventanas se activará al entrar (ver al final)."
((DRY)) && warn "Modo prueba: no se cambia nada."

# ---------- packages ----------
PKGS=(hyprland hyprlock hypridle hyprpm hyprpolkitagent xdg-desktop-portal-hyprland
      swaybg mako fuzzel alacritty dolphin kvantum plasma-integration kconfig
      inter-font ttf-jetbrains-mono-nerd
      brightnessctl playerctl grim slurp wl-clipboard libnotify imagemagick
      networkmanager nm-connection-editor bluez-utils wireplumber
      nwg-look fastfetch
      git base-devel cmake meson cpio pkgconf sassc glib2 libxml2)
if ((PACKAGES)); then
  step "Paquetes"
  if ! have asusctl; then PKGS+=(power-profiles-daemon); fi
  run sudo pacman -S --needed --noconfirm "${PKGS[@]}"
  if have qs; then
    info "Quickshell ya está instalado."
  else
    info "Quickshell (barra de menús) viene de AUR: quickshell-git."
    if have paru; then run paru -S --needed --noconfirm quickshell-git
    elif have yay; then run yay -S --needed --noconfirm quickshell-git
    else
      run git clone --depth 1 https://aur.archlinux.org/quickshell-git.git "$WORK/quickshell-git"
      ((DRY)) || (cd "$WORK/quickshell-git" && makepkg -si --noconfirm --needed)
    fi
  fi
fi

# ---------- themes (downloaded from their authors, not bundled) ----------
step "Temas MacTahoe y cursor WhiteSur (de github.com/vinceliuice)"
clone() { run git clone -q --depth 1 "https://github.com/vinceliuice/$1.git" "$WORK/$1"; }
for r in MacTahoe-gtk-theme MacTahoe-icon-theme MacTahoe-kde WhiteSur-cursors; do clone "$r"; done
# MacTahoe GTK (dark, blur) also writes libadwaita CSS into ~/.config/gtk-4.0: save it first.
for f in gtk.css gtk-dark.css; do save "$HOME/.config/gtk-4.0/$f"; done
if ((DRY)); then info "[dry-run] instalar MacTahoe GTK, iconos, cursores y Kvantum"; else
  (cd "$WORK/MacTahoe-gtk-theme" && ./install.sh -c dark -o normal -b -l >/dev/null)
  (cd "$WORK/MacTahoe-icon-theme" && ./install.sh >/dev/null)
  (cd "$WORK/WhiteSur-cursors" && ./install.sh >/dev/null)
  mkdir -p "$HOME/.config/Kvantum/MacTahoeDark" "$HOME/.local/share/color-schemes"
  cp "$WORK"/MacTahoe-kde/Kvantum/MacTahoe/MacTahoeDark.{kvconfig,svg} "$HOME/.config/Kvantum/MacTahoeDark/"
  cp "$WORK/MacTahoe-kde/color-schemes/MacTahoeDark.colors" "$HOME/.local/share/color-schemes/"
  info "${grn}Temas instalados.$rst"
fi

# ---------- dotfiles ----------
step "Configuración (copia de lo anterior en $BACKUP)"
put "$REPO/config/hypr/hyprland.lua"   "$HOME/.config/hypr/hyprland.lua"
put "$REPO/config/hypr/hyprlock.conf"  "$HOME/.config/hypr/hyprlock.conf"
put "$REPO/config/hypr/hypridle.conf"  "$HOME/.config/hypr/hypridle.conf"
put "$REPO/config/hypr/atajos.txt"     "$HOME/.config/hypr/atajos.txt"
put "$REPO/config/hypr/scripts/poner-fondo.sh" "$HOME/.config/hypr/scripts/poner-fondo.sh"
put "$REPO/config/quickshell"          "$HOME/.config/quickshell"
put "$REPO/config/mako/config"         "$HOME/.config/mako/config"
put "$REPO/config/fuzzel/fuzzel.ini"   "$HOME/.config/fuzzel/fuzzel.ini"
put "$REPO/config/alacritty/alacritty.toml" "$HOME/.config/alacritty/alacritty.toml"
put "$REPO/config/gtk-3.0/settings.ini" "$HOME/.config/gtk-3.0/settings.ini"
put "$REPO/config/gtk-4.0/settings.ini" "$HOME/.config/gtk-4.0/settings.ini"
put "$REPO/config/Kvantum/kvantum.kvconfig" "$HOME/.config/Kvantum/kvantum.kvconfig"
put "$REPO/local/share/konsole/macOS.profile"       "$HOME/.local/share/konsole/macOS.profile"
put "$REPO/local/share/konsole/MacTahoe.colorscheme" "$HOME/.local/share/konsole/MacTahoe.colorscheme"
put "$REPO/local/share/kio/servicemenus/poner-fondo-hyprland.desktop" \
    "$HOME/.local/share/kio/servicemenus/poner-fondo-hyprland.desktop"

# Keyboard layout of the system (localectl), else keep the one already in use.
KB="$(localectl status 2>/dev/null | awk -F': ' '/X11 Layout/{print $2}' | cut -d, -f1)"
KB="${KB:-us}"
info "Distribución de teclado: $KB"
if ((!DRY)); then
  sed -i "s/^\(\s*kb_layout\s*=\s*\)\"[^\"]*\"/\1\"$KB\"/" "$HOME/.config/hypr/hyprland.lua"
  sed -i "s|__HOME__|$HOME|" "$HOME/.local/share/kio/servicemenus/poner-fondo-hyprland.desktop"
  chmod +x "$HOME/.config/hypr/scripts/poner-fondo.sh" \
           "$HOME/.local/share/kio/servicemenus/poner-fondo-hyprland.desktop"
fi

# Wallpaper: hyprlock needs a PNG; poner-fondo.sh (Dolphin, right click) changes it later.
WP="$HOME/.config/hypr/fondo-actual.png"
if [[ -e "$WP" ]] && ! ask "¿Cambiar tu fondo de pantalla por el degradado de cachyos-tahoe?"; then
  info "Se mantiene tu fondo."
else
  save "$WP"; run magick "$REPO/wallpapers/tahoe-degradado.jpg" "png:$WP"
fi

# ---------- KDE / Qt apps ----------
step "Apps de KDE y Qt (Kvantum MacTahoe, iconos, Inter)"
save "$HOME/.config/kdeglobals"
kw --file kdeglobals --group KDE     --key widgetStyle kvantum
kw --file kdeglobals --group Icons   --key Theme MacTahoe-dark
kw --file kdeglobals --group General --key ColorScheme MacTahoeDark
kw --file kdeglobals --group General --key font "Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
# Outside Plasma nothing applies a .colors file, so copy its colours into kdeglobals.
if ((!DRY)); then
  group=""
  while IFS= read -r line; do
    case "$line" in
      \[*\]) group="${line#[}"; group="${group%]}" ;;
      *=*) [[ "$group" == Colors:* || "$group" == ColorEffects:* || "$group" == WM ]] &&
           kwriteconfig6 --file kdeglobals --group "$group" --key "${line%%=*}" "${line#*=}" ;;
    esac
  done < "$HOME/.local/share/color-schemes/MacTahoeDark.colors"
fi

# Window buttons on the left (close, minimise, zoom). KDE's settings daemon copies
# this into GTK's button layout whenever a KDE app starts, so set it at the source.
save "$HOME/.config/kwinrc"
kw --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft "XIA"
kw --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight ""

# Konsole: macOS profile, no menu bar or toolbars. Toolbars can only be hidden
# for good with a kxmlgui override of Konsole's own .rc files (same version).
save "$HOME/.config/konsolerc"
kw --file konsolerc --group "Desktop Entry" --key DefaultProfile macOS.profile
kw --file konsolerc --group KonsoleWindow   --key ShowMenuBarByDefault false
kw --file konsolerc --group MainWindow      --key MenuBar Disabled
if have konsole; then
  kv="$(konsole --version 2>/dev/null | awk '{print $2}')"
  for f in konsoleui sessionui; do
    url="https://invent.kde.org/utilities/konsole/-/raw/v$kv/desktop/$f.rc"
    if ((DRY)); then info "[dry-run] $url (toolbars hidden)"; continue; fi
    if curl -sfL -o "$WORK/$f.rc" "$url"; then
      sed -i -E 's/<ToolBar name="(mainToolBar|sessionToolbar)"( hidden="true")?>/<ToolBar name="\1" hidden="true">/' "$WORK/$f.rc"
      put "$WORK/$f.rc" "$HOME/.local/share/kxmlgui5/konsole/$f.rc"
    else
      warn "No pude descargar $f.rc de Konsole $kv: Konsole conservará sus barras."
    fi
  done
fi

# ---------- GTK settings for apps that read gsettings ----------
if have gsettings; then
  gs() { run gsettings set org.gnome.desktop.interface "$@" 2>/dev/null || true; }
  gs gtk-theme 'MacTahoe-Dark'; gs icon-theme 'MacTahoe-dark'; gs cursor-theme 'WhiteSur-cursors'
  gs cursor-size 24; gs font-name 'Inter 10'; gs color-scheme 'prefer-dark'
  run gsettings set org.gnome.desktop.wm.preferences button-layout 'close,minimize,maximize:' 2>/dev/null || true
fi

# ---------- Firefox: traffic lights in the tab bar ----------
if ((FIREFOX)); then
  step "Firefox (semáforo en la barra de pestañas)"
  prof=""
  for base in "$HOME/.config/mozilla/firefox" "$HOME/.mozilla/firefox"; do
    [[ -f "$base/profiles.ini" ]] || continue
    # Profile in use: [Install…] Default=, else the profile marked Default=1.
    p="$(awk -F= '/^\[Install/{i=1;next} /^\[/{i=0} i&&$1=="Default"{print $2; exit}' "$base/profiles.ini")"
    [[ -z "$p" ]] && p="$(awk -F= '/^\[Profile/{path="";d=0} $1=="Path"{path=$2} $1=="Default"&&$2=="1"{print path; exit}' "$base/profiles.ini")"
    [[ -n "$p" ]] && { [[ "$p" = /* ]] && prof="$p" || prof="$base/$p"; break; }
  done
  if [[ -n "$prof" && -d "$prof" ]] && ask "¿Poner el semáforo de Mac en Firefox? (perfil ${prof##*/})"; then
    put "$REPO/firefox/userChrome.css" "$prof/chrome/userChrome.css"
    save "$prof/user.js"
    if ((!DRY)); then
      touch "$prof/user.js"
      # Our prefs win: drop any earlier value of the same pref, then append ours.
      while IFS= read -r l; do
        [[ "$l" == user_pref* ]] || continue
        key="${l%%,*}"
        grep -vF "$key," "$prof/user.js" > "$WORK/user.js" || true
        { cat "$WORK/user.js"; echo "$l"; } > "$prof/user.js"
      done < "$REPO/firefox/user.js"
    fi
    info "Reinicia Firefox para verlo."
  else
    info "Sin cambios en Firefox."
  fi
fi

# ---------- login screen ----------
step "Pantalla de inicio de sesión"
dm=""
[[ -L /etc/systemd/system/display-manager.service ]] &&
  dm="$(basename "$(readlink -f /etc/systemd/system/display-manager.service)" .service)"
uses_regreet=0
[[ "$dm" == greetd ]] && grep -q regreet /etc/greetd/config.toml 2>/dev/null && uses_regreet=1
if ((NOGREETER)); then
  info "Sin cambios (--no-greeter)."
elif ((uses_regreet)) || ((GREETER)); then
  if ((!uses_regreet)); then
    warn "Vas a cambiar tu gestor de inicio (${dm:-ninguno}) por greetd + ReGreet."
    warn "Si algo falla, entra con Ctrl+Alt+F2 y ejecuta: sudo systemctl enable --force ${dm:-sddm}"
    ask "¿Seguro?" || { info "Pantalla de inicio sin cambios."; GREETER=0; }
  fi
  if ((uses_regreet || GREETER)); then
    if ((!uses_regreet)); then
      run sudo pacman -S --needed --noconfirm greetd greetd-regreet cage
      ((DRY)) || {
        sudo cp -n /etc/greetd/config.toml "/etc/greetd/config.toml.antes-de-cachyos-tahoe" 2>/dev/null || true
        printf '[terminal]\nvt = 1\n\n[default_session]\ncommand = "env XKB_DEFAULT_LAYOUT=%s cage -s -mlast -- regreet"\nuser = "greeter"\n' "$KB" |
          sudo tee /etc/greetd/config.toml >/dev/null
        # Remember this user and Hyprland, so only the password is asked.
        sudo install -d -o greeter -g greeter /var/lib/regreet
        [[ -f /var/lib/regreet/state.toml ]] ||
          printf 'last_user = "%s"\n\n[user_to_last_sess]\n%s = "Hyprland"\n' "$USER" "$USER" |
            sudo tee /var/lib/regreet/state.toml >/dev/null
      }
    fi
    D=/usr/local/share/regreet
    run sudo install -d -o "$USER" -g "$USER" -m 755 "$D"
    run install -m 644 "$REPO/greeter/reboot.svg" "$REPO/greeter/poweroff.svg" "$D/"
    run magick "$WP" -resize '1920x1080^' -gravity center -extent 1920x1080 -blur 0x18 -modulate 75 "png:$D/fondo-login.png"
    # ReGreet can't centre the user's name: pad it by its width (Inter 15 px semibold ≈ 7.6 px a letter).
    name="$(getent passwd "$USER" | cut -d: -f5 | cut -d, -f1)"; name="${name:-$USER}"
    pad=$(( (270 - ${#name} * 76 / 10) / 2 )); ((pad < 8)) && pad=8
    if ((!DRY)); then
      for f in regreet.toml regreet.css; do
        [[ -f /etc/greetd/$f ]] && sudo cp -n "/etc/greetd/$f" "/etc/greetd/$f.antes-de-cachyos-tahoe"
      done
      sed "s/__NAME_PAD__/$pad/" "$REPO/greeter/regreet.css" > "$WORK/regreet.css"
      sudo install -m 644 "$REPO/greeter/regreet.toml" /etc/greetd/regreet.toml
      sudo install -m 644 "$WORK/regreet.css" /etc/greetd/regreet.css
    fi
    if ((GREETER && !uses_regreet)); then
      [[ -n "$dm" && "$dm" != greetd ]] && run sudo systemctl disable "$dm"
      run sudo systemctl enable greetd
    fi
    info "${grn}Pantalla de inicio estilo Tahoe lista (se verá en el próximo arranque).$rst"
  fi
else
  info "Usas ${dm:-otro gestor}: solo se da estilo a ReGreet. Para cambiarte a él: ./install.sh --greeter"
fi

# ---------- traffic lights (hyprbars via hyprpm) ----------
step "Semáforo en las ventanas (plugin hyprbars)"
if ((IN_HYPR)); then
  info "hyprpm compila el plugin para tu versión de Hyprland (puede tardar y pedir sudo)."
  run hyprpm update
  hyprpm list 2>/dev/null | grep -q hyprland-plugins || run hyprpm add https://github.com/hyprwm/hyprland-plugins
  run hyprpm enable hyprbars
  run hyprpm reload -n
else
  warn "Entra en Hyprland y ejecuta: $REPO/install-plugin.sh"
fi

# ---------- apply now ----------
if ((IN_HYPR && !DRY)); then
  step "Aplicando"
  hyprctl reload >/dev/null || true
  pkill -x qs 2>/dev/null || true; setsid qs >/dev/null 2>&1 &
  pkill -x mako 2>/dev/null || true; setsid mako >/dev/null 2>&1 &
  pkill -x swaybg 2>/dev/null || true; setsid swaybg -m fill -i "$WP" >/dev/null 2>&1 &
  hyprctl setcursor WhiteSur-cursors 24 >/dev/null 2>&1 || true
fi

step "${grn}Hecho$rst"
((DRY)) || info "Copia de lo que había: $BACKUP  (para volver atrás: ./restore.sh)"
info "Cierra sesión y vuelve a entrar para que todas las apps cojan el tema."
info "Super+K muestra los atajos."
