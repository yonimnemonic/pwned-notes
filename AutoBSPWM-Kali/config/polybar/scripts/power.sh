#!/bin/bash
case "$(printf 'Bloquear\nCerrar sesión\nReiniciar\nApagar' | rofi -dmenu -i -p Salir)" in
  Bloquear) ~/.local/bin/bloquear ;;
  "Cerrar sesión") bspc quit ;;
  Reiniciar) systemctl reboot ;;
  Apagar) systemctl poweroff ;;
esac
