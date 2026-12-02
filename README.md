<div align="center">

# Totsso-Dotfiles

Configuración de escritorio para **Arch Linux** y **Artix Linux** con **Sway** o **Hyprland**.
Un mismo entorno (barra, lanzador, notificaciones, terminal, atajos) sobre dos compositores,
con paleta generada desde el wallpaper y tres estilos visuales: **Modern**, **Square** y **Classic**.

</div>

---

## Capturas

<div align="center">

**Square**

<img src="Screenshots/waybar-square.jpeg" alt="Barra del tema Square" width="900">

**Modern**

<img src="Screenshots/waybar-modern.jpeg" alt="Barra del tema Modern" width="900">

**Classic**

<img src="Screenshots/waybar-classic.jpeg" alt="Barra del tema Classic" width="900">

</div>

| Square | Modern | Classic |
| :---: | :---: | :---: |
| <img src="Screenshots/rofi-square.jpeg" alt="Lanzador Square" width="330"> | <img src="Screenshots/rofi-modern.jpeg" alt="Lanzador Modern" width="330"> | <img src="Screenshots/rofi-classic.jpeg" alt="Lanzador Classic" width="330"> |

---

## Qué incluye

- **Compositor:** Sway (ligero) o Hyprland (animaciones y desenfoque), a elegir al instalar.
- **Barra (Waybar):** workspaces, MPRIS, reloj, volumen, red con SSID, batería, Info y apagado.
- **Lanzador (Rofi):** apps, wallpapers, portapapeles y selector de tema en pestañas.
- **Notificaciones (Mako)** con modo No Molestar.
- **Kitty** y **Fish** configurados, **cliphist**, **grim/slurp**, **hyprlock**, **wlogout**.
- **Fuentes:** JetBrainsMono Nerd Font para texto y números, y Font Awesome para los
  iconos de la barra; el instalador las añade siempre, en todos los temas.
- **Colores dinámicos (Matugen):** la paleta se extrae del fondo de pantalla y se aplica a
  barra, terminal, lanzador, notificaciones y apps GTK.

---

## Requisitos

- Arch Linux (o derivada: EndeavourOS, CachyOS, Manjaro, Garuda) o Artix Linux con OpenRC.
- Conexión a internet y acceso a `sudo`.
- Nada más: el instalador resuelve paquetes, servicios y dependencias.
- Un dispositivo relativamente decente

---

## Instalación

```bash
git clone https://github.com/random57619858-user/Totsso-Dotfiles
cd Totsso-Dotfiles
./install.sh
```

Opciones no interactivas:

```bash
./install.sh --sway             # sesión Sway
./install.sh --hyprland         # sesión Hyprland
./install.sh --theme square     # tema inicial (por defecto: modern)
./install.sh --yes              # desatendido, opciones recomendadas
./install.sh --help             # ayuda
```

---

## Sway o Hyprland

Comparten toda la configuración visual; solo cambia el compositor que gestiona las ventanas.

| | Sway | Hyprland |
| :--- | :--- | :--- |
| Encaja mejor con | Artix / OpenRC | Arch / systemd |
| Estilo | minimalista | animaciones y blur |
| Fondos | `swaybg` | `hyprpaper` |

El instalador detecta el sistema y sugiere el que corresponde, pero puedes elegir el otro.

Los dos pueden convivir: si ejecutas el instalador de nuevo y eliges el otro compositor,
se añade sin borrar el primero y cada sesión aparece en el gestor de inicio.

---

## Temas

Un tema cambia la forma de la barra, el lanzador, las notificaciones y las ventanas.
Los colores no forman parte del tema: siempre vienen del wallpaper.

| Tema | Estilo |
| :--- | :--- |
| **Modern** | Esquinas redondeadas, módulos tipo píldora, animaciones y blur. |
| **Square** | Todo recto, barra sólida de una pieza y sin adornos. |
| **Classic** | Barra de tareas abajo, al estilo de Windows 11: los workspaces al extremo izquierdo con el reproductor (`mpris`) justo al lado, las apps abiertas centradas (`wlr/taskbar`) con su línea de activa, y a la derecha red (con el SSID), volumen y batería (con su porcentaje), No Molestar (muestra el número de notificaciones solo cuando hay) y apagado, cada uno con su color del tema. Reserva su espacio, así que las ventanas no se meten debajo. Su Rofi imita el menú de inicio: panel abajo con buscador y lista de apps. |

### Cambiar de tema

- **SUPER + T** y eliges en la lista.
- Desde terminal:

```bash
~/.config/totsso/scripts/themes.sh set square
~/.config/totsso/scripts/themes.sh next
```

El cambio es inmediato: Waybar se reinicia y el tema queda guardado para el próximo inicio.

El buscador de **Modern** usa un estilo Spotlight: un panel flotante arriba con una búsqueda
grande y los resultados debajo. El de **Classic** imita el menú de inicio de Windows 11.

### Crear un tema

```bash
cp -r ~/.config/totsso/themes/modern ~/.config/totsso/themes/mi-tema
```

Edita lo que quieras dentro de la carpeta y ajusta `meta.conf` (nombre, descripción e icono).
Después: `themes.sh set mi-tema`. Aparece solo en el selector.

---

## Atajos

`SUPER` es la tecla Windows/⌘.

| Atajo | Acción |
| :--- | :--- |
| `SUPER + Q` | Terminal |
| `SUPER + D` | Lanzador (apps / wallpapers / portapapeles, temas,  `←` `→` cambia de pestaña) |
| `SUPER + C` | Cerrar ventana |
| `SUPER + M` | Play / pausa |
| `SUPER + L` | Bloquear pantalla |
| `SUPER + SHIFT + E` | Menú de apagado |
| `SUPER + 1...0` | Ir al workspace |
| `SUPER + SHIFT + 1...0` | Mover ventana al workspace |
| `SUPER + Print` | Captura al portapapeles |

En Hyprland: `SUPER` + arrastrar mueve la ventana, `SUPER` + clic derecho + arrastrar la
redimensiona y `SUPER` + rueda cambia de workspace.

---

## Qué comprueba el instalador

Antes de escribir nada revisa el equipo y avisa de lo que falta:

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

---

## Apps opcionales

Al final puedes elegir apps del AUR (navegador, Discord, música, ofimática, editor) o saltarte
el paso. Se instalan con el helper disponible: `trizen`, `yay` o `paru`.

---

## Estructura

```text
Totsso-Dotfiles/
├── install.sh          # instalador
├── scripts/            # lógica del instalador (detección, checks, paquetes, despliegue)
├── sway/               # sesión Sway
├── hypr/               # sesión Hyprland
├── totsso/             # ~/.config/totsso: scripts de sesión y temas
│   ├── scripts/        # themes.sh y utilidades
│   └── themes/         # modern/, square/ y classic/
├── waybar/ rofi/       # barra y lanzador
├── matugen/            # generación de la paleta desde el wallpaper
├── fastfetch/          # logo de la terminal
├── wlogout/            # menú de apagado
├── Screenshots/        # capturas para el README
└── wallpapers/         # fondos incluidos
```

Todo se despliega en `~/.config`. Los archivos `*.template` se renderizan al instalar:
no hay que copiarlos a mano.

---

## Respaldos y log

Antes de reemplazar una configuración, el instalador ofrece guardarla en
`backup/<fecha-hora>/<app>/`. Cada ejecución mantiene su propio respaldo.

Todo el proceso queda en `install.log`, con la línea exacta del error si algo falla.

---

<div align="center">
  <i>No es el mejor dotfile del mundo pero espero que te guste :)</i>
</div>
