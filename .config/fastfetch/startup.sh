#!/bin/bash
cols=$(tput cols)
theme=$(cat ~/.config/themes/active 2>/dev/null)

if [ "$theme" = "light" ]; then
  colors=(--color-keys "38;2;0;40;160" --color-title "38;2;120;0;90")
  img=~/.config/fastfetch/assets/enso-black-clean.png
else
  colors=()
  img=~/.config/fastfetch/assets/enso-white-clean.png
fi

w=$(( cols - 55 ))
[ "$w" -gt 30 ] && w=30

if [ "$w" -lt 14 ]; then
  fastfetch "${colors[@]}" --logo none
  exit
fi

h=$(( w / 2 ))
pad=2

# blank logo: reserves w x h cells so the info text sits beside the image
blank=$(mktemp)
for i in $(seq "$h"); do printf '%*s\n' "$w" '' ; done > "$blank"

out=$(fastfetch "${colors[@]}" --pipe false --logo "$blank" --logo-type file-raw \
        --logo-width "$w" --logo-height "$h" \
        --logo-padding-left "$pad" --logo-padding-right 2)
rm -f "$blank"
n=$(printf '%s\n' "$out" | wc -l)

printf '%s\n' "$out"

# jump back to the top of the block and paint the real image there
printf '\e7\e[%dA\r\e[%dC' "$n" "$pad"
chafa --format=sixel --size="${w}x${h}" "$img"
printf '\e8'
