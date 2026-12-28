## Fire in the three views

[Compare the original and current build](coals.html) · [Gemini](cinder211a.md) · [Claude](cinder211b.md) · [Verification](verified211.log)

The six-pair review uses A for round 207 and B for round 211. The gallery includes the staged open-ground spell, a simulated attack and a crowded scripted road scene. It opens on the command view. Select First person and Early to see the corrected flame.

Four new native tests cover the visibility layer, bursts and glints at each graphics tier. All 2,917 checks across 17 headless suites passed. [The flame seam measurement](seam211.txt) remained at 3.80 levels in round 211, down from 56.37. See [the draw order experiment](#flame-and-soil) for the isolated test.

### Overhead contrast

Round 209 reduced the soot and made the rim irregular. In round 210 I tried hotter radial streaks. Both [Gemini](cinder210a.md) and [Claude](cinder210b.md) preferred the earlier version in all three overhead shots. They tied the lower views. [Gemini full scenes](p210a.md) · [Claude full scenes](p210b.md)

Round 211 removes the radial pattern from the extra glow. In command view, patches of hot coals follow the grain of the ground at the inner rim. The outer ash preserves cobble joints and the darkest patch is smaller than in round 207. No extra draws were added. This does not establish a frame time improvement.

| Crop diagnostic | 207 | 209 | 210 | 211 |
|---|---|---|---|---|
| Very dark pixels on the crowded road | 1,560 | 488 | 539 | 620 |
| Orange pixels around the simulated field strike | 15 | 20 | 1,044 | 22 |

[Fixed 152 × 112 crops](compare211.py) · [Counts](pixels211.txt). Dark means all channels below 32. Orange uses high red relative to green and blue. These counts include everything in the crop, including troops and interface. They help detect extreme colour changes and do not measure realism. Web captures are silent and logged a page allocator warning after the last frames. Only rendering changed since the [stereo recording](#sound-and-test-evidence).

### Blind comparisons against round 207

Both reviewers preferred the revised first-person, hero and early flame shots. Both confirmed the line through the fire was gone. The new build improves plausibility in five pairs for Claude and six for Gemini. The cost is lower overhead readability, especially beneath moving troops. This is why the 8/10 goal remains open.

| View | Gemini realism before → after | Claude realism before → after | Current readability, Gemini / Claude |
|---|---|---|---|
| First person | 5 → 7 | 5 → 7 | 8 / 7 |
| Hero follow | 5 → 8 | 5 → 6 | 7 / 6 |
| Open command view | 4 → 8 | 5 → 6 | 7 / 5 |
| Early flame | 4 → 7 | 4 → 7 | 7 / 7 |
| Simulated field | 5 → 7 | 6 → 6 | 6 / 6 |
| Crowded road | 5 → 7 | 5 → 6 | 5 / 6 |
