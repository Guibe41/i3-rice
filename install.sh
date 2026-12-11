#!/bin/bash
# i3-rice • instalador (Debian / Ubuntu / MX Linux)
set -e
REPO="$(cd "$(dirname "$0")" && pwd)"
CFG="$HOME/.config"
STAMP=$(date +%Y%m%d-%H%M%S)
say() { printf '\033[1;33m==>\033[0m %s\n' "$*"; }

command -v apt >/dev/null || { echo "Este instalador usa apt (Debian/Ubuntu/MX)."; exit 1; }

echo "i3-rice • tema Maomao"
echo "Suas configs atuais serão movidas para <pasta>.bak-$STAMP (nada é apagado)."
echo
read -rp "Caminho do wallpaper (Enter = fundo jade padrão): " WP
read -rp "Foto para a tela de bloqueio (Enter = só a inicial do seu nome): " LOCKIMG
read -rp "Layout do teclado (ex: br, us. Enter = não mexer): " KBL
WP="${WP/#\~/$HOME}"; LOCKIMG="${LOCKIMG/#\~/$HOME}"

say "Instalando pacotes..."
sudo apt update
sudo apt install -y i3 polybar rofi kitty picom feh jq yad pavucontrol \
  pulseaudio-utils playerctl brightnessctl fonts-jetbrains-mono \
  network-manager-gnome lxpolkit plank dconf-cli flameshot imagemagick \
  python3-tk python3-pil python3-pil.imagetk x11-xserver-utils x11-xkb-utils

say "Aplicando configs (backup do que já existia)..."
for d in i3 polybar rofi kitty picom; do
  [ -e "$CFG/$d" ] && mv "$CFG/$d" "$CFG/$d.bak-$STAMP"
  cp -r "$REPO/config/$d" "$CFG/$d"
done
chmod +x "$CFG"/i3/*.sh "$CFG"/i3/lock.py "$CFG"/polybar/*.sh

say "Wallpaper e tela de bloqueio..."
if [ -f "$WP" ]; then
  cp "$WP" "$CFG/i3/wallpaper.png"
else
  convert -size 1920x1080 gradient:'#24382f-#1b2a26' "$CFG/i3/wallpaper.png" 2>/dev/null \
    || magick -size 1920x1080 gradient:'#24382f-#1b2a26' "$CFG/i3/wallpaper.png"
fi
[ -f "$LOCKIMG" ] && cp "$LOCKIMG" "$CFG/i3/lock-photo.jpg"

if [ -n "$KBL" ]; then
  if [ "$KBL" = "br" ]; then ARGS="-model abnt2 -layout br"; else ARGS="-layout $KBL"; fi
  sed -i "s|^# KBD_PLACEHOLDER|exec_always --no-startup-id setxkbmap $ARGS|" "$CFG/i3/config"
fi

say "Configurando a dock (Plank)..."
THEME="$HOME/.local/share/plank/themes/Maomao"
rm -rf "$THEME"; mkdir -p "$THEME"
cp /usr/share/plank/themes/Default/dock.theme "$THEME/dock.theme"
sed -i \
 -e 's/^TopRoundness=.*/TopRoundness=14/' -e 's/^BottomRoundness=.*/BottomRoundness=14/' \
 -e 's/^LineWidth=.*/LineWidth=0/' \
 -e 's/^OuterStrokeColor=.*/OuterStrokeColor=0;;0;;0;;0/' \
 -e 's/^InnerStrokeColor=.*/InnerStrokeColor=0;;0;;0;;0/' \
 -e 's/^FillStartColor=.*/FillStartColor=0;;0;;0;;0/' \
 -e 's/^FillEndColor=.*/FillEndColor=0;;0;;0;;0/' \
 -e 's/^GlowSize=.*/GlowSize=0/' -e 's/^IconShadowSize=.*/IconShadowSize=0/' \
 -e 's/^TopPadding=.*/TopPadding=0/' -e 's/^BottomPadding=.*/BottomPadding=-12/' \
 -e 's/^HorizPadding=.*/HorizPadding=8/' "$THEME/dock.theme"

L="$HOME/.config/plank/dock1/launchers"
rm -rf "$L"; mkdir -p "$L"
n=0
for app in kitty dolphin firefox discord spotify sober; do
  f=$(find /usr/share/applications /var/lib/flatpak/exports/share/applications \
        ~/.local/share/flatpak/exports/share/applications ~/.local/share/applications \
        -iname "*$app*.desktop" 2>/dev/null | head -1)
  if [ -n "$f" ]; then
    n=$((n+1))
    printf '[PlankDockItemPreferences]\nLauncher=file://%s\n' "$f" > "$L/$n-$app.dockitem"
  fi
done
D=/net/launchpad/plank/docks/dock1
{
  dconf write $D/theme "'Maomao'"
  dconf write $D/position "'bottom'"
  dconf write $D/alignment "'center'"
  dconf write $D/items-alignment "'center'"
  dconf write $D/icon-size 47
  dconf write $D/hide-mode "'dodge-active'"
  dconf write $D/unhide-delay 150
  dconf write $D/zoom-enabled true
  dconf write $D/zoom-percent 130
  dconf write $D/dock-items "$(ls "$L" | sed "s/.*/'&'/" | paste -sd, | sed 's/^/[/;s/$/]/')"
} 2>/dev/null || echo "(aviso: não consegui gravar as opções da dock agora; rode o install.sh dentro de uma sessão gráfica)"

command -v i3-msg >/dev/null && i3-msg reload >/dev/null 2>&1 || true
echo
say "Pronto! Faça logout e escolha 'i3' na tela de login."
