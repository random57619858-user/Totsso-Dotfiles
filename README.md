<div align="center">

# Totsso-Dotfiles

Un dotfile dinámico que se integra con **Sway** o **Hyprland** (tú eliges en la instalación),
Waybar, Kitty, Rofi, Mako y Matugen. Pensado para **Arch Linux y derivadas con systemd**
y para **Artix Linux con OpenRC**.

*Olvídate de los temas estáticos.* La paleta se extrae de tu fondo de pantalla
y se aplica en tiempo real a los bordes del compositor, Waybar, Kitty, Rofi, Mako,
Wlogout, Hyprlock y a los colores nombrados de GTK3/GTK4.

Además hay **temas de diseño** intercambiables en caliente desde Rofi:
`Modern` (píldoras redondeadas) y `Square` (bloques rectos, cero esquinas redondeadas).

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

---

## Comprobaciones del instalador

Antes de tocar nada, el script verifica:

- **No ejecutarse como root** y presencia de `sudo`.
- **Distribución**: familia Arch (por `/etc/os-release`), con aviso y confirmación si no lo es.
- **Init system**: systemd u OpenRC; aborta en runit, s6 o dinit.
- **Disponibilidad del compositor** en los repos (`pacman -Ssq`); si falta, se pide al AUR.
- **Aviso específico** al elegir Hyprland sobre OpenRC (necesita `elogind`; el agente polkit
  y los portals pueden venir del AUR).
- **DRM** (`/dev/dri`) para descartar render por software y **GPU NVIDIA** (aviso de variables).
- **Internet**, **espacio libre** (aviso bajo 4 GiB) y **bloqueo de pacman** (`db.lck`, con
  opción de limpiarlo si es huérfano).
- **Configuraciones existentes** (`~/.config/sway`, `hypr`, `waybar`, `rofi`, `kitty`),
  con respaldo opcional de cada una en `backup/`.
- **Paquetes**: si la instalación en lote falla, reintenta uno a uno, informa los que no
  existen en los repos y los reintenta desde el AUR.

---

## Temas

El diseño vive en `~/.config/totsso/themes/<nombre>/` y cada tema es una carpeta que
refleja `~/.config`: la geometría de Waybar, Rofi, Mako, Wlogout, Hyprlock, Kitty y del
propio compositor. Los colores **no** forman parte del tema: los sigue generando Matugen
desde el wallpaper, así que cualquier tema hereda la paleta Material You.

| Tema | Idea |
| :--- | :--- |
| **Modern** | Píldoras con `border-radius: 100px`, cajones animados de Apps e Info, tarjetas redondeadas en Rofi/Wlogout/Hyprlock y blur activo. |
| **Square** | Barra pegada al borde con borde inferior de acento, celdas de workspace rectas, separadores de 1px, taskbar siempre visible (sin cajones), Rofi con ventana de 2px y Hyprland sin rounding ni blur. |

### Cambiar de tema

- **Rofi:** `SUPER + T` (o `SUPER + D` y flechas hasta *themes*).
- **CLI:** `~/.config/totsso/scripts/themes.sh set square`
- **Rotar:** `~/.config/totsso/scripts/themes.sh next`

Al aplicarlo se reescriben los archivos del tema, Waybar se reinicia, Mako recarga,
Kitty refresca su paleta y el compositor hace `reload` (para `rounding`, `gaps` y blur).
El tema activo se guarda en `~/.config/totsso/theme`.

### Añadir un tema

1. `cp -r ~/.config/totsso/themes/modern ~/.config/totsso/themes/mi-tema`
2. Edita `meta.conf` (`name`, `description`, `icon`) y los archivos que quieras.
3. `themes.sh set mi-tema`. No hay que tocar ningún script: el tema se aplica copiando
   su árbol sobre `~/.config` y renderizando `waybar/config.template`.

---

## Componentes

### Entorno base

- **Sway** — Compositor Wayland (wlroots) para OpenRC o systemd.
- **Hyprland** — Compositor Wayland con animaciones, blur y config **Lua nativo**.
- **Waybar** — Workspaces, menú deslizante de apps, cava, MPRIS, bloque deslizante de Info, red y sesión.
- **Rofi** — Lanzador unificado (apps, wallpapers, clipboard) con tarjetas redondeadas.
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
│   ├── detect.sh            # detección de distro/init, elección y comprobaciones
│   ├── packages.sh          # paquetes por compositor e init, AUR
│   ├── services.sh          # audio, autostart, impresoras, flatpak, portals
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
`backup/<app>/`. Todo queda registrado en `install.log`; si algo falla se indica la línea
exacta del script.

Además, en systemd se respalda `/etc/nsswitch.conf` antes de habilitar mDNS para impresoras.

---

<div align="center">
  <i>No es el mejor dotfile del mundo pero espero que te guste :)</i>
</div>
