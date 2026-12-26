# PRESIONLAB Minimal

Tema minimalista para [Omarchy](https://omarchy.org): grafito oscuro, tipografía Red Hat y un único acento rojo inspirado en RHEL.

![Escritorio](capturas/escritorio.png)

| Fondo | Terminal |
| --- | --- |
| ![Fondo](preview.png) | ![Terminal](capturas/terminal.png) |

*In English: a minimal dark graphite Omarchy theme with Red Hat type and a single red accent. For colors and wallpapers
only, use the `omarchy theme install` line below.*

## Qué incluye

- **Ventanas**: borde de 1 px gris; la ventana activa (la que sigue al mouse) se resalta con una línea roja arriba. Sin esquinas redondeadas ni sombras.
- **Barra**: transparente; workspaces como rayitas (la activa larga y roja) y la hora al centro. Los paneles que abren sus botones (Wi-Fi, Bluetooth, audio…) tienen borde gris con el rojo abajo, lo inverso de las ventanas.
- **Pantalla de bloqueo**: reloj grande, fecha en español, usuario, campo de contraseña con línea roja y franja inferior con host y marca.
- **Descifrado de disco (Plymouth/LUKS)**: logo PRESIONLAB, campo con puntos y cursor rojo, barra de progreso fina.
- **Menú de arranque (Limine)**: colores del tema.
- **Fastfetch (About)**: logo PRESIONLAB con "LAB" en rojo e info en grises y rojo.
- **Iconos**: Papirus Dark con las carpetas recoloreadas al rojo del tema (`Papirus-Dark-PresionLAB`); íconos de la barra lateral de Nautilus en rojo.
- **btop**: monitor del sistema en grises; atajos, uso de CPU, memoria y subida en rojo.
- **Terminal**: paleta del tema, prompt `›` en rojo (Starship) y `ls` (eza) en grises con acento rojo.
- **Fondos**: tres fondos 4K (logo con "LAB" en rojo).
- **Fuentes**: Red Hat Display y Red Hat Mono (licencia SIL OFL).

## Paleta

| Rol | Color |
| --- | --- |
| Escritorio | `#111111` |
| Ventanas | `#151515` |
| Bordes | `#292929` |
| Texto | `#c7c7c7` |
| Texto secundario | `#a3a3a3` / `#707070` |
| Acento | `#ee0000` |

## Instalación completa

```bash
git clone https://github.com/indigo2121/omarchy-presionlab-minimal-theme ~/Work/omarchy-presionlab-minimal-theme
bash ~/Work/omarchy-presionlab-minimal-theme/install.sh
```

`install.sh` copia el tema, instala las fuentes, clona y reemplaza los widgets de workspaces y bloqueo, ajusta la barra y el prompt (guarda copia de lo anterior) y aplica el tema.

Solo los colores, fondos y bordes (sin barra, bloqueo ni prompt):

```bash
omarchy theme install https://github.com/indigo2121/omarchy-presionlab-minimal-theme
```

## Arranque (opcional, pide sudo)

![Descifrado](preview-unlock.png)

```bash
bash extras/plymouth/install.sh   # pantalla de descifrado LUKS
bash extras/limine/install.sh     # menú de arranque
```

Para volver a lo de Omarchy: `omarchy refresh plymouth` y `omarchy refresh limine`.

## Estructura

```
colors.toml, hyprland.lua, icons.theme,  tema de Omarchy
btop.theme, shell.toml
backgrounds/                             fondos
extras/shell/                            barra (workspaces) y pantalla de bloqueo
extras/plymouth/                         tema Plymouth "presionlab"
extras/limine/                           colores de Limine
extras/starship/                         prompt
extras/fastfetch/                        fastfetch con logo
extras/eza/                              colores de ls
extras/icons/                            genera los iconos Papirus en rojo
extras/gtk/                              CSS de GTK 4 (barra lateral)
extras/fonts/                            Red Hat Display / Mono
```

## Licencias

- `extras/shell/` parte de archivos de [Omarchy](https://github.com/omacom/omarchy), licencia MIT: [`licencias/OMARCHY-MIT.txt`](licencias/OMARCHY-MIT.txt).
- Red Hat Display y Red Hat Mono, licencia SIL OFL: [`licencias/RED-HAT-OFL.txt`](licencias/RED-HAT-OFL.txt).
- El nombre y el logo PRESIONLAB son de PRESIONLAB. © 2026 PRESIONLAB.
- Este proyecto no está afiliado a Omarchy ni a Red Hat.
