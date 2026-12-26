#!/bin/bash
# Space runs the "Preview" action from uca.xml. Thunar's own dialog refuses
# plain Space, but reads it from here. Thunar rewrites the rest of this file.
file=$(cat)
line='(gtk_accel_path "<Actions>/ThunarActions/uca-action-preview-1" "space")'
if ! grep -qxF "$line" <<<"$file"; then
    file=$(grep -vF 'uca-action-preview-1"' <<<"$file")
    file="$file"$'\n'"$line"
fi
printf '%s\n' "$file"
