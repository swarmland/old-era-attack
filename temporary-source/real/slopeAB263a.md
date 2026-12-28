**Blind A/B Art Review** (1–10: **W** = weight/contact, **R** = photographic realism)

1. **firstcrest** ([Afirstcrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB263a/Afirstcrest.png), [Bfirstcrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB263a/Bfirstcrest.png)) — **A** (W A6/B5, R A6/B6)
   Rock foot contact holds in both; B shifts the 2nd and 4th soldiers into horses, hiding the chestnut horse's grounded legs visible in A.

2. **herocrest** ([Aherocrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB263a/Aherocrest.png), [Bherocrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB263a/Bherocrest.png)) — **Tie** (W A5/B5, R A6/B6)
   Near-identical beyond tiny bottom-left/idle shifts; both pitch uphill blue horses rigidly with backward-leaning riders and crowd the 3rd soldier under the grey horse's rump.

3. **armycrest** ([Aarmycrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB263a/Aarmycrest.png), [Barmycrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB263a/Barmycrest.png)) — **Tie** (W A7/B7, R A7/B7)
   Indistinguishable overhead; clear unit legibility and soft shadows anchor formations to the rocky hill, with slight left-column crowding against horse rumps.

4. **herobank** ([Aherobank.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB263a/Aherobank.png), [Bherobank.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB263a/Bherobank.png)) — **Tie** (W A6/B6, R A6/B6)
   Virtually identical; left horses stand solidly on dirt, while steep-bank red horses tilt rigidly uphill with backward-leaning riders and slightly compact horse scale.

5. **firstmarch** ([Afirstmarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB263a/Afirstmarch.png), [Bfirstmarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB263a/Bfirstmarch.png)) — **B** (W A3/B6, R A4/B6)
   In A, the rightmost soldier floats with sky under both boots above the crest; in B, his front boot plants on dirt and the chestnut horse sits lower.

6. **heromarch** ([Aheromarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB263a/Aheromarch.png), [Bheromarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB263a/Bheromarch.png)) — **Tie** (W A5/B5, R A6/B6)
   Only stride phase varies; both share hero-to-chestnut-horse clipping, right-flank infantry crowding, and soft grounded shadows on rocky dirt.

**Regressions:** Four ties. **A** regresses clearly in `firstmarch` (floating crest boots); **B** shows minor crowding regression in `firstcrest` (soldiers overlapping horses). Terrain shading, scale, and overhead legibility stay consistent.

**Top Two Changes:**
1. **Crest grounding & contact AO:** Snap roots to convex ridges with foot IK so boots never hover above skylines (`Afirstmarch`).
2. **Slope posture, plumb riders & clearance:** Flex horse legs instead of rigidly pitching rigs uphill, keep riders vertical (`herocrest`, `herobank`), and widen spacing to eliminate clipping (`Bfirstcrest`, `heromarch`).
