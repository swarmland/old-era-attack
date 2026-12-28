I opened all twelve PNGs as images and looked at them by eye only. Each A image looks identical to its B counterpart: same poses, same framing, same lighting, same artifacts. I couldn't compare pixels without a shell, so very small differences could be missing. On what's visible, **A and B score the same and every camera is a tie.**

| Camera | Weight/grounding | Terrain | Realism | Preference |
|---|---|---|---|---|
| First person | 6 / 6 | 5 / 5 | 4 / 4 | Tie |
| Hero follow | 6 / 6 | 5 / 5 | 5 / 5 | Tie |
| Overhead | 5 / 5 | 4 / 4 | 5 / 5 | Tie |

(Scores are A / B.)

**First person**
- **Crest:** Boots touch the rock, but every soldier stands bolt upright on a steep slope, with no lean or bent knees. Grass blades look stuck onto bare rock, and the nearby rock texture is blurry and stretched.
- **Bank:** Feet sit on the hilltop line and look grounded. The hill is a smooth, evenly textured blob, and the background mountains are low resolution.
- **Occlusion:** The cartoon-style pistol covers the lower right and clashes with the rest of the scene. On the crest, foot soldiers hide most of the horses. On the bank, the hill hides the riders and horses behind it.

**Hero follow**
- **Crest:** This is the most convincing shot. The rows are clear and the shadows land on the rock. But the horses stand level on sloped rock.
- **Bank:** The troops are packed together. Horses overlap (the two brown horses in the middle right) and a soldier disappears inside the group. A square patch of paving stones sits on the dirt summit like a pasted sticker.
- **Occlusion:** The red-haired hero hides the middle of the grid, and the bottom row is cut off by the frame edge.

**Overhead**
- **Crest:** The 4×4 grid reads clearly on a dark rocky dome.
- **Bank:** The grid shrinks into a dense clump at the back edge of the hill, with units overlapping. The same paving-stone patch shows at the summit.
- **Both positions:** The stone road stops abruptly where it meets the hill, so the hill looks dropped onto the map. The trees in the top and bottom corners cover nothing important.

**Two most important improvements**
1. **Make troops react to slopes and to each other.** Feet and hooves should adjust to the ground angle, bodies should lean and knees bend, and units need spacing or collision so the bank position doesn't overlap or squash the grid. Soft shadows where feet touch the ground would also help.
2. **Blend the hill into the terrain.** Run the road and ground up into the hill instead of cutting them off, remove the paving-stone patch on the summit, use sharper rock textures that don't stretch, and root the grass properly. Matching the first-person weapon's art style would also make that view much more believable.
