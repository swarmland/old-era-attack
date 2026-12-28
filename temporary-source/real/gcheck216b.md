I couldn't see any difference between A and B in any of the six matched pairs. Framing, poses, lighting, foliage and shadows look the same in each pair. I only viewed the images and didn't compare pixels, so a small difference could exist, but none is visible. All three cameras are therefore ties.

| Camera | Build | Weight / grounding | Terrain | Realism |
|---|---|---|---|---|
| First person | A | 4 | 4 | 4 |
| First person | B | 4 | 4 | 4 |
| Hero follow | A | 5 | 5 | 5 |
| Hero follow | B | 5 | 5 | 5 |
| Overhead | A | 4 | 4 | 5 |
| Overhead | B | 4 | 4 | 5 |

**First person: tie**
- **Crest:** Soldiers stand perfectly upright on a steep slope. Their legs don't adjust and they have no contact shadows. The right-hand soldier's feet look set onto the slope rather than resting on it. The rock face texture is smeared and stretched.
- **Bank:** The mound reads as a smooth, evenly textured dome. The summit soldiers' boots sit flat on the top, which works, but the silhouettes look flat.
- **Occlusion:** The pistol hides the lower right in both shots. Grass and the frame edge cut off the bottom-left soldier's feet at bank.

**Hero follow: tie**
- **Crest:** Horses and infantry cast soft shadows, which helps. Upright bodies still ignore the slanted rock facets, and the cliff sides show stretched textures.
- **Bank:** The grid is compressed and the horses and soldiers overlap; the right column nearly passes through the mounts. Tree shadows on the grass are the most convincing element.
- **Occlusion:** The bottom edge crops the front row at crest. The red-haired hero and the bush hide riders.

**Overhead command: tie**
- **Crest:** A clear 4×4 grid sits on a grey rock blob with a hard edge against the grass.
- **Bank:** The formation clumps off-centre and the units overlap. The rocky apron repeats a visible pattern.
- **Both:** The stone wall stops abruptly at the mound, as if clipped by it.
- **Occlusion:** The figures are tiny but nothing covers them.

**Two most important improvements**
1. **Slope-aware grounding:** foot and hoof placement that follows the slope (IK), contact shadows, and spacing that keeps the grid from overlapping when the summit moves to the bank.
2. **Terrain blending:** project the rock textures so they don't stretch on steep faces, soften the mound-to-grass and mound-to-wall edges, and break up the tiling with scattered debris and grass at the base.
