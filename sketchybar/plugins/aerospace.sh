#!/usr/bin/env bash

space_id=$1
app_names=$(aerospace list-windows --workspace $space_id --format " %{app-name} ")

if [ "$1" = "$FOCUSED_WORKSPACE" ]; then
    sketchybar --set $NAME background.drawing=on \
                           background.color=0xffca9ee6 \
                           label.drawing=on \
                           label.color=0xff232634 \
                           label="$(echo $app_names)" \
                           icon.color=0xff232634
else
    sketchybar --set $NAME background.drawing=off \
                           label.drawing=off \
                           icon.color=0xff9da9a0
fi
