**Finding:** I looked at each A/B pair side by side and could not see any difference: same poses, shadows, clouds and framing. Without a pixel diff, which needs a shell, I can't rule out very small changes. Scores are identical, so every camera is a **tie**.

| Camera | Weight/grounding | Terrain | Realism | Preference |
|---|---|---|---|---|
| First person (A = B) | 6 | 5 | 4 | Tie |
| Hero follow (A = B) | 4 | 5 | 5 | Tie |
| Overhead (A = B) | 3 | 4 | 5 | Tie |

**First person**
- **Crest:** Boots sit on the rock slope, and the infantry lean slightly into it, which looks believable. Contact shadows are weak, though, and the troops look pasted onto the slope's dark texture. A sci-fi pistol clashes with the medieval scene.
- **Bank:** The troops on the ridge line are silhouetted against the sky. The right side of the mound has a smeared, stretched texture.
- **Occlusion:** The pistol covers the lower right. At the crest, the front infantry hide most of the horses and the top row is cut off. At the bank, the ridge hides the far troops and most of the horses.

**Hero follow**
- **Crest:** The 4×4 grid is readable. Hooves rest on rock and the horses cast shadows, which is good grounding.
- **Bank:** The formation collapses into itself. The white and tan horses overlap each other, and the right column of red-shield infantry clips through the horses' bodies. The flat top has a blurry, low-detail texture.
- **Occlusion:** At the crest, the bottom row is cropped and a horse partly hides the red-haired hero. At the bank, units hide each other.

**Overhead command**
- **Crest:** The grid is clear, with short, consistent shadows. However, the cobblestone road ends abruptly at the mound's base instead of being cut through or routed around it.
- **Bank:** The 16 units squash into a narrow, overlapping block at the top edge. The mound covers the whole road, and its round outline and soft round shadow look stamped on.
- **Occlusion:** At the bank, nearly every unit is hidden by its neighbours.

**Two most important improvements**
1. **Keep the formation on slopes.** Project the grid spacing onto the terrain instead of letting units compress. Add collision between units, foot and hoof IK, and contact shadows. This fixes the overlapping at the bank in both the hero and overhead views.
2. **Blend the mound into its surroundings.** Use triplanar mapping so steep faces stop stretching, add a slope-based mix of grass and rock, and break up the circular edge. Make the road cut through or curve around the mound.

If A and B are supposed to differ, the captures may have come from the same build. I'd re-capture them, or diff the files, before relying on these ties.
