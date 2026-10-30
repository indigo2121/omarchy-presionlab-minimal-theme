#!/bin/bash
# Aplica la apariencia PRESIONLAB Minimal al menú de arranque Limine:
# fondo con la caja y el título, márgenes y colores.
# Uso: bash extras/limine/install.sh   (pide sudo; guarda copia de seguridad)
# Para volver al de Omarchy: omarchy refresh limine
set -euo pipefail

dir="$(dirname "$(realpath "$0")")"
conf=/boot/limine.conf
keys="interface_resolution|wallpaper|wallpaper_style|term_margin|interface_branding|interface_branding_color|interface_help_color|interface_help_color_bright|term_background|backdrop|term_palette|term_palette_bright|term_foreground|term_foreground_bright|term_background_bright"

sudo cp "$conf" "$conf.bak.$(date +%s)"
sudo install -m 644 "$dir/wallpaper.png" /boot/presionlab-limine.png

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT

# Quita las opciones de apariencia existentes y coloca las nuevas antes de la primera entrada (líneas que empiezan con /)
sudo cat "$conf" | grep -Ev "^[[:space:]]*#?[[:space:]]*($keys):" | grep -Ev '^# (Terminal|Text) colors|^# PRESIONLAB' |
  awk -v f="$dir/limine-colors.conf" '
    BEGIN { while ((getline l < f) > 0) c = c l "\n" }
    !done && /^\// { printf "%s\n", c; done = 1 }
    { print }
    END { if (!done) printf "%s", c }
  ' | cat -s >"$tmp"

sudo install -m 644 "$tmp" "$conf"
echo "Listo. Limine usará el diseño PRESIONLAB en el próximo arranque."
