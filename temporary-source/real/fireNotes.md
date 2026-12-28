## Fire strike and aftermath

[Compare the three camera modes](fire.html) · [Compare a crowded formation](index.html) · [Verified frames and checks](verified324.log)

The two tests answer different questions. The paired spell test used the simulation to hit a rider and nearby infantry, with fixed views at 0.70, 1.85 and 3.80 seconds on the match clock. Reviewers saw the hit and scorch frames. The gallery also includes smoke. The eight-scene review used a separate staged strike on six troops in a close formation, with health bars and grouped damage labels visible. It determines the scores above.

| Trial | A / B | Three-view comparisons | Eight scenes |
|---|---|---|---|
| Longer sparks | 321 / 322 | [Gemini](burnAB322a.md) · [Claude](burnAB322b.md) | [Gemini](p322a.md) · [Claude](p322b.md) |
| Shorter trails and hotter debris | 323 / 321 | [Gemini](burnAB323a.md) · [Claude](burnAB323b.md) | [Gemini](p323a.md) · [Claude](p323b.md) |
| Cooler chips and reduced glare | 321 / 324 | [Gemini](burnAB324a.md) · [Claude](burnAB324b.md) | [Gemini](p324a.md) · [Claude](p324b.md) |

Both reviewers preferred the longer sparks to the original hit but called them stiff. In 323 the sparks slow down, their trails taper, and the lighter fragments burn visibly. Claude rated the first-person and hero hit feedback 8 in the isolated comparison but preferred the original cooled debris for realism. Both reviewers found the fire obscured the fighters in the separate crowded scene.

Round 324 keeps short sparks, lets thin fragments darken sooner, and narrows the light on armor in command mode. The six troops still take the same staged damage. Labels spell out “each” and leave more space above the helmets. The fire uses the same pool of cards and 54 dirt fragments. This preserves geometry counts. GPU frame time was not measured.

In a fixed 85 × 117 pixel crop of the formation, [bright warm pixels](light324.log) fell from 639 to 446 between 323 and 324. The [measurement](light324.gd) includes armor, effects and health bars. This tests how much of the image changed color and cannot establish legibility.

In the latest spell comparison Claude preferred 324 for the hero hit and all three scorch views, with two ties. Gemini rated every pair a tie. All six pairs have distinct files and the reviewers received identical copies of each frame. Gemini flagged flat flames and disconnected smoke while Claude found the new flame thinner. In the eight-scene assessment both reviewers still found the crowd obscured reactions. Commands dropped half a point for Gemini in this assessment, so the previous 8 from each reviewer has yet to hold across reviews.

Headless Chrome decoded 36 spell images and 32 staged images. Page widths were checked at 390 and 1280 pixels.

## Timing and sound

[Combat sequence](strike324.log) · [HUD](final324/king_ui.log) · [Graphics](final324/graphics.log) · [Movement](final324/motion.log). All three POVs had matching spell times and target health across the four recorded builds. New HUD checks cover clearance above the impact and two adjacent grouped tags near the header. Graphics tests check mark expansion, contact with the fallen mount, cooling, persistence after twelve seconds, and reclamation after twenty-four.

[Footfall events](hillstride324.log) matched round 321 in all three camera modes. The [stereo recording](march324.wav) measured [about 5.1 dB left/right separation and 14.87 dB attenuation](audio324.log) between 3 and 12 metres. Sound quality, timing feel and responsiveness remain outside the scope of still-image ratings.

All runs were headless. Browser captures used software WebGL and logged unsupported sample playback. The spell test logged a worker pool allocator error on exit after its final frame. Native Godot emitted a macOS noErr diagnostic. Audio was measured in native Godot.
