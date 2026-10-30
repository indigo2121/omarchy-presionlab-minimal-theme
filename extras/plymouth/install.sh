#!/bin/bash
# Instala la pantalla de descifrado/arranque PRESIONLAB (Plymouth) y regenera el initramfs.
# Uso: bash extras/plymouth/install.sh   (pide sudo)
# Para volver a la de Omarchy: omarchy refresh plymouth
set -euo pipefail

src="$(dirname "$(realpath "$0")")/presionlab"

sudo install -d /usr/share/plymouth/themes/presionlab
sudo install -m 644 "$src"/* /usr/share/plymouth/themes/presionlab/
sudo plymouth-set-default-theme presionlab

if command -v limine-mkinitcpio >/dev/null; then
  sudo limine-mkinitcpio
else
  sudo mkinitcpio -P
fi

echo "Listo. Verás la pantalla PRESIONLAB en el próximo arranque."
