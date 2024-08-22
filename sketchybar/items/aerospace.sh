#!/bin/sh

sketchybar --add event aerospace_workspace_change

declare -a workspace_ids

for monitor_id in $(aerospace list-monitors --format %{monitor-id}); do
  for workspace_id in $(aerospace list-workspaces --monitor $monitor_id --empty no); do
    workspace_ids[$workspace_id]="space.$workspace_id"

    app_names=$(aerospace list-windows --workspace $workspace_id --format " %{app-name} ")

    sketchybar --add item space.$workspace_id left \
               --subscribe space.$workspace_id aerospace_workspace_change \
               --set space.$workspace_id background.drawing=off \
                                         icon.drawing=on \
                                         icon=$workspace_id \
                                         label="$app_names" \
               click_script="aerospace workspace $workspace_id" \
               script="$PLUGIN_DIR/aerospace.sh $workspace_id"
  done
done

# sketchybar --add bracket spaces ${workspace_ids[@]}
