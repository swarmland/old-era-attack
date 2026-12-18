# Old Era Attack graphics review

This pass follows [the art plan](GRAPHICS_PLAN.md). The comparisons use Godot 4.7.2 Compatibility on an Apple M5 Pro. The baseline was the working copy at the beginning of the pass, including the earlier character, animation and shop work. No unit stats, attack timings, map boundaries, collision or vision rules were changed by this pass.

## Reproduce the review

Run these from the project root with Godot on your path. The display-backed checks need a graphics driver. No server or other players are required.

```sh
godot --windowed --resolution 1440x900 --audio-driver Dummy --fixed-fps 60 --script tools/render_review.gd -- ultra route
godot --windowed --resolution 1440x900 --audio-driver Dummy --fixed-fps 60 --script tools/benchmark.gd -- ultra review storm
godot --windowed --resolution 1440x900 --audio-driver Dummy --fixed-fps 60 --script tools/benchmark.gd -- ultra review storm pan muster
godot --headless --script tools/benchmark.gd -- muster
python3 run_graphics.py --route --seconds 3600 --resolution 1440x900
python3 run_graphics.py --cycle --tier potato --seconds 3600 --resolution 1280x720
python3 run_graphics.py --cycle --client --adaptive --tier ultra --seconds 3600
godot --headless --script tests/test_champion.gd -- endurance
```

The first command saves 20 staged images in `.tmp/review/`. Preserve a copy outside that folder before changing the build. Compare matching filenames. The simulation is held for these views. Shader time can change wind, glints and water. The route test in the Python launcher is a different test. It exercises the render path without saving any frames. It moves the actors through six locations over 72 seconds, changes presets and lineages every lap, and reruns the same actions with each camera. The separate bot cycle follows the actual match and starts a new one after victory. The simulated client projects one team's snapshots at 4.6× simulation speed and deliberately drops updates. Its frame rate includes the cost of running the host locally.

## Technical changes

- The castle and bridge use aligned color, height and normal data baked from the same Blender geometry. See [surface sources and bake commands](art/surfaces/README.md).
- The den and reflected mountain rays share a new elevation map. The sky, water and metals use the same cylindrical skyline. The coastline, road and planting masks still follow the existing map.
- The sea filters wave slopes according to the area covered by a screen pixel. Ripples on nearby hulls remain visible as the distant banding fades. Reflection refinement now retains the coordinates and depth of the last confirmed intersection. Orthographic cameras use their fixed pixel scale for contact shading.
- Character atlases have mipmaps. Crowd maps are capped at 1,024 pixels and Potato character maps at 512. A single worker decodes one embedded GLB image at a time during explicit tier changes. The main thread commits completed images, leaving the old material visible until the replacement is ready. Automatic detail reduction leaves texture resolution alone.
- Hero boot shadows follow the animated ankles. Wizard casts have a hold, release and cancellation pose. The Warrior braces while guarding. The new equipment and cast poses are presentation only.
- Adaptive quality accumulates time under 20 ms, subtracting three times the duration of each slower frame. A short failed recovery raises the next recovery threshold, up to 32 seconds. Explicit preset changes reset this history.
- The review benchmark draws every frame, warms up for 90 frames and measures 300. Compare three runs per preset with and without `pan`. The report uses the median of each metric across those runs. The `muster` stress fixture fills both sides to the population cap, counting existing workers and occupied towers. Both benchmarks include all heroes. The river crossing is an intentionally dense staging area.


## Matched measurements

Godot 4.7.2 Compatibility, Apple M5 Pro, 1440 × 900, fixed presets. Times are **mean / p95 / p99 in milliseconds**. Lower is better. The 64-troop test adds 48 effects every eight frames. Each of the last two rows is a single moving stress run with 90 residents per side, so treat differences on those rows as preliminary. The reported memory is Godot's video memory monitor in MiB, sampled after each scene. It includes shared assets loaded for earlier views.

| View | Preset | Before | After | Draws before → after | MiB before → after |
| --- | --- | ---: | ---: | ---: | ---: |
| Wizard fixed | Ultra | 10.74 / 13.91 / 15.85 | 11.76 / 14.91 / 16.52 | 275 → 276 | 1696 → 1461 |
| Wizard fixed | Potato | 8.79 / 12.14 / 12.80 | 8.59 / 11.91 / 14.15 | 178 → 177 | 1324 → 519 |
| Army fixed | Ultra | 12.07 / 18.88 / 20.77 | 12.88 / 20.70 / 22.86 | 501 → 501 | 1845 → 1574 |
| Army fixed | Potato | 11.38 / 17.62 / 19.56 | 10.79 / 18.40 / 20.12 | 366 → 366 | 1473 → 623 |
| Wizard moving | Ultra | 10.39 / 13.78 / 15.03 | 11.90 / 15.97 / 17.43 | 275 → 276 | 1696 → 1461 |
| Wizard moving | Potato | 8.54 / 11.56 / 13.66 | 9.04 / 13.58 / 15.93 | 177 → 177 | 1324 → 519 |
| Army moving | Ultra | 14.15 / 20.38 / 22.77 | 15.03 / 22.00 / 24.28 | 503 → 500 | 1845 → 1574 |
| Army moving | Potato | 11.80 / 17.13 / 18.57 | 13.04 / 20.36 / 24.69 | 363 → 363 | 1473 → 623 |
| Full population | Ultra | 27.28 / 46.49 / 51.15 | 23.80 / 38.02 / 41.33 | 722 → 721 | 1950 → 1678 |
| Full population | Potato | 23.27 / 38.67 / 41.91 | 20.69 / 34.81 / 36.55 | 528 → 525 | 1578 → 727 |

All paired simulation hashes matched and all fixed tests recorded zero tier changes. The two Ultra Wizard cases and the stationary Potato Wizard met the plan's p95 ceilings. The moving Potato Wizard and all four standard army cases exceeded them. The moving Potato army p95 readings were 28.76, 19.26 and 20.36 ms. The preceding batch, before the last water and shading edits, had a 17.91 ms median on that scene. Potato disables the changed post-processing pass, so there is substantial run-to-run variability. Keep the slower final result for planning.

At full population on Ultra the CPU main update averaged 21.59 ms on frames with a simulation tick and 3.60 ms between ticks. Potato measured 21.50 and 3.48 ms respectively. These include scene updates and exclude the forced draw. Profiling the simulation tick is the next step for crowded fights. Reducing only texture detail has a much larger impact on memory than on these spikes.

The separate headless full-population test measured 11.03 / 16.64 / 21.27 ms per simulation tick (median across three runs of 300 ticks). All three produced state hash 1080870105. Godot logged a macOS system certificate lookup error in the sandbox. The test runs locally without network access and all three processes exited successfully.

## Stability and remaining work

The following local tests ran at different stages of this pass. A 60 fps cap was in effect for the live graphics checks. Their frame counts include the cost of the HUD, camera changes and scene resets.

- A 1280 × 720 fixed Potato cycle rendered 215,191 frames in an hour, including a complete match and restart. This ran on the same Mac as the Ultra tests.
- A 1920 × 1080 adaptive cycle rendered 214,044 frames in an hour, including a complete match and restart. All 119 periodic samples reported Ultra and zero orphan nodes. This preceded the last water and contact-shading changes. A restart loaded additional appearances into the model cache. A separate series of 24 resets stabilized once the appearances had loaded.
- Accelerated client tests covered five complete matches per run. After the recovery change, 45 of 119 checkpoints showed Ultra, up from 3. Overall frame counts were lower on the second run and the machine had an interruption. This demonstrates recovery under load. It does not establish a speedup or predict network performance.
- The first one-hour staged cycle covered 50 laps and 214,454 frames. The revised route offsets the lineage rotation every four laps so each appearance encounters each preset. The final 32 laps rendered 136,670 frames in 2,304 seconds. All 32 lap starts reported zero orphan nodes. The standard launcher also completed Ultra → Potato → Balanced → High → Ultra. The tests sample visible characters' hand and foot transforms every 30 frames and check the camera and draw count on every frame. Brief pixel flicker or malformed GPU triangles can escape those checks.
- The full automated suite passed 3,862 checks in 48 suites. GDScript and Python lint passed. The 20 staged comparisons use the same cameras on both sides, including four views with the HUD.

A real low-end device is still needed for the 720p target. The blinded motion review with five players remains open, so the proposed 8/10 realism score and threat recognition criteria have no measured result. The current art still uses stylized geometry, especially for distant units, ships and buildings. Bespoke architecture for each faction and a full dragon landing animation remain future work.
