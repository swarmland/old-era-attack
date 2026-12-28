## Broadleaf trees

[Slide between builds](leaves.html) · [Close woods](leaves.html?view=first&trial=223) · [Earlier and revised shots](index.html)

The four close hardwood meshes previously stretched a leaf cluster along its original direction even when the new shoot turned sharply. Each fork now has its own cross section perpendicular to its stem. The leading shoot scales with the twig. Shorter side shoots and a gentler bend vary the outline without adding triangles. The shader changes the bark projection at forks and gives leaves more indirect light below the canopy. The cameras and unit simulation are unchanged.

Each comparison used a lane and a stand of trees, shown from three cameras. A and B alternate between trials. Each pair compares against the original game geometry. The first trial inadvertently placed the hero inside a harvestable boulder at the woods location. Disregard that shot for framing. The two later trials use a new baseline with both versions on clear ground and the first-person camera closer to the trees. Wind and other shader animation can vary between captures.

| Trial | A | B | Gemini | Claude |
|---|---|---|---|---|
| 220 | Original | First revision | [B in all views](leafAB220a.md) | [B in all views](leafAB220b.md) |
| 221 | Aligned leaves | Original | [A in all views](leafAB221a.md) | [A in all views](leafAB221b.md) |
| 222 | Original | Varied shoots | [B in all views](leafAB222a.md) | [B in all views](leafAB222b.md) |
| 223 | Clean edges | Original | [A in all views](leafAB223a.md) | [A in all views](leafAB223b.md) |

### Tree realism in the final comparison

| View | Gemini before → after | Claude before → after |
|---|---|---|
| First person | 4 → 6 | 4 → 6 |
| Hero follow | 4 → 6 | 5 → 6 |
| Command | 5 → 7 | 5 → 6 |

The lower branches still read dark. The larger clusters can conceal units from above, and the distant haze looks flat. A preference here reflects the paired foliage scenes. The full scorecard also includes combat, construction and the end screen.

[Third revision from Gemini](p222a.md) · [Claude](p222b.md) · [Earlier broad reviews from Gemini](p220a.md) · [Claude](p220b.md) · [Second revision from Gemini](p221a.md) · [Claude](p221b.md)

### Hairlines at the leaf edges

With multisampling, an edge pixel can have a texture coordinate just outside the triangle. A negative coordinate let the opaque trunk material appear along the border of a transparent leaf. The shader now classifies leaves from their vertices before interpolation. [Fixed-wind setup](edges.gd) · [Measurement code](edgecount.py)

| Anti-aliasing | Before | After |
|---|---|---|
| On | [24 dark pixels](gradeEdges223/original2.png) | [3 dark pixels](gradeEdges223/revised2.png) |
| Off | [3 dark pixels](gradeEdges223/original0.png) | [3 dark pixels](gradeEdges223/revised0.png) |

These counts cover four small sky regions, with foliage time fixed at 2.25 seconds. A pixel is counted if it is more than 14 levels below its 5 × 5 neighbourhood median where that median exceeds 125 on an 8-bit scale. The test checks this specific artifact in one scene.

### Headless checks

All 3,051 checks passed across 18 suites, including four new checks on leaf shape. Across the four detailed hardwood meshes, the longest edge divided by its altitude peaked at 71.17 before the work and 5.67 in the final version. The total stayed at 12,096 foliage triangles. Summed area before wind deformation rose by 32.1% in the second revision, then settled at 2.4% above the original. This measures geometry, not frame time or actual overdraw.

[Measurements](leafmetrics.txt) · [Before](original_twigs219.log) · [After](twigs222.log) · [Verification](verified223.log) · [Graphics presets](gradeTiers223.log)

The stereo and movement results below were recorded before this foliage pass. The current sound and motion suites ran again. The headless web captures have muted audio. A page allocator warning appeared at shutdown after the images were saved.

[Compare quality presets](tiers223.html). A cold Potato start and in-session switches through Balanced, High and Ultra were exercised in all three cameras. The leaf mask switched between 256 and 1,024 pixels as expected. Potato still exposes a few bare branch tips in the close woods. The reviewers rated the Ultra frames.
