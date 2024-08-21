#!/bin/sh

keyboard=(
  icon.drawing=off
  label.padding_left=10
)

sketchybar --add item keyboard right \
           --set keyboard "${keyboard[@]}" script="$PLUGIN_DIR/keyboard.sh" \
           --add event keyboard_change "AppleSelectedInputSourcesChangedNotification" \
           --subscribe keyboard keyboard_change
