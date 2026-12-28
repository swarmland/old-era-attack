**Overall: B looks more photographic in all three views.** The difference is mostly in the terrain. I can't see a clear difference in how the characters are grounded.

**Eye level (Afirst / Bfirst)**
- **A:** The hill is covered in tan, hard-edged polygon slabs with stretched texture and visible seams. It looks like flat cards laid on the slope, not rock.
- **B:** The surface is one continuous pitted soil with a rounded boulder bulge and no seams. Grass blades still lie flat and unshaded on bare rock.

**Third person (Ahero / Bhero)**
- **A:** The rock is split into tiles with dark outlines, so the summit looks like crazy paving.
- **B:** Gravelly soil with rock outcrops, and the grass fades in naturally at the crest. The lighting is flatter, though, so the summit loses some depth.

**Overhead (Aarmy / Barmy)**
- **A:** A dark dotted ring traces the hill's outline and crosses the road. Stepped, concentric bands of stones make the hill look like a man-made cairn.
- **B:** No ring, and a soft gravel skirt blends into the grass. In both versions the cobbled road simply stops at the hill's edge instead of being buried or pushed up.

**Scores (A / B)**

| View | Whole-scene realism | Terrain material | Character grounding |
|---|---|---|---|
| Eye level | 4 / 6 | 3 / 6 | 5 / 5 |
| Third person | 5 / 6.5 | 4 / 6 | 6 / 6 |
| Overhead | 5 / 6.5 | 4 / 6 | unknown / unknown |

Grounding notes:
- **Eye level:** Neither version shows contact shadows under boots or hooves. In B, the front-right soldier's boots may be partly sunk into the slope, but I can't confirm it.
- **Third person:** Both versions cast shadows under the horses, but feet and hooves don't tilt to match the slope.
- **Overhead:** The figures are too small to judge foot contact, so I marked it unknown. Both versions do show cast shadows.

**Two most important improvements**
1. **Make the raised hill look like part of the ground.**
   - Stop textures stretching on steep faces by projecting them from all three axes (triplanar mapping), and blend materials by slope and height.
   - Add a skirt of soil and scattered rubble, and break up the perfectly round outline.
   - Bury or push up the road where it meets the hill.
   - Remove A's faceted slabs and its dotted ring.
2. **Ground the characters physically.**
   - Use foot and hoof IK so feet tilt to match the slope.
   - Add contact shadows or ambient occlusion where feet and hooves touch the ground, and fix any sinking into the terrain.
   - Remove grass from bare rock, or shade it so it sits on the surface instead of floating.
