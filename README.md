# cachyos-tahoe

Aspecto de **macOS 26 Tahoe (Liquid Glass)** para **Hyprland en CachyOS**, sin dock.
Un solo comando deja el escritorio con barra de menús, semáforo en las ventanas,
Spotlight, Alt+Tab, Centro de control, pantalla de bloqueo y de inicio de sesión
al estilo de Apple, en modo oscuro.

> *English summary below.*

## Qué incluye

| Parte | Cómo |
|---|---|
| **Barra de menús** | Hecha con [Quickshell](https://quickshell.outfoxxed.me): menú Apple, nombre de la app activa, menús Archivo / Ventana / Ayuda que funcionan, iconos con las proporciones de SF Symbols, batería, Wi-Fi, fecha. |
| **Paneles de cristal** | Centro de control (Wi-Fi, Bluetooth, modo de energía, No molestar, brillo, sonido, «Ahora suena»), Wi-Fi, batería y calendario, con desenfoque real. |
| **Semáforo** | Rojo, amarillo y verde de 14 px en todas las ventanas (plugin `hyprbars`), símbolos al pasar el ratón, grises en ventanas inactivas. El amarillo minimiza y las ventanas vuelven desde *Ventana › Ventanas minimizadas*. |
| **Alt + Tab** | Selector de ventanas de cristal, como ⌘Tab. |
| **Ventanas** | Esquinas tipo *squircle*, borde con brillo, sombra suave, desenfoque y animaciones con muelle. |
| **Spotlight** | `fuzzel` con Super + Espacio. |
| **Apps** | GTK: tema [MacTahoe](https://github.com/vinceliuice/MacTahoe-gtk-theme) · KDE/Qt: Kvantum MacTahoe · iconos MacTahoe · cursor WhiteSur · fuente Inter · Alacritty y Konsole con la paleta de Terminal.app · Firefox con semáforo en la barra de pestañas. |
| **Bloqueo** (Super + Esc) | `hyprlock`: fecha, hora grande y contraseña en cápsula de cristal. |
| **Inicio de sesión** | ReGreet con el mismo estilo que el bloqueo (opcional). |
| **Fondos** | Clic derecho en una imagen en Dolphin › *Establecer como fondo de pantalla*. Cambia el escritorio, el bloqueo y el inicio de sesión. |

## Requisitos

- CachyOS (u otra Arch) con **Hyprland 0.57 o superior**: la configuración usa el formato Lua.
- Conexión a internet: los temas se descargan de sus autores originales, no van en este repo.

## Instalar

```bash
git clone https://github.com/4R1ST0T3L3S/cachyos-tahoe.git
cd cachyos-tahoe
./install.sh            # pregunta antes de lo opcional
```

Mejor si lo ejecutas **desde dentro de Hyprland**: así se aplica al momento y
se compila el plugin del semáforo. Si no, entra en Hyprland y ejecuta
`./install-plugin.sh`.

Opciones:

| Opción | Qué hace |
|---|---|
| `--dry-run` | Enseña todo lo que haría, sin cambiar nada. |
| `-y` | Responde que sí a lo opcional (fondo, Firefox). |
| `--greeter` | Cambia tu pantalla de inicio (SDDM u otra) por greetd + ReGreet con estilo Tahoe. |
| `--no-greeter` | No toca la pantalla de inicio. |
| `--no-firefox` | No toca Firefox. |
| `--no-packages` | No instala paquetes (si ya los tienes). |

La pantalla de inicio solo se cambia si ya usas ReGreet o si pasas `--greeter`.

## Volver atrás

Todo archivo que se sustituye se copia antes en
`~/.local/share/cachyos-tahoe/backups/<fecha>`.

```bash
./restore.sh            # deja tu configuración como estaba
```

Los temas y paquetes instalados se quedan; puedes quitarlos con `pacman -R`.
Si cambiaste la pantalla de inicio, las copias están en
`/etc/greetd/*.antes-de-cachyos-tahoe`.

## Atajos

| Atajo | Acción |
|---|---|
| Super + Espacio | Buscar y abrir apps |
| Super + Enter | Terminal |
| Super + E / B | Archivos / Navegador |
| Super + W | Cerrar ventana |
| Alt + Tab | Cambiar de ventana |
| Super + A | Centro de control |
| Super + C | Calendario |
| Super + 1…0 | Ir al escritorio 1…10 |
| Super + Esc | Bloquear |
| **Super + K** | **Todos los atajos** |

## Notas

- **Idioma:** los menús y textos están en español.
- **Fuente:** Apple no permite usar SF Pro fuera de sus sistemas. Se usa Inter,
  que es la más parecida, y los iconos de la barra están dibujados a mano.
- **Modo de energía:** usa `asusctl` en portátiles ASUS y `power-profiles-daemon`
  en el resto.
- **Apps Electron** (VS Code, Discord…) que dibujan sus propios botones pueden
  salir con botones dobles. Se puede quitar su barra con una regla
  `hyprbars:no_bar` en `~/.config/hypr/hyprland.lua`.
- **Después de actualizar Hyprland**, si desaparece el semáforo, ejecuta
  `./install-plugin.sh`.

## Créditos y licencia

- Temas GTK, iconos, Kvantum y cursores: [vinceliuice](https://github.com/vinceliuice)
  (GPL-3.0 / LGPL-3.0). Se descargan de sus repos al instalar.
- Plugin del semáforo: [hyprwm/hyprland-plugins](https://github.com/hyprwm/hyprland-plugins) (hyprbars).
- Barra: [Quickshell](https://git.outfoxxed.me/quickshell/quickshell).

El código y la configuración de este repo están bajo licencia [MIT](LICENSE).
No tiene relación con Apple Inc. macOS es una marca de Apple Inc.

---

## English summary

A one-command macOS 26 Tahoe "Liquid Glass" look for Hyprland (0.57+, Lua
config) on CachyOS/Arch, without a dock. It includes a Quickshell menu bar with
working menus and glass Control Center, Wi-Fi, battery and calendar panels;
traffic-light window buttons (hyprbars); a ⌘Tab-style Alt+Tab switcher; a
Spotlight-like launcher; the MacTahoe GTK, Kvantum and icon themes; and matching
hyprlock and ReGreet screens. UI text is in Spanish.

```bash
git clone https://github.com/4R1ST0T3L3S/cachyos-tahoe.git && cd cachyos-tahoe
./install.sh --dry-run   # preview
./install.sh             # install (backs up everything it replaces; ./restore.sh undoes it)
```
