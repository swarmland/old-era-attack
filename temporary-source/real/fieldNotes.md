## Formation and impact trials

[Compare cavalry](brace.html) · [Compare fire and ash](flare.html) · [Eight scenes](index.html)

The formation comparisons use the same sixteen-unit setup, summit centres and 0.72 seconds of marching. They test the crest and march in first person, hero follow and command view. The additional bank images are for inspection. Each reviewer judged six pairs independently. The separate full reviews cover eight scenes, including the crowded crest and an overhead group hit.

| Trial | Change and result | Reviews |
|---|---|---|
| 340, B vs 339 | Less saddle levelling, wider stance, stronger hoof shadows and steeper hero camera. Both reviewers flagged reduced horizon depth. | [Gemini](braceAB340a.md) · [Claude](braceAB340b.md) |
| 341, A vs 339 | Softer shadows and less camera pitch. Both reviewers still saw first-person crowding. | [Gemini](braceAB341a.md) · [Claude](braceAB341b.md) · [Eight scenes, Gemini](p341a.md) · [Claude](p341b.md) |
| 344, B vs 339 | Restored more horizon, opened the diagonal files after a turn. Claude preferred the hero and command march shots but saw crowding among the stationary infantry. | [Gemini](braceAB344a.md) · [Claude](braceAB344b.md) · [Eight scenes, Gemini](p344a.md) · [Claude](p344b.md) |
| 345, A vs 339 | Restored the starting rest spacing and added downhill knee flexion, chest lean and shield movement. | [Gemini](braceAB345a.md) · [Claude](braceAB345b.md) |

The spell trial uses the game command and captures the same simulated moments across three views. The reviewers saw impact at 0.70 seconds and the scar at 3.80 seconds. The 1.85-second smoke frames are available separately. The affected horse and guard fall in every run. The soldier outside the strike remains at 112 HP.

- In 341, A was the stronger flash and B was 340. Both reviewers preferred the original in first person and hero follow. The orange glow reached distant trees. [Gemini](flameAB341a.md) · [Claude](flameAB341b.md).
- In 344, B was the revised flash and A was 340. The command view raises the existing light and reaches farther across the crowd. Perspective cameras use a smaller lift and a lower peak. The vent smoke was narrowed. Both reviewers scored the command hit higher on feedback, but Gemini scored realism lower. [Gemini](flameAB344a.md) · [Claude](flameAB344b.md).

- In 346, A is the latest flash and B is 340. The effect caps light scattered through the air, darkens the outer smoke and lengthens the ember trails. It uses the existing lights, geometry and textures. [Gemini](flameAB346a.md) · [Claude](flameAB346b.md). [Earlier eight-scene review of 345 by Gemini](p345a.md) · [Claude](p345b.md).

## Timing and sound

- [Formation measurements](distances.log) use horizontal line segments extending 72 cm behind each saddle and 98 cm ahead. Over 18 frames, 9 of 504 horse pairs fell below 65 cm of separation, down from 18 in 341. The tightest final-frame gap grew from 77 to 98 cm. The tightest gap during the entire turn was still only 42 cm. The smallest distance to a foot soldier narrowed from 1.22 m to 90 cm. These are geometric estimates and cannot establish that no meshes intersect. [Method](clear.gd) · [Baseline](clear341.log) · [Latest](clear346.log).
- The first spacing attempt [failed the turn test](final342/motion.log). Blending the two directions of clearance preserved the half-metre budget. [Motion checks](final346/motion.log) include 2,880 stationary hoof samples, cross-slope boot tests, turning and diagonal clearance. The largest observed hoof penetration was 4.02 cm. [Marching sole check](ridgegap346.log) tracks the lower boot of each of eight foot soldiers over 18 frames.
- [Graphics checks](final346/graphics.log) cover camera switches during the fire burst. [Stride events](hillstride346.log) matched the earlier march in all three modes. [Headless stereo](march346.wav) · [Measurements](audio346.log). The loudest peak measured −25.60 dBFS and hoof level fell by 14.47 dB from 3 to 12 m. Silent visual checks provide no audio score.
- [Cavalry](incline345.log) · [Fire](strike346.log) · [Eight scenes](pass346.log). Headless WebGL used dummy audio and reported readback stalls. Some runs logged allocator diagnostics at shutdown after the final frame. Native runs logged a macOS certificate diagnostic. No frame rate estimate is inferred from these captures.

### Formation cost

The last change combined the searches for nearby riders and those farther up the file. [Microbenchmark](roomBench.log) · [Script](roomBench.gd). With 32 riders marching diagonally on the raised terrain, median native time for the spacing calculations was 71 µs before the additional lateral clearance, 237 µs for two searches and 197 µs for the combined search. These are timings for the formation calculation alone. Normal flat-ground play bypasses this summit search.

The [equivalence check](compareRoom.log) compared 25,600 outputs across varied positions, headings and turns with the separately searched version. The maximum difference was zero. The [complete 18-frame trace](clear347.log) matched the reviewed build byte for byte. The images and the visual scores come from before the search optimization. The [final motion suite](final347/motion.log), [graphics suite](final347/graphics.log) and [audio checks](audio347.log) were rerun afterward.

### What the direct reviews support

Both reviewers preferred 345 for the hero-follow march. Claude called the remaining pairs ties. Gemini preferred the original first-person march, where the central shield was better separated from the rider. A stiff silhouette on the skyline remains visible. The measured file clearance explains only part of that perception.

The last fire comparison showed no reliable gain. Gemini called every pair a tie. Claude gave the original a slight advantage on the hit frames and tied the scars. The broad scores should not be interpreted as proof of a fire improvement. The latest pairing still shows flat flame shapes, a disconnected smoke column and limited depth in the scorched soil.
