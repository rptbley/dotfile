#!/bin/sh

app_names=$(aerospace list-windows --workspace 2 --format " %{app-name} ")

echo "${app_names}"
