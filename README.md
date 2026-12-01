<div align="center">

# Totsso-Dotfiles

Una configuración completa de escritorio para **Arch Linux** y **Artix Linux**:
elige entre **Sway** o **Hyprland** al instalar y tendrás la misma barra, el mismo lanzador,
las mismas notificaciones y los mismos atajos.

Los colores salen solos de tu fondo de pantalla y se reparten por todas las apps.
Además trae dos estilos listos para usar: **Modern** (esquinas redondeadas) y
**Square** (todo recto).

</div>

---

## Qué vas a tener

- **Ventanas:** Sway o Hyprland, con atajos ya puestos.
- **Barra superior:** tus escritorios (workspaces), la música sonando, el reloj, el volumen, la red, la batería y el botón de apagar.
- **Lanzador (SUPER + D):** abrir apps, cambiar el fondo o usar el portapapeles.
- **Notificaciones** con botón de No Molestar.
- **Terminal** (Kitty) y **shell** (Fish) configuradas.
- **Colores automáticos:** la paleta se genera desde tu wallpaper y cambia cuando lo cambias.
- **Pantalla de bloqueo** y **menú de apagado**.

---

## Antes de empezar

- Arch Linux (o una derivada como EndeavourOS, CachyOS o Manjaro) **o** Artix Linux con OpenRC.
- Conexión a internet y tu contraseña de `sudo`.
- No hace falta instalar nada a mano: el instalador se encarga de todo.

---

## Instalar

```bash
git clone https://github.com/random57619858-user/Totsso-Dotfiles
cd Totsso-Dotfiles
./install.sh
```

El instalador te irá preguntando. Si prefieres no responder nada:

```bash
./install.sh --sway             # instalar Sway directamente
./install.sh --hyprland         # instalar Hyprland directamente
./install.sh --theme square     # empezar con el tema Square (por defecto es Modern)
./install.sh --yes              # decir "sí" a todo con las opciones recomendadas
./install.sh --help             # ver todas las opciones
```

---

## Sway o Hyprland: ¿cuál elijo?

Los dos hacen lo mismo (dibujar las ventanas) y comparten toda la configuración visual.
Solo cambia el programa que las gestiona:

| | Sway | Hyprland |
| :--- | :--- | :--- |
| Recomendado para | Artix / OpenRC | Arch / systemd |
| Estilo | sencillo y ligero | animaciones y desenfoque |

El instalador mira tu sistema y te sugiere el que mejor encaja, pero puedes elegir el otro.
(En corto: Artix suele usar OpenRC y Arch usa systemd; no necesitas saber más.)

**¿Y si me arrepiento?** Puedes ejecutar el instalador otra vez y añadir el otro sin perder
nada: conviven los dos y eliges con cuál entrar al iniciar sesión. Solo tienes que volver a
lanzar `./install.sh` y escoger el otro.

---

## Los temas

Un tema cambia el aspecto de la barra, el lanzador, las notificaciones y las ventanas.
Los colores no cambian: esos siguen saliendo de tu wallpaper.

| Tema | Cómo se ve |
| :--- | :--- |
| **Modern** | Bordes redondeados, barra con "píldoras" separadas, animaciones y desenfoque. |
| **Square** | Todo recto, barra sólida de una pieza y sin adornos. |

### Cambiar de tema

- Con el teclado: **SUPER + T** y eliges en la lista.
- Desde una terminal:

```bash
~/.config/totsso/scripts/themes.sh set square
~/.config/totsso/scripts/themes.sh next
```

El cambio es inmediato: la barra se reinicia sola y todo queda guardado para la próxima vez.

### Crear tu propio tema

1. Copia una carpeta de tema:

```bash
cp -r ~/.config/totsso/themes/modern ~/.config/totsso/themes/mi-tema
```

2. Cambia lo que quieras dentro (por ejemplo la barra o el lanzador) y edita `meta.conf`
   para ponerle nombre, descripción e icono.
3. Actívalo con `themes.sh set mi-tema`. Aparecerá en la lista de Rofi automáticamente.

---

## Atajos más usados

La tecla **SUPER** es la tecla Windows (o ⌘ en un teclado de Mac).

| Atajo | Qué hace |
| :--- | :--- |
| `SUPER + Q` | Abrir la terminal |
| `SUPER + D` | Lanzador (apps / fondos / portapapeles, con `←` `→` cambias de apartado) |
| `SUPER + W` | Cambiar el fondo de pantalla |
| `SUPER + T` | Cambiar de tema |
| `SUPER + C` | Cerrar la ventana actual |
| `SUPER + V` | Poner la ventana flotante |
| `SUPER + M` | Play / pausa de la música |
| `SUPER + R` | Recargar la configuración |
| `SUPER + L` | Bloquear la pantalla |
| `SUPER + SHIFT + X` / `SUPER + SHIFT + E` | Menú de apagado |
| `SUPER + 1...0` | Ir a un workspace |
| `SUPER + SHIFT + 1...0` | Mover la ventana a otro workspace |
| `SUPER + flechas` | Cambiar de ventana (`SHIFT` para moverla) |
| `SUPER + Print` | Captura de pantalla al portapapeles |

En Hyprland, además: `SUPER` + arrastrar mueve la ventana, `SUPER` + clic derecho + arrastrar
la redimensiona y `SUPER` + rueda cambia de workspace.

---

## Qué revisa el instalador

Antes de tocar nada comprueba que tu equipo pueda con ello y te avisa si algo falta:

- Que no lo estés ejecutando como root y que exista `sudo`.
- Qué distribución y qué sistema de inicio tienes (systemd u OpenRC).
- Que la sesión y los permisos estén bien (los fallos típicos de Wayland en Artix).
- Que la tarjeta gráfica tenga sus drivers y que exista el portal y el agente de permisos.
- Que haya internet y espacio en disco, y que `pacman` no esté bloqueado.
- Si ya tienes configuraciones, te ofrece guardarlas en `backup/<fecha>/` antes de continuar.

Si algún paquete falla, lo reintenta uno por uno y te dice cuál no existe.
Al final muestra un resumen con lo instalado y las cosas que tienes que revisar tú.

---

## Apps opcionales

Al final del instalador puedes elegir (o saltarte) apps como navegador, Discord, reproductor
de música, ofimática o editor. Se instalan desde el AUR, el repositorio de la comunidad.

---

## Dónde está cada cosa

```text
Totsso-Dotfiles/
├── install.sh          # el instalador
├── scripts/            # lo que usa el instalador por dentro
├── sway/               # configuración de la sesión Sway
├── hypr/               # configuración de la sesión Hyprland
├── totsso/             # scripts propios y los temas
│   ├── scripts/        # atajos internos y themes.sh
│   └── themes/         # modern/ y square/
├── waybar/ rofi/       # barra y lanzador
├── matugen/            # de aquí salen los colores del wallpaper
├── fastfetch/          # el logo que sale en la terminal
└── wallpapers/         # fondos incluidos
```

Al instalar, todo acaba en `~/.config`, así que puedes editar los archivos ahí directamente.
Los archivos acabados en `.template` son plantillas: se rellenan solas al instalar, no las copies a mano.

---

## Si algo sale mal

- Cada vez que el instalador reemplaza una configuración tuya, antes la guarda en
  `backup/<fecha-hora>/`. Así puedes volver atrás copiando esa carpeta.
- Todo lo que pasa queda escrito en `install.log`. Si algo falla, ahí aparece el error exacto.

---

## Créditos

Hecho con cariño para que montar el escritorio no sea un dolor de cabeza.
Puedes modificarlo todo: es tuyo.

<div align="center">
  <i>No es el mejor dotfile del mundo pero espero que te guste :)</i>
</div>
