**Scores: Weight & Contact / Photographic Realism (1–10)**

1. **firstcrest** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB256a/Afirstcrest.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB256a/Bfirstcrest.png)): A 6/6, B 6/6 — **Tie.** Identical boot and hoof contact on the rocky crest (stiff ankles on center soldier); B only pitches the camera slightly higher, giving headroom above the top-center rider without altering grounding or terrain.

2. **herocrest** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB256a/Aherocrest.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB256a/Bherocrest.png)): A 5/6, B 5/6 — **Tie.** Left-slope tan and grey horses pitch steeply into rigid, rearing-like angles, crowding blue infantry behind them; right-slope infantry stand stiffly vertical. Contact, scale, and lighting match.

3. **armycrest** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB256a/Aarmycrest.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB256a/Barmycrest.png)): A 6/6, B 6/6 — **Tie.** Overhead shadows anchor troops identically. Horse silhouettes read well, but dark blue infantry blend into grey crest rock and the stone road ends abruptly at the mound.

4. **herobank** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB256a/Aherobank.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB256a/Bherobank.png)): A 7/7, B 7/7 — **Tie.** Left-bank horses sit more level with clear hoof and boot contact shadows on dirt; right-bank red horses pitch steeply uphill. Grounding, scale, and terrain match aside from a minor framing shift.

5. **firstmarch** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB256a/Afirstmarch.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB256a/Bfirstmarch.png)): A 6/6, B 2/4 — **A.** In B, the top-right soldier floats above a lower, smoother sandy crest with sky visible under both boots, and the chestnut horse's rear hooves skim the ridge; in A, his front boot meets the rockier crest.

6. **heromarch** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB256a/Aheromarch.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB256a/Bheromarch.png)): A 6/7, B 6/7 — **Tie.** Boots and hooves show consistent dark shadows on dirt; the plumed hero crowds the chestnut horse's right flank in both (plume slightly clearer in B from a minor positional offset).

**Regression:** **Build B regresses** in `firstmarch` (floating crest soldier above a lowered sandy hilltop); the other five pairs tie with no regression.

**Top Two Changes**
1. **Slope grounding & IK:** Fix crest foot snapping, clamp extreme whole-body horse pitch on steep slopes via leg/ankle IK, and tighten contact shadows.
2. **Legibility & terrain blending:** Boost blue-infantry contrast against grey rock overhead, widen hero-to-horse spacing, and blend the stone road cleanly over the hill.
