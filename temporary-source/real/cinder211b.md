Each version scored as R (how readable the impact mark is) / P (how believable the burn looks as a photo), out of 10.

| Pair | A | B | Pick |
|---|---|---|---|
| first | 8 / 5 | 7 / 7 | **B** |
| hero | 7 / 5 | 6 / 6 | **B** (slight) |
| army | 8 / 5 | 5 / 6 | **A** |
| close | 7 / 4 | 7 / 7 | **B** |
| field | 8 / 6 | 6 / 6 | **A** |
| road | 8 / 5 | 6 / 6 | **Tie** |

**What I saw**
- **first:** A looks like a campfire ring. Evenly spaced grey stones sit around a round, glowing ember disc. B has fewer, darker mounds with ember veins in an uneven spread, and one lit chunk on the right near the cobbles. Both sit on the same soft scorch on the dirt.
- **hero:** A has pale, flat slab rocks around the disc, including one in front of the hooded mage. They look placed by hand. B's debris is darker and partly sunk into the ground, but the mark is weaker next to the mage's shadow.
- **army:** A has a bold black soot halo and the ring of stones shows from straight above, but it's almost a perfect circle. B is a small, faint smudge that gets lost in the tree shadows.
- **close:** In A, a horizontal fog band cuts across the flame column at the horizon line. This is a sorting bug. B has no band, its smoke top is darker, and its rocks have ember speckles. The flying debris is the same in both.
- **field:** A's large, soft-edged soot disc stays readable under the units, the skull markers and the dashed path line. B's mark is browner and smaller.
- **road:** A's dark blob runs over the cobbles like an opaque oil spill and hides the stones. B is see-through, so the cobbles show, but it's harder to spot between the unit columns. Both have a faint red ring.

**Artifacts**
- A repeats the same ring of stones at a similar size in every view.
- A's scorch looks flat and stamped on, and on the road it wipes out the cobble detail.
- B loses readability from far away.
- I didn't see anything floating in either version.

**Fixes**
1. **Break up the stone ring.** Randomize how many pieces there are, plus their size and rotation. Sink them partly into the soil, darken their tops and don't use pale slabs.
2. **Rebuild the scorch as layers.** Use a dark ash core, uneven radial streaks and a noisy edge. Darken the ground underneath instead of covering it, so grass and cobbles still show. Raise contrast as the camera pulls back, so top-down views keep A's readability with B's realism. Also fix the fog-band sorting in A's close-up.
