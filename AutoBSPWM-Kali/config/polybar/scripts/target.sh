#!/bin/bash
[ -f "$HOME/.config/oscp-tema/colores.sh" ] && . "$HOME/.config/oscp-tema/colores.sh"
# Objetivo fijado con settarget
F="$HOME/.local/state/oscp/target"
read -r ip name < <(cat "$F" 2>/dev/null)
if [ "${1:-}" = copy ]; then
  [ -n "$ip" ] && printf %s "$ip" | xclip -selection clipboard && notify-send "Copiado" "$ip"
elif [ -n "$ip" ]; then echo "%{F${ROJO:-#ff5555}}󰓾%{F-} $ip${name:+ · $name}"
else echo "%{F${TENUE:-#6c7086}}󰓾 Sin objetivo%{F-}"; fi
