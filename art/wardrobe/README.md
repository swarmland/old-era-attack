# Old Era Attack character materials

ImageGen created the [concept sheets](../court/) and four runtime atlases. The concept art stays outside the rendering pipeline. The editable geometry comes from `art/forge.py` and the game loads the exported `kit.json`. Material projection and blinking run in Godot's `enamel.gdshader`. Blender shows base pigments.

| UV2.y on playable characters | Sheet | Upper left | Upper right | Lower left | Lower right |
| --- | --- | --- | --- | --- | --- |
| −1 through −4 | materials.png | Mail | Brocade | Leather | Steel |
| −5 through −8 | faces.png or veterans.png | Human | Elf | Dwarf | Orc |

Skin alpha 0.961 selects the veteran portraits and 0.97 selects the original faces. Both use the same eye pivots. The 4 × 4 court.png sheet uses −10 through −25 in row order. The first two rows carry warrior and mage heraldry. The third supplies velvet, ermine, damask and linen. The last contains steel, repoussé, leather and mail. Source pigments in the Blender generator match the COURT array in world.gd. Motion still uses the original cape and leg weights.

Run `godot --resolution 1440x810 --script tools/render_cast.gd -- details portraits` for 14 close-ups in `.tmp/cast/details`. Run `godot --resolution 1440x810 --script tools/render_cast.gd -- final` for the seven full groups. The [gallery](../cast/index.html) compares the original 90826de checkout with this pass in the same lighting.

The swatch keys in `world.gd` refer to source pigments before lineage recoloring. Keep UV2.x for baked shadows and UV for cape and hem motion. The face projection assumes a rest eye height of 1.6589 and a half eye spacing of 0.0381 game units. If proportions change, check the blink and portrait projection together. For a visual check run Godot with `--resolution 1440x900 --script tools/render_cast.gd -- review warriors wizards kings shooters` and inspect `.tmp/cast/review`.
