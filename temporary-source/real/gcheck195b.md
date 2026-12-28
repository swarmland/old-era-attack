**Caveat:** I compared the images by eye only. In every camera and position, A and B look the same to me: same poses, shadows, foliage and framing. I can't rule out pixel-level differences, so every score is a tie.

| Camera | Weight/grounding | Terrain | Realism | Preference |
|---|---|---|---|---|
| First person | A 6 / B 6 | A 5 / B 5 | A 4 / B 4 | Tie |
| Hero follow | A 6 / B 6 | A 5 / B 5 | A 5 / B 5 | Tie |
| Overhead | A 5 / B 5 | A 4 / B 4 | A 6 / B 6 | Tie |

**First person**
- **Crest:** The soldiers stand straight up on a steep rock slope. Their boots touch the surface, but there are no contact shadows, so they look pasted on. The rock is one smooth texture with sparse grass cards stuck on it.
- **Bank:** The figures are silhouetted on the brow, and their feet look planted. The low-poly snow mountains and the cartoon pistol break the photographic look.
- **Occlusion:** The hill's edge hides the horses and the back rows. The pistol covers the lower right.

**Hero follow**
- **Crest:** Horses on the sloped rock keep level bodies with equal-length legs, so some hooves probably float or sink into the rock. The cast shadows do help anchor them.
- **Bank:** The 16 troops are squeezed into a tight knot on the rock edge. Blue infantry overlap the horses, and the red column on the right is stacked so tightly that the grid can't be read.
- **Occlusion:** The bank view has heavy troop-on-troop overlap. In the crest view, a bush sits behind the top rider.

**Overhead command**
- **Crest:** The 4×4 grid reads clearly on the mound.
- **Bank:** The grid has moved to the upper right of the mound and is squashed.
- **Terrain, both positions:** The stone wall stops abruptly at the mound's edges, as if swallowed. There's a hard line where rock meets grass.
- **Realism:** The lighting and long shadows look good. The troops are too small to judge grounding.
- **Occlusion:** Minimal.

**Two most important improvements**
1. **Ground the troops on slopes:** tilt feet and hooves to the surface (or use inverse kinematics), and add contact shadows or ambient occlusion where they touch the ground. Also keep the grid spacing intact on the bank, so units don't overlap.
2. **Blend the summit into the terrain:** connect or end the wall properly, soften the rock-to-grass edge, and break up the uniform rock texture. In first person, replace the low-poly mountains and tone down the stylized foliage.
