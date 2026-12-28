I looked at the twelve images only. At the crest position, A and B are almost pixel-identical. The real differences show up at the bank.

| Camera | A (weight / terrain / realism) | B (weight / terrain / realism) | Preference |
|---|---|---|---|
| First person | 6 / 5 / 6 | 6 / 5 / 6 | Tie |
| Hero follow | 5 / 6 / 6 | 5 / 4 / 6 | A, slightly |
| Overhead command | 4 / 6 / 6 | 4 / 5 / 6 | A, slightly |

**First person**
- **Crest:** The two builds look the same. Boots sit on the grassy brow and there are plausible shadows under the infantry. The rock face has believable lighting, with a crisp shadow line.
- **Bank:** A's summit dirt texture is visibly stretched and smeared on the right slope. B shows flattened, stretched paving-slab shapes in the same spot. Both have a flaw of similar weight, and the troops' feet are grounded in both.
- **Occlusion:** The pistol hides the lower right. At the crest, the brow hides the feet of the rear rows. At the bank, the mound hides about half the grid.

**Hero follow**
- **Crest:** Effectively the same. Hooves and shadows sit on rock, and the grid reads clearly.
- **Bank:** Both builds have units passing through each other. Infantry in the right column stack two helmets deep, and horses overlap riders. B adds a cobblestone road texture on the hilltop under the troops. B also has a bay horse whose rear legs hang over the ledge, and the dark and bay horses near the centre merge into one.
- **Occlusion:** The bottom row is cut off by the frame edge, trees sit behind the rear riders, and at the bank the units hide each other.

**Overhead command**
- **Crest:** The 4×4 grid is clean and evenly spaced on the summit. Both builds look the same.
- **Bank:** In both builds the formation collapses into a tall, overlapping pile at the north edge. You can't count 16 troops, and some spill past the summit edge. B again shows paving tiles under the pile. Both builds also let the road simply vanish under the mound rather than blend into it.
- **Occlusion:** At the bank, the troops in the pile hide each other heavily.

**Two most important improvements**
1. **Keep the formation intact on slopes.** At the bank, each troop should keep its grid spacing and match its feet to the local ground slope, with collisions so units can't pass through each other or slide off the ledge. This collapse is the biggest weight and grounding failure, and it's the same in both builds.
2. **Fix the terrain materials on the mound.** Stop B's road paving from showing on the summit and fix the stretched textures on steep faces (A's first-person bank view). Blend the mound into the road, and add contact shadows under feet and hooves.
