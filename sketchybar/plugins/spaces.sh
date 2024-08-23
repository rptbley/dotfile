#!/usr/bin/env bash

space_id=$1

app_icons=""
while IFS= read -r line; do
  app_icons+="$(~/.config/sketchybar/plugins/icon_map_fn.sh "$line") "
done <<< "$(aerospace list-windows --workspace $space_id --format "%{app-name}")"

if [ "$1" = "$FOCUSED_WORKSPACE" ]; then
    sketchybar --set $NAME background.drawing=on \
                           background.color=0xffca9ee6 \
                           label.drawing=on \
                           label.font="sketchybar-app-font:Regular:17.0" \
                           label.color=0xff232634 \
                           label="$app_icons" \
                           icon.color=0xff232634
else
    sketchybar --set $NAME background.drawing=off \
                           label.drawing=off \
                           icon.color=0xff9da9a0
fi
