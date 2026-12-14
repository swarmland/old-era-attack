#!/bin/zsh
cd "${0:A:h}"
for godot in /Applications/Godot-4.7.2.app/Contents/MacOS/Godot /Applications/Godot.app/Contents/MacOS/Godot; do
  if [[ -x "$godot" ]]; then
    exec "$godot" --path "$PWD" "$@"
  fi
done
exec godot --path "$PWD" "$@"
