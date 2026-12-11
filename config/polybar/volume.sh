#!/bin/bash
# slider de volume ao clicar no módulo
pkill -f 'yad --scale' && exit 0
cur=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -oP '\d+(?=%)' | head -1)
yad --scale --mouse --undecorated --close-on-unfocus --no-buttons \
  --min-value=0 --max-value=100 --value="${cur:-50}" --print-partial \
  --width=280 --text="Volume" --title=volume \
| while read -r v; do pactl set-sink-volume @DEFAULT_SINK@ "${v}%"; done
