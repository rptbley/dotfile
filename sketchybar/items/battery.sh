#!/bin/sh

battery=(
  update_freq=120
  icon.color=0xffa6d189
)

sketchybar --add item battery right \
           --set battery "${battery[@]}" script="$PLUGIN_DIR/battery.sh" \
           --subscribe battery system_woke power_source_change
