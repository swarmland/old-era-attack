# Shooter art

`arc.gd` builds nine sets of equipment. The body of each prop comes first, then the first-person glove and burst. Mark the boundary with `grip_start` before adding hand geometry. The world model keeps only the first section so each character can use its own rigged hands. The two views share the lineage colors in `arc_finish.gdshaderinc`.

## Updating the art

Run from the repository root with Godot 4.7 and Python with NumPy.

```sh
python3 art/bake_etching.py
godot --headless --script bake_arc.gd
godot --headless --script test_graphics.gd
godot --headless --script test_champion.gd
```

The Python step generates the two tileable relief maps. In `art/surfaces/chased.png` the channels store tarnish, fine grain, scratches and leather relief. In `scroll.png` they store the gilt mask, embossed height and cut border. High and Ultra use both maps and the valley panorama. Lower settings retain geometry, vertex shading, lineage color, motion and the core flash.

Rebake `arc.shade` whenever the geometry or vertex order changes. The baker traces 32 samples per vertex against each assembled prop. Each slot stores a little-endian vertex count followed by one visibility byte per indexed vertex. Include the raw `.shade` file when packaging. The client falls back to full visibility if the file is missing or a slot count is stale.

## Visual review

```sh
godot --resolution 1440x900 --script render_shooter.gd -- shooter_ultra
godot --resolution 1440x900 --script render_shooter.gd -- shooter_low potato
```

Review the PNGs in `.tmp/visual/shooter_ultra` and `.tmp/visual/shooter_low`. The script stages the same game scene with all nine slots, match HUD, sprint, focus and recharge poses, three lineages, and a sample of equipment changes on a third-person rig. Water, wind and cloud motion use live shader time.

## Armory thumbnails

Run `godot --script bake_armory.gd` from the repository root with a display after changing the carried models. This renders the nine game meshes into `ui/armory.webp` in slot order. The shop reuses the same sheet for the item cards and the larger inspection panel. No additional 3D cameras run in a match.
