# Old Era Attack · headless visual review

[Interactive comparison](index.html) · [Stereo check](test.wav)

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

## Latest check against the ten objectives

Each score column puts Gemini first and Claude second. The previous round used the stronger black scorch. The latest uses a lighter mark and exposes more texture underneath. The separate tactical UI readability scores were 8 and 7.5 in the latest round. No objective has a confirmed 8 from both.

| Objective | Previous | Latest | What still needs work |
| --- | --- | --- | --- |
| Camera and perspective | 6 / 6 | 7 / 7 | First-person foreground model looks oversized. |
| Weight and grounding | 4 / 5 | 5 / 5 | Hoof contact is difficult to see on steep grades. The fixed grid exaggerates stiffness. |
| Hit feedback | 5 / 5 | 5 / 6 | Sparks read. Reactions need to be visible at command scale and checked in motion. |
| Terrain and water | 5 / 5 | 7 / 5.5 | The stream reads better. Summit silhouette and distant ridges are still too smooth. |
| Spatial audio and footfalls | Unrated | Unrated | Stereo checks below. Tracks are hard to see in these views. |
| Construction | 7 / 7 | 7 / 7 | Frame and supplies read well. Soil disruption and active work are hard to see. |
| Impact marks | 5 / 4 | 4 / 3 | Dark mark looked like a splat. Light mark reads as smoke. Separate ground disruption from airborne particles. |
| Atmosphere and lighting | 7 / 6 | 7 / 6 | Daytime lantern brightness and low-detail horizon conflict with daylight. |
| Commands | 7 / 7 | 8 / 7 | Crowded rings and health bars obscure units. |
| Match ending | 6 / 8 | 6 / 8 | Readable outcome, limited view of the final battlefield. |

The most consistent improvement in the last two reviews was overhead depth. Both reviewers raised it from 5 to 6. Neither found first person or the summit convincing. Some suggested effects already exist in code, including ground marks and slope adjustment. The test is whether players see them. These scores give no credit for implementation alone.

## What changed in the game

- Camera motion now damps small vertical changes. Hero follow is closer, and the command camera tilts more to show the fronts of buildings.
- Troops share a ground contact batch. The summit surface, mouse picking and contact patches follow the same folds. Close mounts adjust each lower leg independently after the stride animation. Distant batches keep body tilt.
- Impacts now include radial reactions, ballistic fragments, light and cooling residues. Nearby footfalls can leave impressions. Terrain shading handles the four newest scars and preserves the underlying surface.
- Field grass, banks, water reflections, distance haze, foliage visibility, castle finishes and construction stages changed. The scaffold scene uses partial roof framing, building material piles and less grass through the site.
- Footfalls alternate accents. The combat mix responds to distance and direction. The command path, order indicators, match result and victory artwork changed.

## Verification

Eight native Godot headless suites passed 1,065 checks. Graphics had 476, motion 145, King UI 50, arcana 28, RTS 106, squad 39, sound 57 and map 164. Checks include the summit height bounds, fog visibility, independent leg adjustment and reset, command input and spatial panning. The edited scripts passed lint and the tracked diff passed whitespace checks.

The [stereo capture](test.wav) runs for 13.93 seconds. The [measurements](audio_stats.txt) put the peak at −12.44 dBFS. When the camera bearing flips, the first sound favors the right channel by 5.06 dB and the second favors the left by 5.07 dB. The [measurement script](verify_audio.py) uses the observed cue windows in this specific recording. This verifies panning and headroom. It cannot establish how believable the mix sounds.

The final [CPU benchmark](bench9isolated.log) averaged 3.16, 2.19 and 4.48 ms per update for first person, hero and command. A [run during capture](bench9.log) was slower at 5.04, 3.71 and 6.87 ms. Both matched the [previous simulation hashes](bench6.log). Native headless mode does not measure rendered FPS. The browser used software WebGL with a dummy audio driver and a separate Godot audio capture. The native runner printed a system certificate warning, and WebGL warned about unsupported sample playback.

The [capture scene](view.gd) stages positions, construction progress, a command and the end condition. It moves troops by script to expose the ground under a hit. A still cannot show the full gait, response time, flinch, sound or duration of an effect. The castle scene and the construction scene cover different buildings. The gallery uses the actual game renderer, with no paint-over.
