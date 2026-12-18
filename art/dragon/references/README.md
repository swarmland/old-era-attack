# Veyra’s visual target

[The original alpine artwork](veyra-alpine.png) is the primary reference for Veyra. It takes precedence over earlier renders and checklist scores. Keep this ImageGen concept unchanged when refreshing the Godot captures.

![Target concept of a crouching mountain dragon with copper wing membranes](veyra-alpine.png)

## What to match

1. **Weight and silhouette.** Look for a broad chest suspended between bent forelegs, a low head carried forward, spread toes bearing weight and a tapering tail that follows the ground.
2. **Wing structure.** The near wrist sits over the shoulder. Long fingers fold down the flank while the far wing rises in an arc. Keep the membrane connected to its supporting bones as the dragon opens both wings.
3. **Face.** Keep the amber eye small and recessed. Follow the brow into swept, ridged horns. At rest, the lip should cover most of the teeth. Check the jaw hinge again during a breath attack.
4. **Surface and light.** Compare the fine scales around the eye, overlapping shoulder armor, pale bronze throat plates and thin, warm wing webbing. The materials should remain distinct in shadow.

## Godot comparison

[Watch the 24-second Godot capture](../../../Crownfall-Veyra-Roost.mp4) · [Side-by-side still](roost/comparison.webp)

| Earlier alpine pass | Current build |
| --- | --- |
| ![Previous resting pose](alpine.webp) | ![Resting pose](roost/alpine.webp) |
| ![Previous player view](raid.webp) | ![Player view](roost/raid.webp) |

The two builds use the same cameras and scripted encounter state in each row. The alpine view approximates the artwork’s three-quarter angle in the game’s own den. The second row uses the Shooter camera with the HUD hidden.

[Face](roost/portrait.webp) · [Side](roost/side.webp) · [Breath pose](roost/front.webp) · [Ultra](roost/full.webp) · [Potato](roost/potato.webp)

The recording opens on the crouch and moves toward the jaw as the wings open. The second shot shows the breath attack from the other side. Both are staged in Godot. At 12 seconds the recording switches to a solo raid with scripted inputs and the normal simulation. Playback is at game speed with a mixed soundtrack.

## Model and movement

The Blender dragon has two wing shapes, Flight and Roost. Both use the same bone paths for the membrane edges and supporting digits within each pose. The exported wing vertices include the resting shape. Godot computes its normals at load time and sends both sets of data to the GPU. The head lifts before the wings fully extend. Hatchlings retain the flight shape.

The body carries the head on a thicker neck, with shorter spines and a deeper lower jaw. The wrist and knee plates follow the skin. Four contact shadows share the existing shadow plane and follow the same diagonal footfalls as the turning body. The hoard sits farther back to expose the hindquarters. The encounter rules are unchanged.

The reference still has finer creases around the mouth and more irregular leather folds. Judge those against the original at full size. Keep earlier renders for comparison and use the tests to check geometry and behavior.

## Reproduce

From the project root with a graphical Godot build, run

```sh
godot --resolution 1440x900 --fixed-fps 30 --script tools/render_veyra.gd
```

Compare `.tmp/scale-review/latest/alpine.png` and `raid.png` with the rows above. Inspect the other angles for clipping and silhouette changes. Add `-- motion` for the 150-frame attack sequence. Keep the original PNG and previous comparison images fixed.

The sculpt lives in [forge.py](../../forge.py), pose controls in [veyra.gd](../../../veyra.gd) and skin and wing deformation in [wyrm.gdshader](../../../wyrm.gdshader).

## Raid frame times

The dragon uses five mesh parts and 44,234 triangles, down from 44,328. The complete mesh kit grew by 107,827 bytes because it now includes the folded wing coordinates.

Run the four-hatchling benchmark in a graphical session with vertical sync disabled by the script.

```sh
godot --resolution 1440x900 --fixed-fps 30 --script tools/benchmark_veyra.gd
```

Local measurements used Godot 4.7.2 Compatibility on an Apple M5 Pro. Each preset had 30 warm-up frames followed by 120 timed frames. The benchmark measures the full frame during the scripted raid. The table shows the previous build once and the range of two runs with the new mesh and vertex indexing. Lower is faster.

| Preset | Earlier mean | Current mean | Earlier p95 | Current p95 |
| --- | ---: | ---: | ---: | ---: |
| Ultra | 7.43 ms | 7.54–8.53 ms | 10.05 ms | 9.71–10.83 ms |
| Potato | 3.33 ms | 5.07–5.23 ms | 4.91 ms | 6.44–6.52 ms |

Both presets stayed below a 16.67 ms frame budget at the 95th percentile on this machine. The Potato regression merits profiling on lower-end hardware. These short runs do not establish minimum hardware requirements.
