**A and B look the same to me.** I compared all six pairs side by side and found no visible difference in pose, lighting, texture, shadows or framing. I couldn't diff the pixels because you ruled out the shell, so it's worth checking that build B actually rendered with its changes.

| Camera | Weight/grounding (A / B) | Terrain (A / B) | Photo realism (A / B) | Preference |
|---|---|---|---|---|
| First person | 5 / 5 | 4 / 4 | 5 / 5 | Tie |
| Hero follow | 6 / 6 | 5 / 5 | 5 / 5 | Tie |
| Overhead command | 5 / 5 | 4 / 4 | 5 / 5 | Tie |

**First person**
- Crest: the troops stand bolt upright on a steep slope, with no lean and no contact shadow under their boots. The rock texture in the middle of the slope is visibly stretched and smeared, and the grass is sparse, flat tufts.
- Bank: the right-hand soldier stands right on the silhouette edge and reads as pasted on. The mound is a smooth, low-detail blob dotted with decal-like stones. The haze and mountains are the most convincing part of the scene.
- Occlusion: in both positions the troops overlap heavily and the horses are mostly hidden. The pistol covers the lower right. You can't count all 16 troops.

**Hero follow**
- Crest: the grid sits believably on the dome, with soft shadows and hooves resting on the rock. The mound is still a rock cap with a sharp edge where grass meets stone.
- Bank: the formation is squeezed together. The red infantry column on the right presses into the horses, and the top-centre rider merges with a boulder, which looks like models passing through each other. The long shadows help the sense of weight.
- Occlusion: a bush sits behind the back row at the crest, the hero is partly hidden at the bank, and the bottom row is cut off by the frame at the crest.

**Overhead command**
- Crest: a clean 4×4 grid on a flat grey rock disc with an abrupt circular edge. The stone wall simply stops at the mound.
- Bank: the mound is bigger and its shading looks muddy, and the 16 troops collapse into a tight clump near its upper edge. Rows overlap so much that you can't count individual units.

**Two most important improvements**
1. **Grounding on slopes:** add foot/hoof placement that follows the slope, lean bodies slightly, and add contact shadows under feet. Keep grid spacing the same on the bank instead of letting the formation compress, so models stop passing through each other.
2. **Terrain integration:** replace the stretched texture on the rock dome with slope-aware blended materials, break up the circular silhouette with transition grass and scree, and have the wall meet the mound (buried, ruined or ramped) instead of stopping dead.
