**Method:** I viewed only the twelve PNGs. In each crest/bank pair, A and B show the same layout, poses, lighting and terrain. The only difference I could see is in first person, where some B tabards are greener teal and A's are bluer. That doesn't change weight, terrain or realism, so every camera is a tie.

| Camera | Weight/grounding A / B | Terrain A / B | Realism A / B | Preference |
|---|---|---|---|---|
| First person | 6 / 6 | 5 / 5 | 5 / 5 | Tie |
| Hero follow | 5 / 5 | 5 / 5 | 5 / 5 | Tie |
| Overhead command | 4 / 4 | 4 / 4 | 5 / 5 | Tie |

**First person**
- **Crest:** Infantry boots sit on the steep slope and their bodies stay upright, which reads plausibly. The mound, though, is a smooth blob with a stretched rock texture and sparse grass cards.
- **Bank:** Figures stand on the rim against the sky with feet planted. The horses are mostly hidden behind infantry.
- **Occlusion:** In both positions the sci-fi pistol covers the lower-right quarter of the frame. At the crest, the top-left rider is cut off by the frame edge.

**Hero follow**
- **Crest:** All 16 are readable on the rocky ridge, with contact shadows under the hooves.
- **Bank:** The grid has collapsed into a clump. Horse heads and riders pass through each other, the hero overlaps two horses, and the left infantry stand off the mound on the grass slope.
- **Occlusion:** At the crest, tree foliage sits behind the top rider and the front-left horse is cropped at the bottom edge. At the bank, the crush itself hides several troops.

**Overhead command**
- **Crest:** A clean 4×4 grid, but the troops are tiny and their shadows barely show.
- **Bank:** The formation is squashed against the north rim into an unreadable dark mass.
- **Terrain, both positions:** The mound is a hard-edged circular rock disc pasted over the cobbled road. The road stops dead at its rim and the grass doesn't blend into it. Trees cast long shadows, but the mound casts very little.
- **Occlusion:** At the bank, units hide each other inside the cluster.

**Two most important improvements**
1. **Slope-aware placement:** Keep the grid's spacing on any slope instead of compressing or overlapping units. Add foot and hoof IK plus body alignment so troops stop clipping and floating at the bank.
2. **Blend the mound into the terrain:** Soften the circular edge with grass and soil transitions, let the road run around or up the mound, and add proper self-shadow, ambient occlusion and contact shadows. Fixing the rock-texture stretching would make the mound read as real ground rather than a placed prop.
