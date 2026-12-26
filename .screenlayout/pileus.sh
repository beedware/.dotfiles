#!/bin/sh

dpi=144
xrandr --dpi "$dpi" --output eDP --primary --mode 2240x1400 --pos 0x0 --rotate normal --scale 1x1

feh --no-fehbg --bg-scale "$HOME/.config/wallpaper/theme.jpg"

xrdb -merge <<EOF
Xft.dpi: $dpi
Xcursor.size: 36
EOF

xset s off
xset -dpms
xset s noblank

# setxkbmap gb
