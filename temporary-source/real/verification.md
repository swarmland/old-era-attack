## What changed in the game

- Camera motion now damps small vertical changes. Hero follow is closer, and the command camera tilts more to show the fronts of buildings.
- Troops share a ground contact batch. The summit surface, mouse picking and contact patches follow the same folds. Close mounts adjust each lower leg independently after the stride animation. Distant batches keep body tilt.
- Impacts now include radial reactions, ballistic fragments, light and cooling residues. Nearby footfalls can leave impressions. Terrain shading handles the four newest scars and preserves the underlying surface.
- Field grass, banks, water reflections, distance haze, foliage visibility, castle finishes and construction stages changed. The scaffold scene uses partial roof framing, building material piles and less grass through the site.
- Footfalls alternate accents. The combat mix responds to distance and direction. The command path, order indicators, match result and victory artwork changed.

## Verification

Eight native Godot headless suites passed 1,085 checks. Graphics had 493, motion 148, King UI 50, arcana 28, RTS 106, squad 39, sound 57 and map 164. Checks include the summit height bounds, fog visibility, independent leg adjustment and reset, command input and spatial panning. The edited scripts passed lint and the tracked diff passed whitespace checks.

The [stereo capture](test.wav) runs for 13.93 seconds. The [measurements](audio_stats.txt) put the peak at −12.44 dBFS. When the camera bearing flips, the first sound favors the right channel by 5.06 dB and the second favors the left by 5.07 dB. The [measurement script](verify_audio.py) uses the observed cue windows in this specific recording. This verifies panning and headroom. It cannot establish how believable the mix sounds.

The [latest CPU benchmark](bench15.log) averaged 2.54, 2.27 and 4.12 ms per update for first person, hero and command. An earlier [run during capture](bench9.log) was slower at 5.04, 3.71 and 6.87 ms. Both matched the [previous simulation hashes](bench6.log). Native headless mode does not measure rendered FPS. The browser used software WebGL with a dummy audio driver and a separate Godot audio capture. The native runner printed a system certificate warning, and WebGL warned about unsupported sample playback.

The [capture scene](view.gd) stages positions, construction progress, a command and the end condition. It moves troops by script to expose the ground under a hit. A still cannot show the full gait, response time, flinch, sound or duration of an effect. The castle scene and the construction scene cover different buildings. The gallery uses the actual game renderer, with no paint-over.
