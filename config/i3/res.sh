#!/bin/bash
# Super+9: alterna entre 1024x768 (modo jogo) e a resolução nativa, refazendo barra/dock/wallpaper
OUT=$(xrandr | awk '/ connected/{print $1; exit}')
CUR=$(xrandr | grep -oP 'current \K\d+ x \d+' | tr -d ' ')
NATIVE=$(xrandr | awk -v o="$OUT" '$1==o{f=1;next} f&&/\+/{print $1; exit}')
if [ "$CUR" = "1024x768" ]; then
  xrandr --output "$OUT" --mode "$NATIVE"
else
  xrandr --output "$OUT" --mode 1024x768
fi
sleep 1
feh --bg-fill ~/.config/i3/wallpaper.png
~/.config/polybar/launch.sh >/dev/null 2>&1 &
pkill plank; sleep 0.5
nohup plank >/dev/null 2>&1 &
