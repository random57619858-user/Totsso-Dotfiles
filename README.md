<div align="center">

# Totsso-Dotfiles (v4)

Mi configuración de escritorio para **Arch Linux** y **Artix Linux** con **Sway**, **Hyprland** o **Niri**.
La idea es simple: un mismo entorno (barra, lanzador, notificaciones, terminal, atajos) para tres compositores, con cuatro estilos visuales que no te taladran los ojos a las 3 de la mañana: **Modern**, **Retrowave**, **Aurora** y **Winter**.

![Plataformas](https://img.shields.io/badge/plataformas-Arch%20%7C%20Artix-1793D1?style=flat)
![Compositor](https://img.shields.io/badge/compositor-Sway%20%7C%20Hyprland%20%7C%20Niri-4C8BF5?style=flat)
![Licencia](https://img.shields.io/badge/licencia-GPL--3.0-2E7D32?style=flat)
![Version](https://img.shields.io/badge/version-v4-blue?style=flat)

</div>


---

## Novedades

Esta es la v4. Añade Niri como tercer compositor, el tema Winter y un Fastfetch propio por tema, además de los arreglos que me estaban volviendo loco en la v3:

- **Niri:** tercer compositor soportado, con los mismos temas, barra, lanzador, notificaciones, wallpapers y atajos. Usa columnas desplazables y workspaces dinámicos.
- **Fastfetch por tema:** el resumen del sistema al abrir la terminal sale con secciones, barras de uso y la paleta del tema activo, sin configurar nada a mano.
- **Lanzador sólido:** el lanzador usa paneles opacos en todos los temas, sin transparencias ni blur detrás.
- **Tema Winter:** cuarto estilo, de paleta fría: azul pizarra, hielo y nieve. Barra con degradado, chip activo con degradado hielo→azul, sombras suaves y blur frío; incluye `winter.mp4`, `temple.mp4`, `aper.png` y `wint.jpg` como fondos.
- **Blur cálido en Hyprland:** un blur sutil con más saturación y brillo, ajustable por tema desde `theme.lua`.
- **Fondos Animados:** Ahora puedes poner vídeos o gifs de fondo (`.mp4`, `.gif`, `.webm`) usando `mpvpaper`. Si estás en Arch, sale del repo. Si estás en Artix, se compila desde el AUR porque no queda de otra.
- **Galería de Wallpapers en Rofi:** Un apartado visual en el lanzador para ver miniaturas de tus fondos, saber cuál tienes puesto y cambiar de estilo con un clic.
- **Script de Desinstalación:** Añadido `uninstall.sh`. Es bastante rudimentario, así que no esperes magia: borra las configs que puse y, si tienes algo guardado en la carpeta `backup/`, te lo devuelve.
- **Arreglos:** Evitamos que se quede la pantalla en negro si el fondo desaparece de la nada, y ajustamos un par de cosas de los temas en Sway.

---

## Índice

- [Capturas](#capturas)
- [Qué incluye](#qué-incluye)
- [Requisitos](#requisitos)
- [Instalación](#instalación)
- [Primer inicio](#primer-inicio)
- [Sway, Hyprland o Niri](#sway-hyprland-o-niri)
- [Temas](#temas)
- [Wallpapers y Fondos Animados](#wallpapers-y-fondos-animados)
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

**Modern**
<br>
<a href="Screenshots/modern-theme.png"><img src="Screenshots/modern-theme.png" alt="Tema Modern" width="900"></a>

<br><br>

**Retrowave**
<br>
<a href="Screenshots/retrowave-theme.png"><img src="Screenshots/retrowave-theme.png" alt="Tema Retrowave" width="900"></a>

<br><br>

**Aurora**
<br>
<a href="Screenshots/aurora-theme.png"><img src="Screenshots/aurora-theme.png" alt="Tema Aurora" width="900"></a>

<br><br>

**Winter**
<br>
<a href="Screenshots/winter-theme.png"><img src="Screenshots/winter-theme.png" alt="Tema Winter" width="900"></a>

</div>

---

## Qué incluye

Si estás cansado de configurar todo a mano, esto trae lo que necesitas para empezar a trabajar rápido:

- **Compositor:** Sway (si quieres ir ligerito), Hyprland (si te gustan las animaciones y el blur) o Niri (si prefieres columnas desplazables y workspaces dinámicos).
- **Barra (Waybar):** workspaces, Cava, reproductor, reloj, consumo de RAM/CPU, temperatura, volumen, red, batería y un botón para activar el No Molestar.
- **Lanzador (Rofi):** con pestañas (apps, portapapeles, temas y la nueva galería de fondos). Cambias con `←` y `→`. Panel opaco y una fila por resultado, con el acento en la pestaña activa.
- **Notificaciones (Mako):** bonitas y con modo No Molestar.
- **Terminal y Shell:** Kitty + Fish, con un prompt que te muestra la carpeta, la rama de Git y los colores del tema, y Fastfetch con el resumen del sistema en la paleta activa.
- **Utilidades:** Nautilus para los archivos, nwg-look para los ajustes visuales, cliphist para el portapapeles, grim/slurp para capturas, hyprlock para bloquear y wlogout para apagar.
- **Colores y wallpapers:** cada tema trae su propia paleta (sacada del fondo) y soporte para fondos animados.
- **Extras:** Si quieres, instalas CUPS/Avahi para impresoras, Flatpak con Flathub y hasta GDM como pantalla de inicio.

---

## Requisitos

- Arch Linux (o derivados: EndeavourOS, CachyOS, Manjaro, Garuda) o Artix Linux con OpenRC.
- `pacman` y un init soportado: **systemd** u **OpenRC**.
- Internet y acceso a `sudo`.
- GPU con soporte Wayland y Mesa (y Vulkan si vas a usar Hyprland o Niri).
- **Ojo:** No ejecutes el instalador como root.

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
| `-y`, `--yes` | Modo desatendido: no pregunta nada y elige lo recomendado |
| `--sway` | Instala Sway |
| `--hyprland` | Instala Hyprland |
| `--niri` | Instala Niri |
| `--theme <nombre>` | Elige el tema inicial: `modern`, `retrowave` o `aurora` |
| `-h`, `--help` | Muestra la ayuda |

Ejemplo:

```bash
./install.sh --yes --sway --theme retrowave
./install.sh --yes --niri --theme aurora
```

Si no le pasas `--sway`, `--hyprland` ni `--niri`, el script detecta tu sistema y te sugiere el que mejor encaja (OpenRC → Sway, systemd → Hyprland). Niri se puede instalar con cualquiera de los dos init.

Durante el proceso se actualiza el sistema, se instalan paquetes, PipeWire, fuentes y se aplica el tema que elijas. Todo queda apuntado en `install.log` por si algo falla.

---

## Primer inicio

Cuando termine, o reinicias o cierras la sesión:

- **systemd:** te preguntará si quieres GDM como pantalla de inicio. Si dices que no, tendrás que arrancar a mano.
- **OpenRC:** te preguntará si quieres que arranque solo en `tty1`. Si dices que no, a mano.

```bash
# Arranque manual desde la tty
dbus-run-session sway
dbus-run-session Hyprland
dbus-run-session niri
# En systemd también puedes usar el wrapper oficial:
niri-session
```

*Tip: `dbus-run-session` es importante. Sin él, no hay notificaciones ni portales.*

---

## Sway, Hyprland o Niri

Comparten toda la parte visual. Solo cambia el gestor de ventanas.

| | Sway | Hyprland | Niri |
| :--- | :--- | :--- | :--- |
| Encaja mejor con | Artix / OpenRC | Arch / systemd | Cualquiera de los dos |
| Estilo | Minimalista, tiling clásico | Animaciones y blur cálido | Columnas desplazables, workspaces dinámicos |
| Fondos estáticos | `swaybg` | `hyprpaper` | `swaybg` |
| Fondos animados | `mpvpaper` | `mpvpaper` | `mpvpaper` |
| Bloqueo | `hyprlock` | `hyprlock` | `hyprlock` |
| Configuración | `sway/config` | `hypr/hyprland.lua` | `niri/config.kdl` |

Puedes tener los tres instalados. Si vuelves a ejecutar el instalador y eliges otro, se añade sin borrar los anteriores. Lo único es que el autostart de `tty1` apuntará al último que instalaste.

En Niri, `config.kdl` se genera al aplicar el tema: `config.base.kdl` (atajos, entrada, sesión) + `theme.kdl` (gaps, bordes, radios y colores del tema). Niri recarga la configuración automáticamente al guardar; `SUPER + R` fuerza la recarga.

Las ventanas abren a ancho completo con los gaps del tema, así no hay que estirarlas al abrirlas. Para poner dos o más columnas lado a lado, `SUPER + SHIFT + R` cicla el ancho entre 1/3, 1/2, 2/3 y completo. `SUPER + SHIFT + M` maximiza o restaura la ventana.

---

## Temas

Un tema no solo cambia los colores; cambia la forma de la barra, el lanzador, las notificaciones y las ventanas. Cada paleta está sacada del fondo que trae, así que todo tiene sentido.

### Usar un tema

Desde el lanzador, en la pestaña de temas, o con el script:

```bash
~/.config/totsso/scripts/themes.sh list      # ver temas
~/.config/totsso/scripts/themes.sh current   # ver el activo
~/.config/totsso/scripts/themes.sh set retrowave
~/.config/totsso/scripts/themes.sh next      # siguiente tema
```

### Crear un tema

```bash
cp -r ~/.config/totsso/themes/modern ~/.config/totsso/themes/mi-tema
```

Editas lo que quieras dentro de la carpeta y ajustas el `meta.conf`:

```ini
name=Mi Tema
description=Mi nuevo tema
icon=󰏘
wallpaper=rainy.png
wallpapers=rainy.png,loop.mp4
```

Después: `~/.config/totsso/scripts/themes.sh set mi-tema`. Y ya aparecerá en el selector.

Cada tema puede incluir `niri/theme.kdl` (gaps, radios, colores del compositor), `fastfetch/config.jsonc`
(logo, colores y módulos del resumen del sistema), y `hypr/hyprlock.conf` y `hypr/hyprlock-colors.conf` (colores del bloqueo), además de los archivos de Waybar, Rofi,
Kitty, Mako, GTK, Fish, Hyprland y Sway que ya traía. `themes.sh` copia solo lo que
corresponde a los compositores instalados y limpia lo que sobre.

---

## Wallpapers y Fondos Animados

El sistema ahora soporta dos formas de elegir fondos. Cada tema declara su fondo por defecto y una lista de fondos compatibles en su archivo `meta.conf`.

### El menú visual de Wallpapers
Puedes abrir el lanzador (`SUPER + D`), moverte con las flechas hasta el apartado `󰸉` (Wallpapers) y verás una galería con miniaturas (thumbnails) de todos los fondos disponibles para ese tema. El que tienes activo aparece con un `✓`. Al seleccionar uno, el fondo cambia al instante.

### Añadir nuevos fondos
Para añadir un fondo nuevo a un tema, debes seguir estos pasos:

1. Copia tu imagen (`.png`, `.jpg`) o vídeo (`.mp4`, `.webm`, `.gif`) a tu carpeta `~/Pictures`.
2. Abre el archivo `~/.config/totsso/themes/<nombre-del-tema>/meta.conf`.
3. Añade el nombre del archivo a la línea `wallpapers=`. Por ejemplo:
   ```ini
   wallpaper=Kita.png
   wallpapers=Kita.png,aventure.mp4,city.jpg,car.mp4
   ```
4. Vuelve a abrir el menú de wallpapers en Rofi y aparecerá automáticamente.

### Fondos animados
Para los fondos animados, el sistema usa `mpvpaper`. En Arch Linux se instala directo desde los repositorios oficiales. En Artix Linux, el instalador lo detecta y lo compila automáticamente desde el AUR usando `trizen`. 

### Cambiar el fondo por defecto de un tema
Si quieres que un tema siempre arranque con un fondo en específico, edita la línea `wallpaper=` en su `meta.conf`. Por ejemplo, para que Modern siempre inicie con el vídeo:
```ini
wallpaper=aventure.mp4
```

---

## Atajos

`SUPER` es la tecla Windows/⌘.

| Atajo | Acción |
| :--- | :--- |
| `SUPER + Q` | Terminal |
| `SUPER + D` | Lanzador (apps / portapapeles / temas / wallpapers; `←` `→` cambia de pestaña) |
| `SUPER + W` | Galería de wallpapers |
| `SUPER + T` | Selector de temas |
| `SUPER + A` | Portapapeles |
| `SUPER + C` | Cerrar ventana |
| `SUPER + M` | Play / pausa |
| `SUPER + SHIFT + M` | Maximizar / restaurar la ventana (Niri) |
| `SUPER + L` | Bloquear pantalla |
| `SUPER + SHIFT + E` | Menú de apagado (también `SUPER + SHIFT + X`) |
| `SUPER + 1...0` | Ir al workspace |
| `SUPER + SHIFT + 1...0` | Mover ventana al workspace |
| `SUPER + SHIFT + ←/→/↑/↓` | Mover ventana al lado (Sway / Hyprland / Niri) |
| `SUPER + Print` | Captura al portapapeles (en Niri usa la UI nativa, que también guarda en `~/Pictures/Screenshots`) |

Las teclas de volumen, brillo y reproducción del teclado también están asignadas.
En Hyprland, además, `SUPER` + arrastrar mueve o redimensiona ventanas y la rueda cambia
de workspace. En Niri, `SUPER` + rueda cambia de workspace y `SUPER + SHIFT + R` cicla
el ancho de la columna.

---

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
| **El fondo animado no se mueve o se ve negro** | Asegúrate de tener `mpvpaper` instalado (`sudo pacman -S mpvpaper`). También comprueba que el archivo exista en `~/Pictures` y que sea un formato soportado. Ejecuta `~/.config/rofi/wallpaper.sh restore` para forzar la recarga. |
| **No se ven iconos en la barra** | Faltan las fuentes: `ttf-jetbrains-mono-nerd` y `otf-font-awesome`. Reinstálalas o vuelve a ejecutar el instalador. |
| **Al cambiar de tema no cambia el wallpaper** | El tema declara su fondo en `meta.conf` (`wallpaper=`). Comprueba que el archivo existe en `~/Pictures` y que el nombre coincide. |
| **NVIDIA no arranca o va mal** | El instalador solo avisa, no instala el driver. Necesitas `nvidia-utils` y `nvidia_drm.modeset=1` en la línea de comandos del kernel. |
| **La sesión no abre en Artix** | Revisa `elogind` y `dbus`: `sudo rc-service elogind status`, `sudo rc-service dbus status` y `loginctl seat-status seat0`. |
| **Compartir pantalla no muestra el selector de región** | El portal `xdg-desktop-portal-wlr` no incluye selector. En Hyprland usa `xdg-desktop-portal-hyprland`; en Sway, el portal GTK; en Niri, `xdg-desktop-portal-gnome`. |
| **Niri no arranca una app X11** | Niri usa `xwayland-satellite` para XWayland. Comprueba que está instalado (`pacman -Q xwayland-satellite`) y reinicia la sesión. |
| **Niri avisa de un error en `config.kdl`** | Valida con `niri validate -c ~/.config/niri/config.kdl`. Recuerda que `config.kdl` se regenera al aplicar el tema: edita `config.base.kdl` o el `theme.kdl` del tema, no el generado. |
| **El blur de Niri no aparece** | El blur global de Niri necesita `niri >= 26.04`. Comprueba `niri --version`; el resto del tema funciona igual sin blur. |
| **El módulo de música no muestra nada** | Waybar usa `playerctl` contra el bus de sesión. Que haya un reproductor MPRIS activo (`playerctl -l`; para mpv instala `mpv-mpris`) y que la sesión de Niri no arranque con `dbus-launch`: el instalador cambia el `Exec` y lo deja en `dbus-run-session -- niri --session`. Si ya habías entrado, revisa `echo $DBUS_SESSION_BUS_ADDRESS` y que el socket exista. |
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

El repositorio incluye un script de desinstalación básico (`uninstall.sh`). Para ejecutarlo:

```bash
cd Totsso-Dotfiles
./uninstall.sh
```

El script es rudimentario: se encarga de borrar los archivos de configuración que instaló el dotfile y, si encuentra una carpeta en `backup/`, restaura la configuración más reciente que tengas guardada. También limpia las líneas de autostart que el instalador pudo haber añadido a tu perfil de shell.

---

## Personalización

- **Layout de teclado:** `latam` por defecto. Cámbialo en el bloque `input "type:keyboard"`
  de `~/.config/sway/config`, en `input.kb_layout` de `~/.config/hypr/hyprland.lua`
  o en `input { keyboard { xkb { layout ... } } }` de `~/.config/niri/config.base.kdl`.
- **Modificador:** `$mod` en Sway, `mainMod` en Hyprland y `Mod` en Niri (por defecto `Mod4`/`SUPER`).
- **Terminal:** `$term` en Sway, `terminal` en Hyprland y `spawn "kitty"` en Niri (por defecto `kitty`).
- **Gaps, bordes y sombras:** `~/.config/sway/theme.conf`, `~/.config/hypr/theme.lua`
  o `~/.config/niri/theme.kdl` del tema activo.
- **Fastfetch:** `~/.config/fastfetch/config.jsonc` (lo escribe el tema). Ahí puedes cambiar el logo,
  los módulos o los colores: `keyColor` para las etiquetas, `outputColor` para los valores y `logo.color`
  para el logo.
- **Blur de Hyprland:** en `~/.config/hypr/theme.lua` puedes ajustar `blur_vibrancy`,
  `blur_contrast`, `blur_brightness` y `blur_noise`. El valor cálido por defecto está en
  `hypr/hyprland.lua`.
- **Colores y wallpaper:** viven en cada tema, en `~/.config/totsso/themes/<tema>/`.
  Edita allí `waybar/colors.css`, `rofi/colors.rasi` o los colores
  del prompt en `fish/conf.d/totsso-theme.fish` (el prompt en sí está en
  `fish/functions/fish_prompt.fish`), o cambia `wallpaper=` y `wallpapers=` en `meta.conf`, y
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
- Portal (`xdg-desktop-portal-hyprland`, `-wlr` o `-gnome` según el compositor) y un agente de polkit disponible.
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
├── uninstall.sh           # script de desinstalación
├── scripts/               # lógica del instalador (detección, checks, paquetes, despliegue)
├── sway/                  # sesión Sway (config)
├── hypr/                  # Hyprland (hyprland.lua, hyprpaper.conf, player.sh)
├── niri/                  # Niri (config.kdl base; los temas añaden theme.kdl)
├── fish/                  # config.fish y prompt temático
├── totsso/                # ~/.config/totsso
│   ├── common.sh          # utilidades compartidas
│   ├── scripts/           # themes.sh, sesión, bloqueo, apagado
│   └── themes/            # modern/, retrowave/, aurora/ y winter/ (waybar, rofi, kitty, fastfetch…)
├── waybar/                # scripts de la barra (cava, red, temperatura, DND)
├── rofi/                  # lanzador, portapapeles y wallpapers (wallpapers.sh)
├── wlogout/               # menú de apagado
├── Screenshots/           # capturas para el README
├── wallpapers/            # 16 wallpapers incluidos
└── LICENSE
```

Todo se despliega en `~/.config`. Los archivos `config.template` de Waybar se renderizan al
aplicar el tema y `niri/config.kdl` se genera a partir de `config.base.kdl` + `theme.kdl`.
Las paletas y los wallpapers están versionados dentro de cada tema. `themes.sh` guarda la
lista de archivos que gestiona en `~/.config/totsso/theme-files` y elimina los que sobran
al cambiar de tema.

---

## Créditos y licencia

Este proyecto es GPL-3.0 (ver [LICENSE](LICENSE)). Se apoya en software de otros:
Sway, Hyprland, Niri, Waybar, Rofi, Mako, Kitty, Fish, wlogout, hyprlock,
cliphist, mpvpaper, Cava, Grim/Slurp, xwayland-satellite, Nautilus, nwg-look,
JetBrainsMono Nerd Font y Font Awesome.

Desarrollado y probado principalmente en Arch Linux y Artix Linux con Hyprland, Sway o Niri.
Los tres compositores reciben el mismo despliegue desde el instalador.

---

<div align="center">
  <i>No es el mejor dotfile del mundo pero espero que te guste :)</i>
</div>
