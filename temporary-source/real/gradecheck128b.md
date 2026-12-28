**Overall:** Each A/B pair is almost the same image, so all the differences are small. B looks slightly more photographic in all three views. That comes from its rock shading, not from lighting, models or characters, which look the same in both.

**Eye level (Afirst / Bfirst)**
- **A:** The rock on the left is an even grey with a soft, airbrushed look. It reads like a stretched texture on a smooth lump, not a real rock face.
- **B:** The same area has darker, irregular patches like cavities and occlusion. They break up the even grey and suggest depth. Up close they look a little like blotchy camouflage.
- In both, the soldier on the right (by the gun) has boots resting on the slope with no visible contact shadow.

| | Scene | Terrain | Grounding |
|---|---|---|---|
| A | 5 | 4 | 4 |
| B | 5.5 | 5 | 4 |

**Third person (Ahero / Bhero)**
- **A:** The horses and soldiers cast clear, soft shadows on the rock, so the grounding is believable. The stone looks smooth, like a slab with very little relief.
- **B:** The cracks in the lower-right rock look slightly darker and more defined. Otherwise I can't tell the two apart.
- In both, the grass on top meets the bare rock with a hard edge and no soil in between.

| | Scene | Terrain | Grounding |
|---|---|---|---|
| A | 6 | 5 | 6 |
| B | 6 | 5.5 | 6 |

**Overhead (Aarmy / Barmy)**
- **A:** The hill's edge has a light rim where it meets the grass, so it looks pasted onto the ground.
- **B:** A darker band of occlusion along the right-hand base makes the hill look heavier and better seated.
- In both, the cobblestone road stops cleanly at the hill. There's no buckled stone or pushed-up dirt, which you'd expect if the hill had just risen out of the ground.
- The characters are too small to judge feet or hooves touching the ground.

| | Scene | Terrain | Grounding |
|---|---|---|---|
| A | 6 | 5 | unknown |
| B | 6.5 | 5.5 | unknown |

**Why B wins:** Darker cavities and occlusion give the rock some sense of weight. Photographs almost never show surfaces as smooth and evenly lit as A's rock.

**Two most important improvements:**
1. **Ground the characters:** Add contact shadows and ambient occlusion under every boot and hoof. Also add foot placement that adjusts to the slope (foot IK), so feet sit on the angled rock instead of floating at a flat height. This is the weakest area in the eye-level shot.
2. **Give the hill real relief and a messy edge:** Use real displacement (or detailed normal maps) and stop the texture stretching on steep faces (for example with triplanar mapping). Where the hill meets the grass and the road, add torn turf, loose soil, scattered rubble and broken cobbles. That makes the rise look like a physical event rather than a smooth shape dropped into the scene.
