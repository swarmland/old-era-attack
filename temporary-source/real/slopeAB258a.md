**Pair Reviews** *(W: Weight/Contact, R: Realism; 1–10)*

- **firstcrest** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB258a/Afirstcrest.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB258a/Bfirstcrest.png)): A W6 R6, B W6 R6 — **Tie**. Center soldier’s boots meet grey rock identically (slight camera pitch shift in B); flat ankles and stretched rock cap realism.
- **herocrest** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB258a/Aherocrest.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB258a/Bherocrest.png)): A W5 R6, B W5 R6 — **Tie**. Identical poses; uphill tan and white horses pitch steeply like rigid tilted figures, and red infantry stand stiffly on steep rock despite solid scale.
- **armycrest** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB258a/Aarmycrest.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB258a/Barmycrest.png)): A W7 R7, B W7 R7 — **Tie**. Overhead grounding and shadows match (distant background NPCs shift). Ranks read cleanly, though blue infantry blend into shaded grey rock on the left.
- **herobank** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB258a/Aherobank.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB258a/Bherobank.png)): A W7 R7, B W7 R7 — **Tie**. Identical placements on gentler terrain; bottom-left soldier and red bay horses show cleaner contact, calmer horse pitch, and cohesive scale.
- **firstmarch** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB258a/Afirstmarch.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB258a/Bfirstmarch.png)): A W6 R6, B W3 R4 — **A**. In B, the rightmost crest soldier visibly floats with sky under both boots and the chestnut horse perches higher over the ridge; in A, his front boot meets the crest.
- **heromarch** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB258a/Aheromarch.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB258a/Bheromarch.png)): A W6 R7, B W6 R7 — **Tie**. Ground shadows anchor hooves and boots similarly; only a slight timing offset alters how closely the foreground chestnut horse overlaps the hero.

**Regression:** **Build B regresses** in `firstmarch` (floating crest soldier). Build A does not regress; the other five pairs show no substantive difference.

**Top Two Changes:**
1. Fix convex-crest vertical grounding (removing B’s floating silhouette) and add boot/hoof contact shadows plus slope-aware ankle IK.
2. Soften rigid uphill horse pitch (`herocrest`) with shoulder/haunch articulation, and improve close-up rock detail plus blue-infantry contrast for overhead legibility.
