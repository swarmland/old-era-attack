# Crownfall characters

[Open the gallery](../cast/index.html) for Godot lineups, individual portraits and the original ImageGen studies. Each GLB here has a matching reference PNG. Meshy generated the models and rigged them from those studies. The sea lion is the shield enamel.

## Runtime

The source launcher reads self-contained GLBs with GLTFDocument. Include the original GLBs and .lod files as raw assets when packaging. The game runs offline. Meshes and materials for carried objects are shared across actors. Each instance owns its skeleton and motion state.

The 14 hero models cover four fighters, four casters, three monarchs and three shooters. Guard, Warden, Tidecaller, treant and golem represent the five camp designs. Soldier, archer and villager supply the foot troops and workers. Cavalry and scouts mount the soldier and archer on the horse. The two banners use shader dyes. Veyra and the hatchlings retain their separate jaw, neck and wing controller.

## Rebuild

Run from the project root. The packaged GLBs already include the clips. Repacking a changed humanoid requires the original rig and matching walk and run armature files from the same generation. Set the output name to match the model. The hand correction is applied once during packing.

```sh
python3 art/pack_champion.py rig.glb walking.glb running.glb art/champions/soldier.glb
godot --headless --script bake_formation.gd
godot --headless --script test_champion.gd
godot --headless --script test_motion.gd
```

The horse uses the unmodified quadruped rig. Its supplied animation files contained no tracks. The steed controller drives diagonal pairs and rider bounce. Bake again after changing troop skins, held objects, or the mounted pose. This generates four indexed vertex-colour meshes for distant formations.

## Review

```sh
godot --windowed --resolution 1440x810 --script render_cast.gd -- latest
godot --windowed --resolution 1440x810 --script render_cast.gd -- latest portraits
godot --windowed --resolution 1440x810 --script render_cast.gd -- latest distance
godot --windowed --resolution 1440x810 --script render_cast.gd -- motion reel
ffmpeg -framerate 30 -i .tmp/cast/motion/%04d.jpg -c:v libx264 -crf 16 -pix_fmt yuv420p -movflags +faststart Crownfall-Cast.mp4
```

The reel uses the in-game renderer and scripted movement on a review stage. Use the regular launcher for actual play. Character faces are static, garments use skeletal weights and the hands have fixed grips. Check intersections around the cuffs, split skirts and saddle when changing animations.
