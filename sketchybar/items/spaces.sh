#!/bin/sh

sketchybar --add event aerospace_workspace_change

for monitor_id in $(aerospace list-monitors --format %{monitor-id}); do
  for workspace_id in $(aerospace list-workspaces --monitor $monitor_id --empty no); do

    sketchybar --add item space.$workspace_id left \
               --subscribe space.$workspace_id aerospace_workspace_change \
               --set space.$workspace_id background.drawing=off \
                                         icon.drawing=on \
                                         icon=$workspace_id \
               click_script="aerospace workspace $workspace_id" \
               script="$PLUGIN_DIR/spaces.sh $workspace_id"

  done
done
