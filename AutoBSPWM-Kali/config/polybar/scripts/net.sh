#!/bin/bash
[ -f "$HOME/.config/oscp-tema/colores.sh" ] && . "$HOME/.config/oscp-tema/colores.sh"
# IP de la red local y de la VPN para la barra
ip_of() { ip -4 -o addr show dev "$1" 2>/dev/null | awk '{split($4,a,"/"); print a[1]; exit}'; }
lan() { ip_of "$(ip -4 route show default | awk '$5 !~ /^tun/ {print $5; exit}')"; }
vpn() { ip_of "$(ip -o link show | awk -F': ' '$2 ~ /^tun[0-9]/ {print $2; exit}')"; }
copy() { [ -n "$1" ] && printf %s "$1" | xclip -selection clipboard && notify-send "Copiado" "$1"; }
case "$1" in
  lan) a=$(lan); if [ -n "$a" ]; then echo "%{F${VERDE:-#50fa7b}}󰈀%{F-} $a"; else echo "%{F${ROJO:-#ff5555}}󰌙%{F-} Sin red"; fi ;;
  vpn) a=$(vpn); if [ -n "$a" ]; then echo "%{F${VERDE:-#50fa7b}}󰖂%{F-} $a"; else echo "%{F${TENUE:-#6c7086}}󰖂 VPN off%{F-}"; fi ;;
  copy-lan) copy "$(lan)" ;;
  copy-vpn) copy "$(vpn)" ;;
esac
