# Veyra realism review archive

Use [the alpine target and current captures](../references/README.md) for visual decisions. The scoring below belongs to an earlier build.

Use the same five views and a fixed motion sequence at 1440×900. Score each row once, with no partial points. Mark a row failed if the required detail cannot be verified. The goal is eight passes. This is a reproducible art-direction review, not a validated perceptual metric or an independent player rating.

| # | Pass criterion | Evidence |
|---|---|---|
| 1 | Both eyes sit under a brow with a visible lid, iris, slit and highlight | Portrait and front |
| 2 | Teeth emerge from continuous gum lines, with tapered canines and visible tongue | Portrait and open jaw |
| 3 | Swept horns taper continuously without stacked cylinder steps and show a root-to-tip transition | Portrait |
| 4 | Throat plates follow the neck, visibly overlapping or separated by shaded folds | Front and side |
| 5 | Torso and limbs carry through to grounded feet without detached joints or sliding toes | Full body and motion |
| 6 | Wing membranes have visible tension between fingers, thinning edges and branching veins | Full body and side |
| 7 | Scales break up the hide at two distinct sizes, with recessed seams and no obvious texture borders | Portrait and side |
| 8 | Recesses darken at contact, while eye, horn and skin show distinct light response | Portrait and full body |
| 9 | Breathing moves the chest, neck and head together, the jaw opens and the fire origin follows it | Motion and rig checks |
| 10 | Wing tips lag the shoulders, the tail flexes along its length and the eyes blink | Motion and rig checks |

Technical gates for the whole review include clean Godot shader compilation, unchanged combat tests, a readable low-preset silhouette and no additional mesh draws per animal. These carry no art points.

## Result · 8/10

[Matched motion, original on the left and revision on the right](motion.mp4) · [Portrait comparison](comparison.webp)

| View | Original | Revision |
|---|---|---|
| Ground camera | [Full body](before-full.webp) | [Full body](latest-full.webp) |
| Head detail | [Portrait](before-portrait.webp) | [Portrait](latest-portrait.webp) |
| Profile | [Side](before-side.webp) | [Side](latest-side.webp) |
| Charging breath | [Front](before-front.webp) | [Front](latest-front.webp) |
| Low preset | [Potato](before-potato.webp) | [Potato](latest-potato.webp) |

| Check | Decision | Observation |
|---|---|---|
| 1 | Pass | Both eyes show dark slits, amber irises and catchlights in the front view. The portrait shows the raised lid. |
| 2 | Pass | The upper and lower arcs have gum tissue around the fang roots. The open jaw exposes the grooved tongue. Tooth spacing still looks regular. |
| 3 | Pass | The old stack of discrete rings is replaced by a continuous ridged sweep from dark keratin to ivory tips. |
| 4 | Pass | Thirteen fitted plates follow the curve of the throat. Their even spacing remains stylized. |
| 5 | Pass | Both forefeet stay planted across the last 60 frames. The legs join the remeshed torso without visible separation. |
| 6 | Withheld | Fine branching vessels are visible at full resolution, but the trailing border still reads as a dark band of uniform thickness. |
| 7 | Pass | Larger fitted cheek and shoulder scales overlap smaller relief scales. Neither profile shows an obvious projection seam. |
| 8 | Pass | Baked shading separates the horn roots, eye sockets and scale seams. The eye has a small bright reflection and the horns have a broader sheen. |
| 9 | Pass | Chest expansion, shoulder lift and neck displacement follow the breath. Jaw excursion exceeds 15 degrees. Rig tests verify that the particle origin moves with the head. |
| 10 | Withheld | The blink and shoulder movement are visible. The phase input advances, but the torso obscures too much of the tail to verify the full wave in these views. |

## Reproduction and measurements

Run these commands from the project root with Godot 4.7.2, FFmpeg and NumPy available.

```sh
godot --resolution 1440x900 --fixed-fps 30 --script tools/render_veyra.gd -- motion
python3 art/dragon/review/measure.py
godot --headless --script tests/test_graphics.gd
godot --headless --script tests/test_dragon.gd
```

The capture script writes the current build to `.tmp/scale-review/latest/`. The originals above were captured before editing the model. The camera cuts from portrait to full body at frame 90. The clip has 150 frames at 30 fps with no HUD. Stills use the Ultra preset except for the Potato comparison. The review uses scripted encounter poses, not live combat. The video combines the original PNG sequence and revised quality-98 JPEG sequence. Pixel checks use the revised frames before video compression.

* Both forefoot crops showed **0 pixels** of displacement at whole-pixel resolution over frames 90–149. The measurement searches six pixels in each direction and does not rule out subpixel sliding.
* In the eye crop, amber pixel counts fell from **128** at frame 20 to **20** at frame 28 and recovered to **108** at frame 36. This measures occlusion during the blink.
* The model grew from **31,390 to 43,184 triangles** per animal (+37.6%). Both versions use five single-surface mesh parts. Hatchlings share geometry. This is a geometry count, not a GPU timing comparison. No other entry in the exported mesh library changed.
* The OpenGL captures completed without shader errors. The low preset preserves the wing, limb and horn silhouettes. Graphics, dragon, map, scouting, fight and authority tests passed.
