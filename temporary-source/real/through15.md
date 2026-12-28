# Old Era Attack · headless visual review

[Compare the eight scenes](index.html) · [Inspect nine impact frames](sequence.html) · [Stereo check](test.wav)

The target is 8/10 from each independent reviewer. The ten review topics were reconstructed from the earlier implementation and tests. Separate Gemini 4 Neon High and Claude Opus 5.5 High sessions in Antigravity inspected identical copies of eight PNGs per round. They did not see each other's comments or the threshold. The numbers are subjective, and a half point by itself is weak evidence.

## Photographic plausibility

The three numbers in each cell are first person, following hero and overhead command. The initial assessment mixed earlier gameplay footage and asset studies. Subsequent rounds used staged Godot WebGL captures at 1152 × 720. The locations stayed fixed, although the staging, movement, camera distance and combat sequence evolved. Comparisons cannot establish hardware performance or the quality of motion.

| Round | Gemini | Claude |
| --- | --- | --- |
| Initial assessment | [3 views · 4 / 3.5 / 3](../realism-check/gemini.md) | [3 / 2 / 3](../realism-check/claude.md) |
| Troop shadows and terrain | [4.5 / 5.5 / 6.5](p2a.md) | [5 / 5.5 / 4.5](p2b.md) |
| Framing, ground marks and riverbanks | [4 / 5 / 4](p3a.md) | [5 / 5.5 / 5](p3b.md) |
| Rock scatter, foreground foliage and regicide | [4.5 / 5 / 6](p4a.md) | [5 / 5 / 6](p4b.md) |
| Ground shading and mount alignment | [5 / 6 / 6.5](p5a.md) | [5 / 6 / 4.5](p5b.md) |
| Broken ground, cooling fragments and char | [5 / 6 / 5](p6a.md) | [5 / 6 / 5](p6b.md) |
| Lower command camera, water, haze and individual hoof placement | [5 / 6 / 6](p9a.md) | [4.5 / 5.5 / 6](p9b.md) |
| Soil fragments, trampled grass, hoofprints and daylight glass | [5 / 6 / 5.5](p10a.md) | [6 / 6.5 / 5](p10b.md) |
| Road continuity and raised grass | [5 / 6 / 5](p11a.md) | [5 / 5.5 / 4.5](p11b.md) |
| Road lighting and torn soil | [5 / 6 / 6.5](p12a.md) | [5 / 5.5 / 5](p12b.md) |
| Cold ash, tread shapes and stone dust | [5 / 6 / 6](p13a.md) | [5 / 6 / 4–5](p13b.md) |
| Grass compression and scuffs | [5 / 6 / 5](p14a.md) | [5 / 6 / 5](p14b.md) |
| Mounted reaction | [5.5 / 6 / 6](p15a.md) | [5 / 6 / 6](p15b.md) |

## All ten objectives

The latest eight-scene reviews gave tactical readability 8 and 7. No objective has a confirmed 8 from both in this round. Each pair below lists Gemini first and Claude second. Earlier ratings varied between runs even on nearly identical scenes.

| Objective | Grass compression | Mounted reaction | Remaining issue |
| --- | --- | --- | --- |
| Camera and perspective | 6 / 6 | 7 / 7 | First-person foreground and abrupt horizon |
| Weight and grounding | 5 / 6 | 5 / 5 | Stiff ranks, weak footing on inclines |
| Hit feedback | 5 / 5 | 6 / 6 | Poses hard to read behind the flash |
| Terrain and water | 6 / 6 | 5.5 / 5 | Summit shape and stretched dirt |
| Spatial audio and footfalls | Unrated | Unrated | See sequence scores and audio measurements below |
| Construction | 7 / 7 | 7 / 6 | Limited activity around the builder |
| Impact marks | 5 / 5 | 6 / 6 | Flat scorch surface |
| Atmosphere and lighting | 7 / 6 | 6.5 / 6 | Foreground and environment lighting differ |
| Commands | 8 / 7 | 8 / 7 | Selection rings hide crowded units |
| Match ending | 6 / 8 | 6.5 / 8 panel, 4 world | Little change on the battlefield |

## Independent sequence checks

The numbers in each cell are Gemini and Claude. The closer camera exposed problems the full scenes missed.

| Movement run | Grounding | Hit response | Visible footfalls | Lasting marks |
| --- | --- | --- | --- | --- |
| Original scripted paths · [Gemini](timingA.md) / [Claude](timingB.md) | 4 / 4 | 3 / 5 | 3 / 3 | 2 / 2 |
| Cold ash · [Gemini](seq13A.md) / [Claude](seq13B.md) | 4 / 4 | 3 / 5 | 1 / 1 | 4 / 6 |
| Grass compression · [Gemini](seq14a.md) / [Claude](seq14b.md) | 4 / 4 | 3 / 5 | 4 / 1 | 5 / 5 |
| Game movement and mounted reaction · [Gemini](seq15a.md) / [Claude](seq15b.md) | 5 / 5 | 3 / 4 | 4 / 2 | 6 / 5 |

Both reviewers saw the mark at ten seconds. The remaining complaints were its flat appearance and the lack of change after four seconds. Neither reviewer consistently saw the mounted reaction through the crowd and flash. The movement tests verify the forequarters lift around the rear hooves and settle, but this change still fails the visual test. Dust appears speckled, and the overlapping groups obscure individual steps.

## How to interpret the movement checks

The [nine-frame viewer](sequence.html) shows three runs at matching simulation times. The camera is closer than the standard command camera and the HUD is hidden. The two scripted runs move troops directly through coordinates. Only those two isolate the grass change. The [latest run](walk.gd) uses the game’s movement, pathfinding and collision handling toward staged destinations. It also includes a mounted reaction to heavy damage. Different paths make its scores unsuitable for measuring the isolated effect of a single change.

The [original sequence](sequence10.log) had an active mark at eight seconds. Both reviewers thought the ground looked clean then. A later build separates ember light from the ash and retains cold char for up to 24 seconds. In the [latest capture](walk15.log), the camera samples through 10.08 seconds. Automated checks cover recovery beyond that. The 256 × 256 pressure field covers 48 metres around the camera, with no more than 52 visible tracks on Ultra. Both grass distances and the ground use the same texture.

The first-person log confirms all three foreground assets loaded. The appearance of the models is still a concern. A single-scene summit preview logged a worker allocation error at shutdown. The full [gameplay run](pass15.log) and [movement run](walk15.log) completed without that error.

## What changed in the game

- Camera motion now damps small vertical changes. Hero follow is closer, and the command camera tilts more to show the fronts of buildings.
- Troops share a ground contact batch. The summit surface, mouse picking and contact patches follow the same folds. Close mounts adjust each lower leg independently after the stride animation. Distant batches keep body tilt.
- Impacts now include radial reactions, ballistic fragments, light and cooling residues. Nearby footfalls can leave impressions. Terrain shading handles the four newest scars and preserves the underlying surface.
- Field grass, banks, water reflections, distance haze, foliage visibility, castle finishes and construction stages changed. The scaffold scene uses partial roof framing, building material piles and less grass through the site.
- Footfalls alternate accents. The combat mix responds to distance and direction. The command path, order indicators, match result and victory artwork changed.

## Verification

Eight native Godot headless suites passed 1,090 checks. Graphics had 496, motion 150, King UI 50, arcana 28, RTS 106, squad 39, sound 57 and map 164. Checks include the summit height bounds, fog visibility, independent leg adjustment and reset, command input and spatial panning. The edited scripts passed lint and the tracked diff passed whitespace checks.

The [stereo capture](test.wav) runs for 13.93 seconds. The [measurements](audio_stats.txt) put the peak at −12.44 dBFS. When the camera bearing flips, the first sound favors the right channel by 5.06 dB and the second favors the left by 5.07 dB. The [measurement script](verify_audio.py) uses the observed cue windows in this specific recording. This verifies panning and headroom. It cannot establish how believable the mix sounds.

The [latest CPU benchmark](bench15.log) averaged 2.54, 2.27 and 4.12 ms per update for first person, hero and command. An earlier [run during capture](bench9.log) was slower at 5.04, 3.71 and 6.87 ms. Both matched the [previous simulation hashes](bench6.log). Native headless mode does not measure rendered FPS. The browser used software WebGL with a dummy audio driver and a separate Godot audio capture. The native runner printed a system certificate warning, and WebGL warned about unsupported sample playback.

The [capture scene](view.gd) stages positions, construction progress, a command and the end condition. It moves troops by script to expose the ground under a hit. A still cannot show the full gait, response time, flinch, sound or duration of an effect. The castle scene and the construction scene cover different buildings. The gallery uses the actual game renderer, with no paint-over.
