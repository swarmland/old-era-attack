# Equipment art

`arc.gd` builds nine sets of equipment. The body of each prop comes first, then the first-person glove and burst. Mark the boundary with `grip_start` before adding hand geometry. The world model keeps only the first section so each character can use its own rigged hands. The two views share the lineage colors in `arc_finish.gdshaderinc`.

## Meshy models

The Arc Carbine and Ember Orb replace the procedural bodies in slots 0 and 2. The Wizard and Tidecaller share the Tide Staff. The original reference art lives in `references/`. The three self-contained GLBs are ready to load directly from disk. Include them as raw files alongside `arc.shade` when packaging.

To repack the original Meshy downloads, put the three unmodified GLBs in a separate directory with the same filenames as the packed files. Run `python3 art/pack_relics.py /path/to/downloads` with NumPy and ImageMagick installed. This bakes the hand-space transforms and embeds the color, normal and packed roughness/metallic maps. The transforms and buffer layout are specific to these exports.

`relics.gd` caches each mesh per world. Camera and rig materials share the maps, with separate depth and pulse settings for the camera. The procedural assembly still supplies the animated glove, contact shading and flashes. It also supplies the entire prop when a model is missing.

## Swift pistol

Slot 4 uses the procedural mesh in `Arc.sidearm()`. The [concept image](references/swift-pistol.png) was generated with OpenAI image generation for shape and material reference. All rendered geometry is built in Godot. The mesh uses UV.x codes 11 through 14 for walnut, steel, rubbed trim and the inset stone. The camera and carried versions share the geometry up to `grip_start`. Only the camera version includes the leather glove.

On High and Ultra, the pistol uses scene lighting in addition to the reflected sky and baked contact shading. Other camera props retain their original painted response. Use the displayed slot during a swap to choose the lighting, since the simulation changes equipment before the outgoing model leaves the screen.

## Updating the procedural art

Run from the repository root with Godot 4.7 and Python with NumPy.

```sh
python3 art/bake_etching.py
godot --headless --script tools/bake_arc.gd
godot --headless --script tests/test_graphics.gd
godot --headless --script tests/test_champion.gd
```

The Python step generates the two tileable relief maps. In `art/surfaces/chased.png` the channels store tarnish, fine grain, scratches and leather relief. In `scroll.png` they store the gilt mask, embossed height and cut border. High and Ultra use both maps and the valley panorama. Lower settings retain geometry, vertex shading, lineage color, motion and the core flash.

Rebake `arc.shade` whenever the geometry or vertex order changes. The baker traces 32 samples per vertex against each assembled prop. Each slot stores a little-endian vertex count followed by one visibility byte per indexed vertex. Include the raw `.shade` file when packaging. The client falls back to full visibility if the file is missing or a slot count is stale.

## Visual review

```sh
godot --resolution 1440x900 --script tools/render_shooter.gd -- shooter_ultra
godot --resolution 1440x900 --script tools/render_shooter.gd -- shooter_low potato
```

Review the PNGs in `.tmp/visual/shooter_ultra` and `.tmp/visual/shooter_low`. The script stages the same game scene with all nine slots, match HUD, sprint, focus and recharge poses, three lineages, and a sample of equipment changes on a third-person rig. Water, wind and cloud motion use live shader time.

## Armory thumbnails

Run `godot --script tools/bake_armory.gd` from the repository root with a display after changing the carried models. This renders the nine game meshes into `ui/armory.webp` in slot order. The shop reuses the same sheet for the item cards and the larger inspection panel. No additional 3D cameras run in a match.
