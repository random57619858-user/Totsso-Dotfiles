<div align="center">

# Totsso-Dotfiles

Un dotfile dinámico que se integra con **Sway** o **Hyprland** (tú eliges en la instalación),
Waybar, Kitty, Rofi, Mako y Matugen. Pensado para **Arch Linux y derivadas con systemd**
y para **Artix Linux con OpenRC**.

*Olvídate de los temas estáticos.* La paleta se extrae de tu fondo de pantalla
y se aplica en tiempo real a los bordes del compositor, Waybar, Kitty, Rofi, Mako,
Wlogout, Hyprlock y a los colores nombrados de GTK3/GTK4.

Además hay **temas de diseño** intercambiables en caliente desde Rofi:
`Modern` (píldoras redondeadas) y `Square` (barra superior flotante de esquinas rectas).

</div>

---

## Un solo repositorio, dos sesiones

`Totsso-Dotfiles` unifica los antiguos repositorios de Sway y de Hyprland. La barra,
el lanzador, el portapapeles, los wallpapers, la tematización y las apps opcionales son
exactamente los mismos; solo cambia la capa de sesión:

| | Sway | Hyprland |
| :--- | :--- | :--- |
| Configuración | `sway/config` (texto) | `hypr/hyprland.lua` (Lua nativo) |
| Fondos | `swaybg` | `hyprpaper` |
| Workspaces en Waybar | módulo `sway/workspaces` | módulo `hyprland/workspaces` |
| Init system | systemd · OpenRC | systemd · OpenRC (con `elogind`) |

El instalador detecta el sistema, sugiere el compositor que encaja con el init
(**OpenRC → Sway**, **systemd → Hyprland**) y te deja elegir el otro igualmente.
Después renderiza solo las piezas que dependen del compositor:

- `waybar/config` (módulo de workspaces),
- `matugen/config.toml` (plantilla de colores del compositor),
- `fastfetch/config.jsonc` (logo de la distro),
- `~/.config/totsso/compositor` (marca que leen los scripts de sesión).

Los scripts de sesión (`totsso-lock.sh`, `totsso-power.sh`, `totsso-theme-mode.sh`,
`totsso-session-start.sh`) son únicos y detectan el compositor en tiempo de ejecución.

---

## Instalación

### Requisitos

- **Arch Linux** (o derivada: EndeavourOS, CachyOS, Garuda, Manjaro) con **systemd**, o
  **Artix Linux** con **OpenRC**.
- Conexión a internet y `sudo`.
- `pacman` (el instalador usa los repos oficiales + AUR vía helper).

> Si falta `git`, `curl`, `wget` o `unzip`, el instalador los instala primero.

### Clonar y ejecutar

```bash
git clone https://github.com/random57619858-user/Totsso-Dotfiles
cd Totsso-Dotfiles
./install.sh
```

### Opciones

```bash
./install.sh                    # menú interactivo (recomendado)
./install.sh --sway             # sesión Sway sin preguntar
./install.sh --hyprland         # sesión Hyprland sin preguntar
./install.sh --theme square     # tema inicial (modern por defecto)
./install.sh --yes              # desatendido: acepta todo y la opción recomendada
./install.sh --help             # ayuda
```

`--yes` sin `--sway`/`--hyprland` elige el compositor recomendado para tu init
y, si no quieres apps opcionales, no lo uses.

### Reinstalar y convivencia Sway + Hyprland

El instalador es **idempotente**: puedes ejecutarlo tantas veces como quieras.

- **Mismo compositor:** refresca su configuración (con respaldo previo) y deja el resto igual.
  El arranque automático no se duplica: hay un bloque marcado
  (`# >>> totsso session >>>`) que se reescribe entero, y los bloques antiguos sin marcar se
  eliminan.
- **Otro compositor:** se **añade** sin borrar el anterior. Los dos conviven porque comparten
  todo lo que no es sesión (`waybar`, `rofi`, `mako`, `wlogout`, `kitty`, `totsso/scripts`,
  temas, fuentes, iconos, pipewire, portal y polkit) y cada uno mantiene sus archivos en
  `~/.config/sway` y `~/.config/hypr`.
- El arranque automático en tty1 apunta siempre al compositor de la última ejecución; el
  instalador avisa de a qué apuntaba antes de cambiarlo.
- `~/.config/totsso/sessions` lista las sesiones instaladas y `~/.config/totsso/compositor`
  guarda la activa, que es el respaldo que usan los scripts cuando no hay variables de sesión.
- Los paquetes del otro compositor no se desinstalan nunca (quitarlos es decisión tuya).

---

## Comprobaciones del instalador

Antes de tocar nada, el script verifica:

- **No ejecutarse como root** y presencia de `sudo`.
- **Distribución**: familia Arch (por `/etc/os-release`), con aviso y confirmación si no lo es.
- **Init system**: systemd u OpenRC; aborta en runit, s6 o dinit.
- **Disponibilidad del compositor** en los repos (`pacman -Ssq`); si falta, se pide al AUR.
- **Sesión y asientos** (`scripts/checks.sh`): `loginctl`/`seat0`, `XDG_RUNTIME_DIR`, `elogind`
  instalado y en el runlevel `boot`, `pam_elogind` en `/etc/pam.d/system-login` y
  `dbus-run-session`. Son los cuatro fallos típicos de Wayland en Artix/OpenRC.
- **Gráficos**: nodo DRM (`/dev/dri/renderD*`), `mesa`, y el driver Vulkan/VA-API según la GPU
  (`vulkan-radeon`, `vulkan-intel`, `egl-wayland`). En NVIDIA además comprueba
  `nvidia_drm.modeset=1` y `nvidia-utils`, y avisa en vez de instalar el módulo del kernel.
- **Portal**: elige `xdg-desktop-portal-hyprland` para Hyprland y `xdg-desktop-portal-wlr` para
  Sway; si el del compositor no está en los repos cae al otro backend y lo anota.
- **Polkit**: busca un agente disponible (`hyprpolkitagent`, `polkit-kde-agent`, `polkit-gnome`,
  `lxqt-policykit`) y guarda el elegido para el menú de apagado y las apps gráficas.
- **Extras del compositor**: `qt6-wayland`/`qt5-wayland` y `hyprland-qtutils` en Hyprland,
  `swaylock` en Sway.
- **Internet**, **espacio libre** (aviso bajo 4 GiB) y **bloqueo de pacman** (`db.lck`, con
  opción de limpiarlo si es huérfano).
- **Configuraciones existentes** (`~/.config/sway`, `hypr`, `waybar`, `rofi`, `kitty`),
  con respaldo opcional de cada una en `backup/<fecha>/`.
- **Paquetes**: si la instalación en lote falla, reintenta uno a uno, informa los que no
  existen en los repos y los reintenta desde el AUR.

Al terminar, el resumen muestra compositor, init, tema, sesiones instaladas, portal, agente
polkit, GPU y las notas pendientes (driver NVIDIA, portal AUR, PAM…).

---

## Temas

El diseño vive en `~/.config/totsso/themes/<nombre>/` y cada tema es una carpeta que
refleja `~/.config`: la geometría de Waybar, Rofi, Mako, Wlogout, Hyprlock, Kitty y del
propio compositor. Los colores **no** forman parte del tema: los sigue generando Matugen
desde el wallpaper, así que cualquier tema hereda la paleta Material You.

| Tema | Idea |
| :--- | :--- |
| **Modern** | Barra superior flotante de píldoras con `border-radius: 100px`, cava, cajón animado de Info, tarjetas redondeadas en Rofi/Wlogout/Hyprlock, ventanas con `rounding = 10`, blur activo y sin sombra en los bordes. |
| **Square** | Barra superior flotante de 32 px con esquinas rectas y cero radios; pánel sólido y sin líneas entre módulos, workspaces en celdas rectas con el activo relleno de acento, MPRIS con pista y reloj al centro, y a la derecha Info con su cajón desplegable, volumen con porcentaje, red con SSID, batería con porcentaje y sesión; Rofi compacto con filas de tema sin descripción y selección rellena de acento, Mako con iconos y Hyprland con `rounding = 0`, sin blur ni sombras y atenuando ventanas inactivas. |

Los dos temas comparten la mayoría de los módulos y la barra superior flotante: lo que cambia
es el envoltorio. En Square todo es recto, el panel es sólido y sin separadores, y el único
adorno es el relleno del workspace activo; en Modern cada módulo es una píldora con borde.
Ninguno de los dos usa ya el cajón de Apps: la barra muestra solo lo esencial y el estado
completo a la derecha. Los dos comparten los mismos `gaps` de Hyprland (0 / 8), así que cambiar
de tema no mueve las ventanas, y el buscador de Rofi no muestra texto de ayuda.

### Cambiar de tema

- **Rofi:** `SUPER + T` (o `SUPER + D` y flechas hasta *themes*).
- **CLI:** `~/.config/totsso/scripts/themes.sh set square`
- **Rotar:** `~/.config/totsso/scripts/themes.sh next`

Al aplicarlo se reescriben los archivos del tema (incluidas las descripciones en inglés que
muestra la notificación), Waybar se reinicia, Mako recarga,
Kitty refresca su paleta y el compositor hace `reload` (para `rounding`, `gaps` y blur).
El tema activo se guarda en `~/.config/totsso/theme`.

Si tienes Sway y Hyprland instalados a la vez, el tema se escribe en **las dos** capas
(`sway/theme.conf` y `hypr/theme.lua`), así que al cambiar de sesión el diseño ya está
sincronizado.

### Añadir un tema

1. `cp -r ~/.config/totsso/themes/modern ~/.config/totsso/themes/mi-tema`
2. Edita `meta.conf` (`name`, `description`, `icon`) y los archivos que quieras.
3. `themes.sh set mi-tema`. No hay que tocar ningún script: el tema se aplica copiando
   su árbol sobre `~/.config` y renderizando `waybar/config.template`.

`hypr/theme.lua` acepta estas claves (las que falten usan el valor por defecto):

```lua
rounding, rounding_power, border_size, gaps_in, gaps_out,
active_opacity, inactive_opacity, dim_inactive, dim_strength,
shadow, shadow_range, shadow_render_power,
blur, blur_size, blur_passes
```

`sway/theme.conf` acepta las directivas de Sway (`gaps inner/outer`, `smart_gaps`,
`smart_borders`, `default_border`…). Sway no puede redondear ventanas: eso solo lo hace
Hyprland desde `theme.lua`.

---

## Componentes

### Entorno base

- **Sway** — Compositor Wayland (wlroots) para OpenRC o systemd.
- **Hyprland** — Compositor Wayland con animaciones, blur y config **Lua nativo**.
- **Waybar** — Workspaces, menú deslizante de apps, cava, MPRIS, bloque deslizante de Info, red y sesión.
- **Rofi** — Lanzador unificado (apps, wallpapers, clipboard, temas) con los modos como pestañas superiores; el acabado lo decide el tema.
- **Kitty** — Terminal.
- **Fish** — Shell interactiva (se desactiva el saludo).
- **Cava** — Visualizador de audio integrado en Waybar.

### Tematización y fondos

- **Swaybg / Hyprpaper** — Fondos estáticos según el compositor.
- **Matugen** — Paletas Material You desde el wallpaper (compilado con `cargo`).
- **Mako** — Notificaciones dinámicas con urgencias y modo No Molestar.

### Utilidades

- **Cliphist**, **Grim + Slurp**, **PipeWire + WirePlumber**
  (servicios de usuario de systemd u OpenRC), **hyprlock**, **hyprpolkitagent**
  (o `polkit-kde-agent` en Sway), **wlogout**, **Fastfetch**.
- **GDM** — Gestor de inicio (opcional en systemd).
- **CUPS**, **Flatpak** — Opcionales.

---

## Apps opcionales

Todas vía AUR (helper `trizen`, `yay` o `paru`). Puedes elegir **0) Skip**:

- **Navegador:** `brave-bin`, `ungoogled-chromium`, `zen-browser-bin`, `ladybird` (Flatpak)
- **Discord:** `serein-bin`, `legcord-bin`, `dissent-bin`
- **Música:** `simpmusic-bin`, `limusic-bin`
- **Ofimática:** `onlyoffice-bin`, `openoffice-bin`
- **Editor:** `vscodium-bin`, `lapce-git`

---

## Atajos principales

Iguales en ambos compositores:

| Atajo | Acción |
| :--- | :--- |
| `SUPER + Q` | Terminal (Kitty) |
| `SUPER + D` | Lanzador unificado: apps / wallpapers / clipboard (`←` `→` cambia de apartado) |
| `SUPER + W` | Selector de wallpaper |
| `SUPER + T` | Selector de tema (Modern / Square) |
| `SUPER + A` | Portapapeles (dentro del lanzador) |
| `SUPER + C` | Cerrar ventana activa |
| `SUPER + V` | Alternar flotante |
| `SUPER + M` | Reproducir / pausar |
| `SUPER + R` | Recargar la configuración del compositor |
| `SUPER + L` | Bloquear pantalla con `hyprlock` |
| `SUPER + SHIFT + X` / `SUPER + SHIFT + E` | Menú de apagado (wlogout) |
| `SUPER + 1-0` | Cambiar de workspace |
| `SUPER + SHIFT + 1-0` | Mover ventana a workspace |
| `SUPER + flechas` | Enfocar ventana (`SHIFT` para mover) |
| `SUPER + Print` | Captura de pantalla al portapapeles |

En Hyprland además: `SUPER + arrastrar` mueve la ventana, `SUPER + clic derecho + arrastrar`
la redimensiona y `SUPER + rueda` cambia de workspace.

---

## Estructura del repositorio

```text
Totsso-Dotfiles/
├── install.sh
├── scripts/                 # instalador
│   ├── common.sh            # UI, respaldos, plantillas, matugen, iconos
│   ├── detect.sh            # detección de distro/init y elección de compositor
│   ├── checks.sh            # asientos, PAM, gráficos, portal, polkit, convivencia
│   ├── packages.sh          # paquetes por compositor e init, AUR
│   ├── services.sh          # audio, sesión, autostart, impresoras, flatpak, portals
│   ├── deploy.sh            # despliegue y renderizado de configuraciones
│   └── optional.sh          # apps opcionales
├── sway/                    # solo sesión Sway
├── hypr/                    # player (ambas) y sesión Hyprland
├── totsso/                  # ~/.config/totsso
│   ├── common.sh
│   ├── scripts/             # sesión + themes.sh
│   └── themes/
│       ├── modern/          # waybar, rofi, mako, wlogout, hyprlock,
│       └── square/          # kitty, sway/theme.conf, hypr/theme.lua
├── waybar/                  # módulos (cava, net, dnd, temp)
├── rofi/                    # launcher, clipboard, wallpaper
├── matugen/                 # config.toml.template + plantillas de color
├── fastfetch/               # config.jsonc.template
└── wallpapers/
```

Los archivos `*.template` se renderizan al instalar: nunca los copies a mano.

---

## Respaldos y logs

Antes de reemplazar `~/.config/<app>`, el instalador pregunta si quieres respaldarlo en
`backup/<fecha-hora>/<app>/`, así que cada ejecución conserva su propio respaldo y no pisa
el de la anterior. Todo queda registrado en `install.log`; si algo falla se indica la línea
exacta del script.

Además, en systemd se respalda `/etc/nsswitch.conf` antes de habilitar mDNS para impresoras.

---

<div align="center">
  <i>No es el mejor dotfile del mundo pero espero que te guste :)</i>
</div>
