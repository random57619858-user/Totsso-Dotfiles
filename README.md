<div align="center">

# Totsso-Dotfiles

Configuración de escritorio para **Arch Linux** y **Artix Linux** con **Sway** o **Hyprland**.
Un mismo entorno (barra, lanzador, notificaciones, terminal, atajos) sobre dos compositores,
con paleta generada desde el wallpaper y cinco estilos visuales: **Modern**, **Square**, **Classic**, **Origins (recreado)** e **Island**.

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
- [Wallpapers y colores](#wallpapers-y-colores)
- [Apps opcionales](#apps-opcionales)
- [Solución de problemas](#solución-de-problemas)
- [Actualizar, respaldos y desinstalar](#actualizar-respaldos-y-desinstalar)
- [Personalización](#personalización)
- [Qué comprueba el instalador](#qué-comprueba-el-instalador)
- [Estructura](#estructura)
- [Créditos y licencia](#créditos-y-licencia)

---

## Capturas

La barra y el lanzador concentran la mayor parte del proyecto, así que las capturas se centran en ellos.

<div align="center">

**Square**

<img src="Screenshots/waybar-square.jpeg" alt="Barra del tema Square" width="900">

**Modern**

<img src="Screenshots/waybar-modern.jpeg" alt="Barra del tema Modern" width="900">

**Classic**

<img src="Screenshots/waybar-classic.jpeg" alt="Barra del tema Classic" width="900">

**Origins**

<img src="Screenshots/waybar-origins.jpeg" alt="Barra del tema Origins" width="900">

**Island**

<img src="Screenshots/waybar-island.jpeg" alt="Barra del tema Island en reposo y expandida" width="900">

<p><sub>Arriba en reposo; abajo al pasar el ratón por el reloj.</sub></p>

</div>

| Square | Modern | Classic |
| :---: | :---: | :---: |
| <img src="Screenshots/rofi-square.jpeg" alt="Lanzador Square" width="330"> | <img src="Screenshots/rofi-modern.jpeg" alt="Lanzador Modern" width="330"> | <img src="Screenshots/rofi-classic.jpeg" alt="Lanzador Classic" width="330"> |

<div align="center">

**Origins**

<img src="Screenshots/rofi-origins.jpeg" alt="Lanzador Origins" width="330">

**Island**

<img src="Screenshots/rofi-island.jpeg" alt="Lanzador Island" width="330">

</div>

---

## Qué incluye

- **Compositor:** Sway (ligero) o Hyprland (animaciones y desenfoque), a elegir al instalar.
- **Barra (Waybar):** workspaces, Cava, MPRIS, reloj con calendario, CPU/RAM/temperatura,
  volumen, red con SSID, batería, modo No Molestar y apagado.
- **Lanzador (Rofi):** apps, wallpapers con miniaturas, portapapeles y selector de tema
  en pestañas (`←` `→` cambia de pestaña).
- **Notificaciones (Mako)** con modo No Molestar desde la barra.
- **Kitty** y **Fish** configurados, **Nautilus**, **nwg-look** y **fastfetch**.
- **cliphist** para el historial del portapapeles, **grim/slurp** para capturas,
  **hyprlock** para bloquear y **wlogout** (o un menú Rofi) para apagar.
- **Portales** (`xdg-desktop-portal` + backend del compositor) y **polkit** configurados
  por el instalador.
- **Fuentes:** JetBrainsMono Nerd Font para texto y números, y Font Awesome para los
  iconos de la barra; el instalador las añade siempre, en todos los temas.
- **Colores dinámicos (Matugen):** la paleta se extrae del fondo de pantalla y se aplica a
  barra, terminal, lanzador, notificaciones y apps GTK.
- **Wallpapers incluidos:** se copian a `~/Pictures` y se aplica uno por defecto.
- **Extras opcionales:** soporte de impresoras (CUPS/Avahi), Flatpak con Flathub y GDM
  como pantalla de inicio de sesión.

---

## Requisitos

- Arch Linux (o derivada: EndeavourOS, CachyOS, Manjaro, Garuda) o Artix Linux con OpenRC.
- `pacman` y un init soportado: **systemd** u **OpenRC**.
- Conexión a internet y acceso a `sudo`.
- GPU con soporte Wayland y Mesa (VA-API para decodificación). Hyprland necesita además Vulkan.
- Al menos **4 GiB libres** en `/`: Matugen se compila con Cargo y el proceso pesa.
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
| `--theme <nombre>` | Tema inicial: `modern` (por defecto), `square`, `classic`, `origins` o `island` |
| `-h`, `--help` | Muestra la ayuda |

Ejemplo:

```bash
./install.sh --yes --sway --theme square
```

Sin `--sway` ni `--hyprland`, el instalador pregunta y sugiere el compositor que encaja
con el init detectado (OpenRC → Sway, systemd → Hyprland).

Durante la instalación se actualiza el sistema, se instalan paquetes, PipeWire, fuentes,
Matugen, el portal y el agente de polkit; después se despliegan las configuraciones, se
copian los wallpapers y se genera la primera paleta. Todo queda en `install.log`.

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

- El wallpaper **Kita.png** aplicado y la paleta generada con Matugen.
- El tema que hayas elegido (o **Modern** por defecto).
- Los atajos y el layout de teclado **latam** (cámbialo en [Personalización](#personalización)).
- La barra y el lanzador listos; desde el lanzador puedes cambiar wallpaper y tema.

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

Un tema cambia la forma de la barra, el lanzador, las notificaciones y las ventanas.
Los colores no forman parte del tema: siempre vienen del wallpaper.

| Tema | Estilo |
| :--- | :--- |
| **Modern** | Esquinas redondeadas, módulos tipo píldora, animaciones y blur. |
| **Square** | Todo recto, barra sólida de una pieza y sin adornos. |
| **Classic** | Barra de tareas abajo, al estilo de Windows. |
| **Origins** | Barra plana a todo lo ancho, bloques de color y cero adornos: el primero diseño del waybar del dotfile, recreado y por eso el nombre. |
| **Island** | Solo una cápsula con el reloj y lo que esté sonando; al pasar el ratón se despliegan CPU/RAM, temperatura, batería, volumen, notificaciones y apagado. |

> En **Island** la barra reserva la franja superior (alto + margen) y las ventanas maximizadas empiezan debajo; la cápsula queda centrada y flota dentro de esa franja.

### Usar un tema

Desde el lanzador, en la pestaña de temas, o con el script:

```bash
~/.config/totsso/scripts/themes.sh list      # temas disponibles
~/.config/totsso/scripts/themes.sh current   # tema activo
~/.config/totsso/scripts/themes.sh set square
~/.config/totsso/scripts/themes.sh next      # siguiente tema
```

`set` acepta `--no-reload` como segundo argumento para no recargar clientes.

### Crear un tema

```bash
cp -r ~/.config/totsso/themes/modern ~/.config/totsso/themes/mi-tema
```

Edita lo que quieras dentro de la carpeta y ajusta `meta.conf`:

```ini
name=Mi Tema
description=Lo que sea
icon=󰏘
```

Después: `~/.config/totsso/scripts/themes.sh set mi-tema`. Aparece solo en el selector.

Cada tema define su parte visual en `waybar/style.css`, `rofi/config.rasi`, `mako/config`,
`kitty/kitty.conf`, `wlogout/style.css`, `sway/theme.conf` y `hypr/theme.lua`.

---

## Atajos

`SUPER` es la tecla Windows/⌘.

| Atajo | Acción |
| :--- | :--- |
| `SUPER + Q` | Terminal |
| `SUPER + D` | Lanzador (apps / wallpapers / portapapeles / temas; `←` `→` cambia de pestaña) |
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

---

## Wallpapers y colores

El repo incluye siete fondos: `arch.png`, `artix.png`, `astronaut.jpg`, `in universe.jpg`,
`Kita.png`, `monocromac.jpg` y `rainy.png`. El instalador los copia a `~/Pictures` (o a tu
carpeta de imágenes de XDG) y aplica **Kita.png** por defecto.

El selector del lanzador muestra miniaturas y, al elegir uno:

1. Lo aplica con `swaybg` (Sway) o `hyprpaper` (Hyprland).
2. Guarda la elección en `~/.cache/current_wallpaper` y la restaura al iniciar sesión.
3. Ejecuta Matugen para extraer la paleta y regenerar los colores de Waybar, Kitty, Rofi,
   Mako, wlogout y GTK. Detecta si el fondo es claro u oscuro y ajusta el modo del tema.

También puedes hacerlo desde la terminal:

```bash
~/.config/rofi/wallpaper.sh set ~/Pictures/rainy.png
~/.config/rofi/wallpaper.sh restore
```

En Sway el fondo lo gestiona `wallpaper.sh` con `swaybg`, no la config del compositor.
No añadas un `output ... bg` en `sway/config`: crearías un segundo fondo encima del
wallpaper (ver [Solución de problemas](#solución-de-problemas)).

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
| **El wallpaper se ve negro tras recargar sway** | Hay un `swaybg` de la config encima del de `wallpaper.sh`. Comprueba con `pgrep -a swaybg` y vuelve a aplicar el fondo desde el lanzador o con `~/.config/rofi/wallpaper.sh restore`. No configures `output ... bg` en `sway/config`. |
| **No se ven iconos en la barra** | Faltan las fuentes: `ttf-jetbrains-mono-nerd` y `otf-font-awesome`. Reinstálalas o vuelve a ejecutar el instalador. |
| **Los colores no cambian al elegir wallpaper** | Matugen no está disponible o falló al compilarse. Comprueba `~/.cargo/bin/matugen` y `install.log`; se instala con `cargo install matugen --locked` y necesita Rust y espacio libre. |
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

No hay un desinstalador automático. Para quitar solo las configuraciones desplegadas (aunque no recomiendo si no quieres quedarte con cosas sin configurar):

```bash
rm -rf ~/.config/{sway,hypr,waybar,rofi,kitty,mako,wlogout,totsso,matugen,fastfetch}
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
- **Colores:** no se editan a mano. Matugen regenera `~/.config/*/colors.*` al cambiar el
  wallpaper; si quieres tocar la plantilla, está en `~/.config/matugen/templates/`.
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
├── totsso/                # ~/.config/totsso
│   ├── common.sh          # utilidades compartidas
│   ├── scripts/           # themes.sh, sesión, bloqueo, apagado
│   └── themes/            # modern/, square/, classic/, origins/ e island/
├── waybar/                # scripts de la barra (cava, red, temperatura, DND)
├── rofi/                  # lanzador, wallpapers y portapapeles
├── matugen/               # config y plantillas de color
├── fastfetch/             # logo de la terminal
├── wlogout/               # menú de apagado
├── Screenshots/           # capturas para el README
├── wallpapers/            # 7 fondos incluidos
└── LICENSE
```

Todo se despliega en `~/.config`. Los archivos `*.template` se renderizan al instalar
(no hay que copiarlos a mano) y los colores generados por Matugen no se versionan.

---

## Créditos y licencia

Este proyecto es GPL-3.0 (ver [LICENSE](LICENSE)). Se apoya en software de otros:
Sway, Hyprland, Waybar, Rofi, Matugen, Mako, Kitty, Fish, wlogout, hyprlock, cliphist,
Cava, Grim/Slurp, Nautilus, nwg-look, JetBrainsMono Nerd Font y Font Awesome.

Desarrollado y probado principalmente en Arch Linux y Artix Linux con Hyprland oSway; Hyprland y Artix/OpenRC
reciben el mismo despliegue desde el instalador.

---

<div align="center">
  <i>No es el mejor dotfile del mundo pero espero que te guste :)</i>
</div>
