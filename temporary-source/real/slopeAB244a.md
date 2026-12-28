**Blind Art Review** (W = Weight/Contact, R = Realism; 1–10)

1. **firstcrest** ([Afirstcrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB244a/Afirstcrest.png) / [Bfirstcrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB244a/Bfirstcrest.png)) — **Tie** (W: A 7, B 7; R: A 7, B 7)
   Only a slight camera-pitch shift differs; relative to terrain, the center rock soldier's boots and upper crest horses' hind hooves plant identically.

2. **herocrest** ([Aherocrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB244a/Aherocrest.png) / [Bherocrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB244a/Bherocrest.png)) — **Tie** (W: A 6, B 6; R: A 7, B 7)
   Visually identical. Left-slope tan and white horses pitch rigidly uphill like stiff boards despite hoof contact, while right-crest units sit solidly with crisp shadows.

3. **armycrest** ([Aarmycrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB244a/Aarmycrest.png) / [Barmycrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB244a/Barmycrest.png)) — **Tie** (W: A 7, B 7; R: A 7, B 7)
   Identical overhead framing and grounding shadows. Scale and terrain read cleanly, though dark horses and grey infantry blend into stone with muted faction color.

4. **herobank** ([Aherobank.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB244a/Aherobank.png) / [Bherobank.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB244a/Bherobank.png)) — **Tie** (W: A 7, B 7; R: A 7, B 7)
   Feet, hooves, shadows, and natural bank horse posture match. B shifts left-side blue units slightly down-left, exposing the tan horse's flank behind the white horse's rider with less crowding.

5. **firstmarch** ([Afirstmarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB244a/Afirstmarch.png) / [Bfirstmarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB244a/Bfirstmarch.png)) — **A** (W: A 6, B 2; R: A 6, B 3)
   In B, the rightmost crest infantryman floats clearly above the ridge with distant mountains visible under both boots; the chestnut horse and adjacent soldier also ride higher off the slope than in A.

6. **heromarch** ([Aheromarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB244a/Aheromarch.png) / [Bheromarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB244a/Bheromarch.png)) — **Tie** (W: A 7, B 7; R: A 7, B 7)
   B's foreground orange horse sits slightly closer to the hero's plume, but boots, hooves, terrain contact, and cast shadows match in grounding quality.

**Regression:** Build B regresses sharply in `firstmarch` (midair floating on the ridge silhouette). Build A shows no regression.

**Top Two Changes:**
1. Fix B's ridge-crest grounding/height regression so boots and hooves stay planted on convex slopes.
2. Soften steep-slope horse pitch (`herocrest`) with leg/joint flexion instead of rigid tilting, and lift faction contrast against dark rock for overhead legibility (`armycrest`).
