# Blind A/B review: weight, ground contact and realism

The units look the same in both builds: same horse poses, hoof placement, spacing and shadows. **Every difference I can see is in the terrain surface and hill shape.** In the B hero and army views the hill sits higher in the frame, so either the camera or the terrain height probably changed, even though the shots should match.

| Pair | Weight A/B | Realism A/B | Concrete clue | Pick |
|---|---|---|---|---|
| First / crest | 6 / 6 | 7 / 6 | Soldiers' boots and horse hooves sit in the same place on the slope in both. B's dirt is covered in fine, grainy pits, and its grass is thin, sparse stalks instead of A's mossy cover. | A (realism) |
| Hero / crest | 6 / 6.5 | 7 / 6.5 | B gives a steeper top-down view of the hilltop. Hoof shadows land on bare soil and the ring of rocks around the edge reads clearly. A keeps the summit tree and more depth. | Tie |
| Army / crest | 5 / 5 | 7 / 6.5 | B's hilltop is barren grey-brown with flat stone slabs that look evenly stamped. A has green moss blending into rock. Formation readability is about equal. | A (slight) |
| First / march | 6 / 6 | 7 / 6 | Lead infantry and the bay horse match exactly. B again shows grainy, noisy soil on the foreground mound. | A |
| Hero / march | 6 / 6 | 7 / 7 | Riders, hooves and shadows match. B shows more rocks along the rim but is otherwise very close. | Tie |
| Army / march | 5 / 5 | 7 / 6.5 | B's barren rock area is larger and its slabs repeat in a grid-like way. Units are tiny in both, and the horses still read as horses. | A (slight) |

**Regression: B, mildly, in realism.** B's ground looks worse up close: the grainy speckle reads as an aliasing or noise artifact, not natural soil, and it is most visible in the first-person shots. B's flat slabs also look tiled from overhead. Physical weight and ground contact do not regress in either build, because the units and their contact with the ground are identical.

**Top two changes:**
1. **Fix B's grainy soil.** Reduce or filter the high-frequency detail in the soil texture and bring back some moss and grass between the rocks.
2. **Make B's hilltop stones look less stamped.** Vary their size, rotation and how deep they sit in the soil, with small dark contact shadows around each slab. Keep B's clearer rim of rocks, since it helps the overhead view.
