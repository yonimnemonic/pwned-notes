#!/bin/bash
# AutoBSPWM-Kali: bspwm + polybar + kitty + zsh + tmux para Kali ARM64 (VMware Fusion, Apple Silicon)
# Uso: ./install.sh   (con tu usuario normal, no como root)
set -euo pipefail
# En VMware Fusion, desactiva la aceleracion 3D de la VM: con ella, el controlador vmwgfx puede congelar el escritorio.

SRC="$(cd "$(dirname "$0")" && pwd)"
BACKUP="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
NF_VERSION="v3.5.1"
NF_SHA256="04d5e8f903693f9dd13e16f867e994834e681eb3c72c0d337a770dcda09010cf"
P10K_COMMIT="ff0311157d6b24fea21aa70699783f362b0f554f"   # v1.20.0

info() { printf '\e[36m[*]\e[0m %s\n' "$1"; }
ok()   { printf '\e[32m[+]\e[0m %s\n' "$1"; }
die()  { printf '\e[31m[x]\e[0m %s\n' "$1" >&2; exit 1; }

[ "$EUID" -ne 0 ] || die "Ejecútalo con tu usuario normal, no como root."
grep -q '^ID=kali' /etc/os-release || die "Este script es solo para Kali."

info "Actualizando el sistema (te pedirá la contraseña de sudo)"
sudo apt-get update
sudo DEBIAN_FRONTEND=noninteractive apt-get -y -o Dpkg::Options::=--force-confold full-upgrade

info "Instalando paquetes"
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
    bspwm sxhkd polybar picom rofi dunst feh kitty tmux zsh \
    zsh-autosuggestions zsh-syntax-highlighting fzf bat lsd ripgrep jq \
    flameshot xclip xdotool x11-xserver-utils i3lock imagemagick libnotify-bin \
    open-vm-tools open-vm-tools-desktop papirus-icon-theme kali-wallpapers-2026 \
    curl git seclists openvpn burpsuite pulseaudio-utils

info "Instalando JetBrainsMono Nerd Font $NF_VERSION"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/download/$NF_VERSION/JetBrainsMono.tar.xz" -o "$TMP/font.tar.xz"
echo "$NF_SHA256  $TMP/font.tar.xz" | sha256sum -c --quiet || die "La fuente descargada no es la original."
mkdir -p "$HOME/.local/share/fonts/JetBrainsMono"
tar xJf "$TMP/font.tar.xz" -C "$HOME/.local/share/fonts/JetBrainsMono"
fc-cache -f

info "Instalando Powerlevel10k"
P10K="$HOME/.local/share/powerlevel10k"
[ -d "$P10K/.git" ] || git clone -q https://github.com/romkatv/powerlevel10k.git "$P10K"
git -C "$P10K" checkout -q "$P10K_COMMIT"

info "Copiando la configuración (copia de la anterior en $BACKUP)"
mkdir -p "$BACKUP" "$HOME/.config"
put() {  # put origen destino
    if [ -e "$2" ]; then mkdir -p "$BACKUP/$(dirname "${2#"$HOME"/}")"; mv "$2" "$BACKUP/${2#"$HOME"/}"; fi
    mkdir -p "$(dirname "$2")"; cp -r "$1" "$2"
}
for d in bspwm sxhkd polybar kitty picom rofi dunst; do put "$SRC/config/$d" "$HOME/.config/$d"; done
put "$SRC/config/zshrc"     "$HOME/.zshrc"
put "$SRC/config/p10k.zsh"  "$HOME/.p10k.zsh"
put "$SRC/config/tmux.conf" "$HOME/.tmux.conf"
mkdir -p "$HOME/.local/bin" "$HOME/.local/state/oscp"
cp "$SRC"/config/bin/* "$HOME/.local/bin/"
chmod +x "$HOME"/.local/bin/{settarget,cleartarget,mkbox,atajos,terminal,comprobar-entorno,fondo,ajustar-pantalla,bloquear,tema,redimensionar,mover,volumen,abrir} \
    "$HOME/.config/bspwm/bspwmrc" "$HOME/.config/polybar/launch.sh" "$HOME"/.config/polybar/scripts/*.sh

info "Creando el fondo de pantalla"
"$SRC/wallpaper.sh" "$HOME/.config/bspwm/wallpaper.png" "${NICK:-yonimnemonic}" || info "Sin fondo propio: se usará el de Kali"

info "Temas"
mkdir -p "$HOME/.local/share/oscp-temas"
cp -r "$SRC"/config/temas/. "$SRC/config/plantillas" "$HOME/.local/share/oscp-temas/"
DISPLAY= "$HOME/.local/bin/tema" "${TEMA:-original}"

info "Sesión y shell"
sudo chsh -s /usr/bin/zsh "$USER"
printf '[Desktop]\nSession=bspwm\n' > "$HOME/.dmrc"
[ -f /usr/share/xsessions/bspwm.desktop ] || die "Falta la sesión de bspwm: revisa la instalación del paquete."

info "Comprobando que todo está en su sitio"
"$HOME/.local/bin/comprobar-entorno" || die "Hay puntos marcados como MAL: no entres en bspwm todavía y manda una captura."

ok "Listo. Reinicia y, en la pantalla de acceso, elige la sesión «bspwm»."
ok "Al entrar se abre una terminal. Ctrl + Alt + H enseña los atajos. Xfce sigue instalado por si algo falla."
