### Scores (1–10: Grounding, Terrain, Realism)

| Camera | Build A | Build B | Preference |
| :--- | :---: | :---: | :--- |
| **First Person** | 5, 6, 5 | 5, 6, 5 | **Tie** |
| **Hero Follow** | 4, 5, 5 | 4, 4, 4 | **Build A** |
| **Overhead Command** | 6, 4, 5 | 6, 3, 4 | **Build A** |

### Evidence & Occlusion

- **First Person (Tie):** Visually identical across [Afirstcrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gcheck161a/Afirstcrest.png), [Bfirstcrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gcheck161a/Bfirstcrest.png), [Afirstbank.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gcheck161a/Afirstbank.png), and [Bfirstbank.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gcheck161a/Bfirstbank.png). On `crest`, rigid vertical stances sit lightly on rocky inclines with weak cast shadows and grass poking through rock; on `bank`, silhouetted boots read cleanly on the smooth dirt dome, though sloped troops feel stiff. **Occlusion:** Severe—the `bank` crest hides nearly all red troops and the hero, `crest` foreground riders block opposing ranks, and the pistol covers the lower-right slope.
- **Hero Follow (Build A):** `crest` ([Aherocrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gcheck161a/Aherocrest.png), [Bherocrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gcheck161a/Bherocrest.png)) is identical, showing rigidly tilted horses and fuzzy dark hoof-blob shadows. On `bank`, [Bherobank.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gcheck161a/Bherobank.png) bleeds flat square flagstones onto the curved dirt crown beneath the left infantry and chestnut horse, whereas [Aherobank.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gcheck161a/Aherobank.png) preserves a coherent dirt cap. **Occlusion:** Heavy in `bank` (the red-haired hero is nearly buried behind the chestnut horse and bunched cavalry); minor edge-cropping and foliage overlap in `crest`.
- **Overhead Command (Build A):** `crest` ([Aarmycrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gcheck161a/Aarmycrest.png), [Barmycrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gcheck161a/Barmycrest.png)) is identical—long directional sun shadows improve grounding, though the abrupt circular rocky mound awkwardly interrupts the straight stone road. On `bank`, [Barmybank.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gcheck161a/Barmybank.png) adds a bright, misplaced flagstone patch at the apex north of the road, while [Aarmybank.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gcheck161a/Aarmybank.png) stays earthen. **Occlusion:** Low in `crest`, but tighter `bank` clustering stacks riders over the hero and interior units.

### Top Two Improvements

1. **Slope-aware IK & shadows:** Conform horse legs and infantry ankles to steep terrain instead of tilting rigid meshes, replacing fuzzy hoof blobs with crisp directional cast shadows.
2. **Terrain & road integration:** Blend the circular rock mound organically into the meadow, grade or divert the cobblestone road cleanly, and remove Build B’s disconnected summit flagstone bleed.
