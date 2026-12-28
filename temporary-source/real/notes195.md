## Summit and camera comparisons

[Seven trials](hill195.html) · [Camera angle](hill195.html?trial=192&view=army) · [Rock edges](hill195.html?trial=189&view=first) · [Check log](verified195.log)

Each review compares six matched PNGs per build. The same sixteen troops start in a grid and the summit moves between two positions. The grid makes changes in projected spacing measurable. It does not measure navigation or the spacing of a moving army.

| Trial | Change and result |
|---|---|
| [188 Gemini](gcheck188a.md) · [Claude](gcheck188b.md) | Field colours and taller grass on the slope. Gemini saw a tie. Claude found that long blades hid boots. |
| [189 Gemini](gcheck189a.md) · [Claude](gcheck189b.md) | Both rejected the bright stone tops. The standard motion sweep found one shoe 6.5 cm below the surface. |
| [190 Gemini](gcheck190a.md) · [Claude](gcheck190b.md) | Shorter grass, broader bevels and darker contact shadows. Claude rated the terrain a point higher in each view than the original. Gemini called it even. |
| [191 Gemini](gcheck191a.md) · [Claude](gcheck191b.md) | Early paving transition and a more accurate hoof outline. Both called a tie. |
| [192 Gemini](gcheck192a.md) · [Claude](gcheck192b.md) | Both preferred the elevated command view. Gemini preferred the hero camera. Claude leaned toward the new angle but gave equal hero scores. First person was unchanged. |
| [193 Gemini](gcheck193a.md) · [Claude](gcheck193b.md) | Both rejected the stretched cobbles over the crest. The [broader Gemini](p194a.md) and [Claude](p194b.md) scores for this experiment are separate from the retained build. |
| [195 Gemini](gcheck195a.md) · [Claude](gcheck195b.md) | Paving now ends in broken patches at the foot of the slope. Both called it a tie against 192. The circular outline still reads as artificial. |

The visible result and the contact measurements disagree in an important way. The soles have contact with the mesh, yet the riders still look rigid. The next pose work should address how knees, shoulders and the pelvis carry weight on a grade. The summit also needs a less regular silhouette.
## Placement and camera tests

- The [extended sweep](footgrid.gd) checks the lowest point of the skinned hoof mesh against the actual support surface. At 144 headings, nine radii, three resting poses and four feet, [one of 15,552 samples](footgrid190.log) sank 6.1 cm. Adding the missing outside toe point brought [all samples](footgrid192.log) within 5 cm. The worst penetration was 4.3 cm and the largest gap was 4.5 cm. This measures static contact only.
- [Command camera tests](final196/map.log) measured rank separation increasing from 49 to 83 pixels on the reverse slope. The off-centre zoom test reduced peak drift from [3.65 pixels](zoomdrift.log) to 0.005 pixels in the final build. The camera returns to its previous angle when the summit disappears or the player zooms out.
- [Motion replay](transitions195.log) recorded zero stationary drift and a maximum knee step of 11.2 degrees, up from [9.7 degrees](transitions186.log). The [contact replay](contacts142195.log) recorded no steps in mid-stagger and three steps per actor after recovery in each view.
- Headless WebGL used software rendering and dummy audio. Native Godot logged a macOS certificate warning. Web logs included sample playback, pointer lock and shutdown allocator warnings. These checks do not establish hardware frame rate or perceived audio quality.

The eight scenes and terrain comparisons do not use wheel zoom. A subsequent camera fix keeps the selected ground point stable until pitch settles. The [first sweep](hillzoom195.log) saw up to 18 pixels of drift in 30 frames. A [longer trace](zoomtrace195.log) reached 21.84 pixels. After the fix the [90-frame sweep](hillsettle196.log) peaked at 0.034 pixels across 384 cases. The correction only runs for anchored zoom. The [final map suite](final196/map.log) includes the original and late-drift cases.

The final 17 headless suites passed 2,897 checks, including 297 motion checks, 183 map checks and 73 sound checks.
