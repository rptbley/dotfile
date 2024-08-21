#!/bin/sh

clock=(
  update_freq=1
  icon=
)

sketchybar --add item clock right \
           --set clock "${clock[@]}" script="$PLUGIN_DIR/clock.sh"
