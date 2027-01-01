#!/bin/bash
# Relanza la barra. Si la anterior no quiere cerrarse la fuerza, y comprueba que la nueva arranca.
LOG=/tmp/polybar-"$USER".log
exec 9>"/tmp/polybar-$USER.lock"; flock -w 10 9 || exit 1     # nunca dos relanzamientos a la vez
pkill -u "$UID" -x polybar
for _ in {1..10}; do pgrep -u "$UID" -x polybar >/dev/null || break; sleep 0.2; done
pkill -9 -u "$UID" -x polybar && sleep 0.2
for intento in 1 2 3; do
    echo "== $(date '+%F %T') intento $intento" >>"$LOG"
    nohup polybar main -c "$HOME/.config/polybar/config.ini" >>"$LOG" 2>&1 9>&- &
    sleep 1
    pgrep -u "$UID" -x polybar >/dev/null && exit 0
done
exit 1
