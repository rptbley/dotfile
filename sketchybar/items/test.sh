#!/bin/sh

space_id=$1
app_name_from_aerospace=$(aerospace list-windows --workspace $space_id --format "%{app-name}")

app_icons=""
while IFS= read -r line; do
  app_icons+="$(~/.config/sketchybar/plugins/icon_map_fn.sh "$line")"
done <<< "$(aerospace list-windows --workspace $space_id --format "%{app-name}")"

echo $app_icons
