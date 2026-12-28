**Summary**
Overall: **B** (4 B, 2 Tie). Lighting, materials, terrain, and camera framing are identical across builds; no shading differences appear. B improves weight, pose, and sightlines on slopes by squaring mounts horizontally across contours instead of pitching them uphill.

**Pair Scores** (WG: Weight & Grounding, PR: Photorealism)

1. **First-person crest** ([Afirstcrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB363a/Afirstcrest.png), [Bfirstcrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB363a/Bfirstcrest.png)) — **B** | A: WG 5/10, PR 6/10; B: WG 7/10, PR 6/10
   A's rightmost chestnut pitches steeply uphill with its nose jammed behind the grey horse's rump; B levels both across the ridge, revealing an opposing brown rider. Hunched infantry and lighting match.

2. **First-person bank** ([Afirstbank.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB363a/Afirstbank.png), [Bfirstbank.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB363a/Bfirstbank.png)) — **B** | A: WG 5/10, PR 6/10; B: WG 6/10, PR 6/10
   On the left bank, A's brown and tan mounts stand broadside across the slope, hiding the midground; B turns both toward the opposing line, revealing a red-shield soldier. Right standing infantry (stiff boots on dirt) match.

3. **Hero follow crest** ([Aherocrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB363a/Aherocrest.png), [Bherocrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB363a/Bherocrest.png)) — **B** | A: WG 5/10, PR 6/10; B: WG 7/10, PR 7/10
   A's lower mounts (bottom-left chestnut, bottom-right bays) twist diagonally uphill as if climbing; B squares them horizontally with level spines and planted hooves.

4. **Hero follow bank** ([Aherobank.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB363a/Aherobank.png), [Bherobank.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB363a/Bherobank.png)) — **Tie** | A: WG 6/10, PR 6/10; B: WG 6/10, PR 6/10
   Hero, infantry, foreground mounts, lighting, and shadows match; only the top rear horses rotate slightly in B, with negligible visual change.

5. **Army command crest** ([Aarmycrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB363a/Aarmycrest.png), [Barmycrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB363a/Barmycrest.png)) — **B** | A: WG 6/10, PR 7/10; B: WG 8/10, PR 7/10
   A's cavalry columns pinch upward into a V; B squares lower ranks east-west across the summit, giving cleaner silhouettes and resting formation weight.

6. **Army command bank** ([Aarmybank.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB363a/Aarmybank.png), [Barmybank.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB363a/Barmybank.png)) — **Tie** | A: WG 7/10, PR 7/10; B: WG 7/10, PR 7/10
   Only the top opposing pair aligns slightly straighter in B; grounding, contact, framing, and lighting read identically at command altitude.

**Regressions in B**
Squaring mounts swings hindquarters toward rear infantry: in [Bherocrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB363a/Bherocrest.png), grey and chestnut blue horses crowd shields behind them and the lower-middle red horse's tail brushes a red shield; in [Bfirstbank.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB363a/Bfirstbank.png), the far-left brown tail crowds a sword hand.

**Two Changes**
1. **Increase cavalry-infantry spacing and pose variety:** Add ~0.7m clearance behind horse tails to stop shield crowding, and break cloned stances and crisp white uniform repetition with grime and asymmetrical rest poses.
2. **Add slope foot-IK and tight contact AO:** Keep infantry upright with bent-knee IK (fixing hunched crest stances and stiff bank boot contact) and replace soft ground blobs with crisp hoof/boot micro-shadows.
