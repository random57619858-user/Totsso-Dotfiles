<div align="center">

# Totsso-Dotfiles

Configuración de escritorio para **Arch Linux** y **Artix Linux** con **Sway** o **Hyprland**.
Un mismo entorno (barra, lanzador, notificaciones, terminal, atajos) sobre dos compositores,
con una paleta propia por tema, su wallpaper a juego y tres estilos visuales: **Modern**, **Retrowave** y **Aurora**.

![Plataformas](https://img.shields.io/badge/plataformas-Arch%20%7C%20Artix-1793D1?style=flat)
![Compositor](https://img.shields.io/badge/compositor-Sway%20%7C%20Hyprland-4C8BF5?style=flat)
![Licencia](https://img.shields.io/badge/licencia-GPL--3.0-2E7D32?style=flat)

</div>

---

## Índice

- [Capturas](#capturas)
- [Qué incluye](#qué-incluye)
- [Requisitos](#requisitos)
- [Instalación](#instalación)
- [Primer inicio](#primer-inicio)
- [Sway o Hyprland](#sway-o-hyprland)
- [Temas](#temas)
- [Atajos](#atajos)
- [Apps opcionales](#apps-opcionales)
- [Solución de problemas](#solución-de-problemas)
- [Actualizar, respaldos y desinstalar](#actualizar-respaldos-y-desinstalar)
- [Personalización](#personalización)
- [Qué comprueba el instalador](#qué-comprueba-el-instalador)
- [Estructura](#estructura)
- [Créditos y licencia](#créditos-y-licencia)

---

## Capturas

<div align="center">

**Retrowave**

<img src="Screenshots/retrowave-theme.png" alt="Tema Retrowave" width="900">

**Modern**

<img src="Screenshots/modern-theme.png" alt="Tema Modern" width="900">

**Aurora**

<img src="Screenshots/aurora-theme.png" alt="Tema Aurora" width="900">

</div>

---

## Qué incluye

- **Compositor:** Sway (ligero) o Hyprland (animaciones y desenfoque), a elegir al instalar.
- **Barra (Waybar):** workspaces, Cava, MPRIS, reloj con calendario, CPU/RAM/temperatura,
  volumen, red con SSID, batería (solo si el equipo tiene una), modo No Molestar y apagado.
- **Lanzador (Rofi):** pestañas solo con iconos de Font Awesome (cohete para apps,
  portapapeles y paleta de temas); `←` `→` cambia de pestaña.
- **Notificaciones (Mako)** con modo No Molestar desde la barra.
- **Kitty** y **Fish** (prompt con directorio, rama de Git y colores del tema), **Nautilus**,
  **nwg-look** y **fastfetch** (con tu propia configuración: los temas no la tocan).
- **cliphist** para el historial del portapapeles, **grim/slurp** para capturas,
  **hyprlock** para bloquear y **wlogout** (o un menú Rofi) para apagar.
- **Portales** (`xdg-desktop-portal` + backend del compositor) y **polkit** configurados
  por el instalador.
- **Fuentes:** JetBrainsMono Nerd Font para texto, números e iconos de la barra, con
  Font Awesome como apoyo; el instalador las añade siempre, en todos los temas.
- **Colores y wallpapers:** cada tema trae su propia paleta y su fondo. Al aplicar un tema
  se despliegan los colores de la barra, terminal, lanzador, notificaciones, wlogout, GTK
  y se aplica su wallpaper. Sin extracción dinámica ni dependencias externas.
- **Wallpapers incluidos:** se copian a `~/Pictures` y se aplica el del tema elegido.
- **Extras opcionales:** soporte de impresoras (CUPS/Avahi), Flatpak con Flathub y GDM
  como pantalla de inicio de sesión.

---

## Requisitos

- Arch Linux (o derivada: EndeavourOS, CachyOS, Manjaro, Garuda) o Artix Linux con OpenRC.
- `pacman` y un init soportado: **systemd** u **OpenRC**.
- Conexión a internet y acceso a `sudo`.
- GPU con soporte Wayland y Mesa (VA-API para decodificación). Hyprland necesita además Vulkan.
- No ejecutar el instalador como root.

---

## Instalación

```bash
git clone https://github.com/random57619858-user/Totsso-Dotfiles
cd Totsso-Dotfiles
./install.sh
```

### Opciones del instalador

| Flag | Qué hace |
| :--- | :--- |
| `-y`, `--yes` | Modo desatendido: acepta todos los prompts y la app recomendada |
| `--sway` | Instala la sesión de Sway |
| `--hyprland` | Instala la sesión de Hyprland |
| `--theme <nombre>` | Tema inicial: `modern` (por defecto), `retrowave` o `aurora` |
| `-h`, `--help` | Muestra la ayuda |

Ejemplo:

```bash
./install.sh --yes --sway --theme retrowave
```

Sin `--sway` ni `--hyprland`, el instalador pregunta y sugiere el compositor que encaja
con el init detectado (OpenRC → Sway, systemd → Hyprland).

Durante la instalación se actualiza el sistema, se instalan paquetes, PipeWire, fuentes,
el portal y el agente de polkit; después se despliegan las configuraciones, se copian los
wallpapers y se aplica el tema elegido con su fondo y su paleta. Todo queda en `install.log`.

---

## Primer inicio

Al terminar, reinicia o cierra la sesión:

- **systemd:** el instalador ofrece instalar y activar **GDM**. Si lo rechazas, arranca a mano.
- **OpenRC:** ofrece arrancar el compositor automáticamente al entrar por **tty1**. Si lo
  rechazas, arranca a mano.

```bash
# Arranque manual desde una tty
dbus-run-session sway
dbus-run-session Hyprland
```

`dbus-run-session` importa: sin él no funcionan notificaciones, portales ni polkit.

En el primer inicio ya tendrás:

- El wallpaper del tema elegido (Kita.png en Modern) y su paleta ya aplicados.
- El tema que hayas elegido (o **Modern** por defecto).
- Los atajos y el layout de teclado **latam** (cámbialo en [Personalización](#personalización)).
- La barra y el lanzador listos; desde el lanzador puedes cambiar de tema.

---

## Sway o Hyprland

Comparten toda la configuración visual; solo cambia el compositor que gestiona las ventanas.

| | Sway | Hyprland |
| :--- | :--- | :--- |
| Encaja mejor con | Artix / OpenRC | Arch / systemd |
| Estilo | minimalista | animaciones y blur |
| Fondos | `swaybg` | `hyprpaper` |
| Configuración | `sway/config` | `hypr/hyprland.lua` |

El instalador detecta el sistema y sugiere el que corresponde, pero puedes elegir el otro.

Los dos pueden convivir: si ejecutas el instalador de nuevo y eliges el otro compositor,
se añade sin borrar el primero. Ambos quedan registrados como sesiones disponibles.
En OpenRC, el autostart de tty1 apunta al **último compositor instalado**; en systemd sin
gestor de pantalla, arranca el que quieras a mano (o instala GDM).

---

## Temas

Un tema cambia la forma de la barra, el lanzador, las notificaciones y las ventanas, y
trae su propia paleta y su wallpaper. Cada paleta está extraída del fondo que acompaña al
tema: al aplicarlo se copian sus colores a `~/.config` y se pone el fondo declarado en
`meta.conf` con `wallpaper=`.

| Tema | Wallpaper | Estilo |
| :--- | :--- | :--- |
| **Modern** | `Kita.png` | Módulos tipo píldora, bordes suaves, Verde de bosque, crema y dorado. |
| **Retrowave** | `retrowave.jpg` | Barra flotante de una pieza con línea neón, workspaces como celdas de CRT sin números, Magenta, lavanda y naranja. |
| **Aurora** | `city.jpg` | Barra plana a todo lo ancho y tono sobre tono, Blanco cálido, piedra y luz de farola. |

### Usar un tema

Desde el lanzador, en la pestaña de temas, o con el script:

```bash
~/.config/totsso/scripts/themes.sh list      # temas disponibles
~/.config/totsso/scripts/themes.sh current   # tema activo
~/.config/totsso/scripts/themes.sh set retrowave
~/.config/totsso/scripts/themes.sh next      # siguiente tema
```

`set` acepta `--no-reload` como segundo argumento para no recargar clientes. Aplicar un
tema también aplica su wallpaper.

### Crear un tema

```bash
cp -r ~/.config/totsso/themes/modern ~/.config/totsso/themes/mi-tema
```

Edita lo que quieras dentro de la carpeta y ajusta `meta.conf`:

```ini
name=Mi Tema
description=Mi nuevo tema
icon=󰏘
wallpaper=rainy.png
```

Después: `~/.config/totsso/scripts/themes.sh set mi-tema`. Aparece solo en el selector.

Cada tema define su parte visual en `waybar/style.css`, `rofi/config.rasi`, `mako/config`,
`kitty/kitty.conf`, `fish/conf.d/totsso-theme.fish`, `wlogout/style.css`, `sway/theme.conf` y
`hypr/theme.lua`, y su paleta
en `waybar/colors.css`, `rofi/colors.rasi`, `kitty/colors.conf`, `mako/colors.conf`,
`wlogout/colors.css`, `gtk-3.0/gtk.css`, `gtk-4.0/gtk.css` y, según el compositor,
`sway/colors.conf` o `hypr/colors.lua`. `wallpaper` es el nombre del archivo dentro de
`~/Pictures`.

---

## Atajos

`SUPER` es la tecla Windows/⌘.

| Atajo | Acción |
| :--- | :--- |
| `SUPER + Q` | Terminal |
| `SUPER + D` | Lanzador (apps / portapapeles / temas; `←` `→` cambia de pestaña) |
| `SUPER + C` | Cerrar ventana |
| `SUPER + M` | Play / pausa |
| `SUPER + L` | Bloquear pantalla |
| `SUPER + SHIFT + E` | Menú de apagado (también `SUPER + SHIFT + X`) |
| `SUPER + 1...0` | Ir al workspace |
| `SUPER + SHIFT + 1...0` | Mover ventana al workspace |
| `SUPER + SHIFT + ←/→/↑/↓` | Mover ventana al lado (Sway) |
| `SUPER + Print` | Captura de región al portapapeles |

Las teclas de volumen, brillo y reproducción del teclado también están asignadas.
En Hyprland, además, `SUPER` + arrastrar mueve o redimensiona ventanas y la rueda cambia
de workspace.


## Apps opcionales

Al final puedes elegir apps del AUR o saltarte el paso. Se instalan con el helper
disponible: `trizen`, `yay` o `paru` (si no hay ninguno, el instalador ofrece poner `trizen`).

| Categoría | Opciones |
| :--- | :--- |
| Navegador | **brave-bin** (recomendado), ungoogled-chromium, zen-browser-bin, ladybird (alpha, Flatpak) |
| Discord | **serein-bin** (recomendado), legcord-bin, dissent-bin |
| Música | **simpmusic-bin** (recomendado), limusic-bin |
| Ofimática | **onlyoffice-bin** (recomendado), openoffice-bin |
| Editor | **vscodium-bin** (recomendado), lapce-git |

Con `-y` se instalan las opciones recomendadas.

---

## Solución de problemas

| Síntoma | Qué revisar |
| :--- | :--- |
| **Barra roja de sway con "errors in your config file"** | La sintaxis del compositor cambió entre versiones. Mira la línea que indica y valida con `sway --validate -c ~/.config/sway/config`. Si vienes de una versión vieja del repo, actualiza con `git pull && ./install.sh`. |
| **El wallpaper se ve negro tras recargar sway** | Hay un `swaybg` de la config encima del de `wallpaper.sh`. Comprueba con `pgrep -a swaybg` y vuelve a aplicar el tema o ejecuta `~/.config/rofi/wallpaper.sh restore`. No configures `output ... bg` en `sway/config`. |
| **No se ven iconos en la barra** | Faltan las fuentes: `ttf-jetbrains-mono-nerd` y `otf-font-awesome`. Reinstálalas o vuelve a ejecutar el instalador. |
| **Al cambiar de tema no cambia el wallpaper** | El tema declara su fondo en `meta.conf` (`wallpaper=`). Comprueba que el archivo existe en `~/Pictures` y que el nombre coincide. |
| **NVIDIA no arranca o va mal** | El instalador solo avisa, no instala el driver. Necesitas `nvidia-utils` y `nvidia_drm.modeset=1` en la línea de comandos del kernel. |
| **La sesión no abre en Artix** | Revisa `elogind` y `dbus`: `sudo rc-service elogind status`, `sudo rc-service dbus status` y `loginctl seat-status seat0`. |
| **Compartir pantalla no muestra el selector de región** | El portal `xdg-desktop-portal-wlr` no incluye selector. En Hyprland usa `xdg-desktop-portal-hyprland`; en Sway, el portal GTK. |
| **El audio no funciona** | Comprueba PipeWire: `systemctl --user status pipewire wireplumber` o, en OpenRC, los servicios de usuario `pipewire`, `pipewire-pulse` y `wireplumber`. |
| **El instalador falla en un paquete** | Revisa la línea exacta en `install.log`; el instalador reintenta paquete por paquete e indica cuál no existe. |

---

## Actualizar, respaldos y desinstalar

### Actualizar

```bash
cd Totsso-Dotfiles
git pull
./install.sh
```

El instalador guarda tu configuración actual antes de sobrescribirla.

### Respaldos

Antes de reemplazar una configuración, se guarda en `backup/<fecha-hora>/<app>/`.
Al iniciar se podan y se mantienen los **5 respaldos más recientes** (más el de la
ejecución actual), y cada ejecución tiene el suyo.

```bash
ls backup/
cp -a backup/20261202-181200/waybar/. ~/.config/waybar/   # restaurar solo Waybar
```

Todo el proceso queda en `install.log`, con la línea exacta del error si algo falla.

### Desinstalar

No hay un desinstalador automático. Para quitar solo las configuraciones desplegadas
(te quedarás con los paquetes instalados y sin configurar):

```bash
rm -rf ~/.config/{sway,hypr,waybar,rofi,kitty,mako,wlogout,totsso}
```

Esto **no** elimina paquetes ni servicios. Si el instalador añadió el autostart de sesión
en `~/.bash_profile` o `~/.profile`, borra el bloque delimitado por
`# >>> totsso session >>>` y `# <<< totsso session <<<`. Si quieres volver atrás, restaura
tu respaldo antes de borrar nada.

---

## Personalización

- **Layout de teclado:** `latam` por defecto. Cámbialo en el bloque `input "type:keyboard"`
  de `~/.config/sway/config` o en `input.kb_layout` de `~/.config/hypr/hyprland.lua`.
- **Modificador:** `$mod` en Sway y `mainMod` en Hyprland (por defecto `Mod4`/`SUPER`).
- **Terminal:** `$term` en Sway y `terminal` en Hyprland (por defecto `kitty`).
- **Gaps, bordes y sombras:** `~/.config/sway/theme.conf` o `~/.config/hypr/theme.lua` del tema activo.
- **Colores y wallpaper:** viven en cada tema, en `~/.config/totsso/themes/<tema>/`.
  Edita allí `waybar/colors.css`, `rofi/colors.rasi` o los colores
  del prompt en `fish/conf.d/totsso-theme.fish` (el prompt en sí está en
  `fish/functions/fish_prompt.fish`), o cambia `wallpaper=` en `meta.conf`, y
  vuelve a aplicar el tema.
- **Temas:** crea una carpeta en `~/.config/totsso/themes/` como se explica en [Temas](#temas).

---

## Qué comprueba el instalador

<details>
<summary>Antes de escribir nada revisa el equipo y avisa de lo que falta (clic para expandir)</summary>

- Que no se ejecute como root y que exista `sudo`.
- Distribución (familia Arch) y sistema de inicio (systemd u OpenRC).
- Sesión y asientos: `loginctl`, `XDG_RUNTIME_DIR`, `elogind` y `pam_elogind` en Artix.
- Gráficos: nodo DRM, `mesa` y el driver Vulkan/VA-API según la GPU; en NVIDIA revisa
  `nvidia_drm.modeset=1` y avisa en lugar de instalar el módulo.
- Portal (`xdg-desktop-portal-hyprland` o `-wlr`) y un agente de polkit disponible.
- Internet, espacio libre y bloqueo de `pacman`.
- Configuraciones existentes en `~/.config`, con respaldo opcional en `backup/<fecha>/`.

Si la instalación en lote falla, reintenta paquete por paquete e informa cuál no existe.
Al terminar muestra un resumen con compositor, init, tema, portal, polkit y notas pendientes.

</details>

---

## Estructura

```text
Totsso-Dotfiles/
├── install.sh             # instalador
├── scripts/               # lógica del instalador (detección, checks, paquetes, despliegue)
├── sway/                  # sesión Sway (config)
├── hypr/                  # Hyprland (hyprland.lua, hyprpaper.conf, player.sh)
├── fish/                  # config.fish y prompt temático
├── totsso/                # ~/.config/totsso
│   ├── common.sh          # utilidades compartidas
│   ├── scripts/           # themes.sh, sesión, bloqueo, apagado
│   └── themes/            # modern/, retrowave/ y aurora/
├── waybar/                # scripts de la barra (cava, red, temperatura, DND)
├── rofi/                  # lanzador, portapapeles y wallpapers
├── wlogout/               # menú de apagado
├── Screenshots/           # capturas para el README
├── wallpapers/            # 6 fondos incluidos
└── LICENSE
```

Todo se despliega en `~/.config`. Los archivos `config.template` de Waybar se renderizan al
aplicar el tema. Las paletas y los wallpapers están versionados dentro de cada tema.

---

## Créditos y licencia

Este proyecto es GPL-3.0 (ver [LICENSE](LICENSE)). Se apoya en software de otros:
Sway, Hyprland, Waybar, Rofi, Mako, Kitty, Fish, wlogout, hyprlock, cliphist,
Cava, Grim/Slurp, Nautilus, nwg-look, JetBrainsMono Nerd Font y Font Awesome.

Desarrollado y probado principalmente en Arch Linux y Artix Linux con Hyprland o Sway. Hyprland
y Artix/OpenRC reciben el mismo despliegue desde el instalador.

---

<div align="center">
  <i>No es el mejor dotfile del mundo pero espero que te guste :)</i>
</div>
