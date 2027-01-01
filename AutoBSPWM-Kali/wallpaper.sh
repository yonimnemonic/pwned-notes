#!/bin/bash
# wallpaper.sh destino texto
set -euo pipefail
IM=$(command -v magick || command -v convert)
"$IM" -size 2560x1600 radial-gradient:'#2a2540-#0f0e17' \
    \( -size 2560x1600 xc:none -stroke '#bd93f918' -strokewidth 1 -fill none \
       -draw "path 'M 0,1250 C 640,1000 1100,1500 1600,1180 S 2300,900 2560,1080'" \
       -draw "path 'M 0,1310 C 640,1060 1100,1560 1600,1240 S 2300,960 2560,1140'" \
       -draw "path 'M 0,1370 C 640,1120 1100,1620 1600,1300 S 2300,1020 2560,1200'" \) -composite \
    -gravity SouthEast -fill '#bd93f9aa' -pointsize 30 -annotate +60+50 "@$2" "$1"
