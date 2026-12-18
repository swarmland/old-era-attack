# Old Era Attack characters

[Open the gallery](../cast/index.html) for Godot lineups, individual portraits and the original ImageGen studies. Meshy generated and rigged the original 23 GLBs from their matching reference PNGs. The three royal guards combine parts from these models. The sea lion is the shield enamel.

## Runtime

The source launcher reads self-contained GLBs with GLTFDocument. Include the GLBs, .shade files and .lod files as raw assets when packaging. The game runs offline. Meshes and materials for carried objects are shared across actors. Each instance owns its skeleton and motion state.

The 14 hero models cover four fighters, four casters, three monarchs and three shooters. Guard, Warden, Tidecaller, treant and golem represent the five camp designs. Soldier, archer and villager supply the foot troops and workers. Cavalry and scouts mount the soldier and archer on the horse. The two banners use shader dyes. Veyra and the hatchlings retain their separate jaw, neck and wing controller.

## Royal guards and shading

[Inspect the guards](../cast/index.html#household) on Potato and Ultra. Each guard uses a separate head surface on the torso skeleton, sharing its animation clips and skin. The Human Lionguard combines King and Vanguard, the Elf Dawnwatch combines Guard and Sun Knight, and the Dwarf Sunforge combines Stonewarden and Warden. Potato reuses the soldier rig. Automatic changes to the rendering budget keep the selected model.

The Blender bake samples 20 rays per vertex out to 17 cm and saves one byte per vertex. Godot attaches the result to the mesh before caching the scene. Missing or mismatched vertex counts fall back to the original lighting. Regenerate the bake after changing geometry, even when the vertex count stays the same.

## Rebuild

Run from the project root. The packaged GLBs already include the clips. Repacking a changed humanoid requires the original rig and matching walk and run armature files from the same generation. Set the output name to match the model. The hand correction is applied once during packing.

```sh
python3 art/pack_champion.py rig.glb walking.glb running.glb art/champions/soldier.glb
godot --headless --script tools/bake_formation.gd
godot --headless --script tests/test_champion.gd
godot --headless --script tests/test_motion.gd
```

The horse uses the unmodified quadruped rig. Its supplied animation files contained no tracks. The steed controller drives diagonal pairs and rider bounce. Bake again after changing troop skins, held objects, or the mounted pose. This generates four indexed vertex-colour meshes for distant formations.

Rebuild the royal guards with Python 3.10+ and ImageMagick 7 after changing their source GLBs. Bake all characters using Blender in background mode. Append `-- lionguard dawnwatch sunforge` to the Blender command for just the guards.

```sh
python3 art/pack_household.py
blender --background --factory-startup --python-exit-code 1 --python art/bake_cast.py
godot --headless --script tests/test_champion.gd
godot --headless --script tests/test_graphics.gd
```

## Review

```sh
godot --windowed --resolution 1440x810 --script tools/render_cast.gd -- latest
godot --windowed --resolution 1440x810 --script tools/render_cast.gd -- latest portraits
godot --windowed --resolution 1440x810 --script tools/render_cast.gd -- latest distance
godot --windowed --resolution 1440x810 --script tools/render_cast.gd -- motion reel
ffmpeg -framerate 30 -i .tmp/cast/motion/%04d.jpg -c:v libx264 -crf 16 -pix_fmt yuv420p -movflags +faststart Crownfall-Cast.mp4
```

The reel uses the in-game renderer and scripted movement on a review stage. Use the regular launcher for actual play. Character faces are static, garments use skeletal weights and the hands have fixed grips. Check intersections around the cuffs, split skirts and saddle when changing animations.
