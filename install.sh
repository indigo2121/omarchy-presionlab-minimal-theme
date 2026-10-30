#!/bin/bash
# Instala PRESIONLAB Minimal completo: tema, barra, bloqueo, prompt y fuentes.
# Los pasos de arranque (Plymouth y Limine) son opcionales y piden sudo.
set -euo pipefail

repo="$(dirname "$(realpath "$0")")"
theme_dir="$HOME/.config/omarchy/themes/presionlab-minimal"
plugins_dir="$HOME/.config/omarchy/plugins"
stamp=$(date +%s)

echo "› Tema"
mkdir -p "$theme_dir"
cp -r "$repo"/{colors.toml,hyprland.lua,icons.theme,btop.theme,shell.toml,unlock.png,preview.png,preview-unlock.png,backgrounds} "$theme_dir/"

echo "› Fuentes Red Hat"
mkdir -p "$HOME/.local/share/fonts/RedHat"
cp "$repo"/extras/fonts/*.ttf "$HOME/.local/share/fonts/RedHat/"
fc-cache -f >/dev/null

echo "› Iconos Papirus con carpetas rojas"
pacman -Q papirus-icon-theme >/dev/null 2>&1 || omarchy pkg add papirus-icon-theme
bash "$repo/extras/icons/build.sh"

echo "› Íconos rojos en la barra lateral de Nautilus"
mkdir -p "$HOME/.config/gtk-4.0"
css="$HOME/.config/gtk-4.0/gtk.css"
if ! grep -q "PRESIONLAB Minimal" "$css" 2>/dev/null; then
  [[ -f $css ]] && cp "$css" "$css.bak.$stamp"
  cat "$repo/extras/gtk/gtk-4.0.css" >>"$css"
fi

echo "› Widgets de la barra y pantalla de bloqueo"
for plugin in workspaces lock; do
  id="$USER.$plugin"
  if [[ ! -d $plugins_dir/$id ]]; then
    omarchy plugin clone "omarchy.$plugin" >/dev/null
  fi
  cp "$repo"/extras/shell/"$plugin"/*.qml "$plugins_dir/$id/"
done

echo "› Barra minimalista"
cfg="$HOME/.config/omarchy/shell.json"
cp "$cfg" "$cfg.bak.$stamp"
jq --arg ws "$USER.workspaces" '
  .bar.transparent = true |
  .bar.layout.left = [{"id": $ws}] |
  .bar.layout.center = [{"id": "omarchy.indicators"}, {"id": "omarchy.clock", "format": "HH:mm", "formatAlt": "dddd d MMMM", "verticalFormat": "HH\n—\nmm"}] |
  .bar.layout.right = [{"id": "omarchy.tray"}, {"id": "omarchy.system-update"}, {"id": "omarchy.agents"}, {"id": "omarchy.bluetooth"}, {"id": "omarchy.network"}, {"id": "omarchy.audio"}, {"id": "omarchy.power"}]
' "$cfg.bak.$stamp" >"$cfg"

echo "› Prompt de la terminal"
[[ -f $HOME/.config/starship.toml ]] && cp "$HOME/.config/starship.toml" "$HOME/.config/starship.toml.bak.$stamp"
cp "$repo/extras/starship/starship.toml" "$HOME/.config/starship.toml"

echo "› Colores de ls (eza)"
mkdir -p "$HOME/.config/eza"
[[ -f $HOME/.config/eza/theme.yml ]] && cp "$HOME/.config/eza/theme.yml" "$HOME/.config/eza/theme.yml.bak.$stamp"
cp "$repo/extras/eza/theme.yml" "$HOME/.config/eza/"

echo "› Fastfetch (About) con logo PRESIONLAB"
mkdir -p "$HOME/.config/fastfetch"
[[ -f $HOME/.config/fastfetch/config.jsonc ]] && cp "$HOME/.config/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc.bak.$stamp"
cp "$repo"/extras/fastfetch/{config.jsonc,presionlab.png} "$HOME/.config/fastfetch/"

echo "› Ventana de btop más grande"
if ! grep -q 'org.omarchy.btop", tag = "floating-window" }' "$HOME/.config/hypr/looknfeel.lua"; then
  printf '\n-- PRESIONLAB Minimal: btop (Super + Ctrl + T) más grande para leerlo mejor\no.window({ class = "org.omarchy.btop", tag = "floating-window" }, { size = { 1400, 860 } })\n' >>"$HOME/.config/hypr/looknfeel.lua"
fi

omarchy theme set presionlab-minimal

echo
echo "Listo. Opcional (pide sudo):"
echo "  bash $repo/extras/plymouth/install.sh   # pantalla de descifrado LUKS"
echo "  bash $repo/extras/limine/install.sh     # menú de arranque"
