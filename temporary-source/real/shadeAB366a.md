**Summary:** Lighting, materials, terrain, and framing match between A and B. Differences appear on the three crest views (cavalry yaw/crowding) and one midground detail in first-person march; hero-follow march and army-command march are identical. **Overall: A.**

1. **First-Person Crest** ([Afirstcrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB366a/Afirstcrest.png), [Bfirstcrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB366a/Bfirstcrest.png)) — **Pick: A**
Weight/Grounding: A 5.5/10, B 5.0/10 | Realism: A 6.5/10, B 6.0/10
Both share identical lighting and stiff, hunched infantry with weak boot-to-rock contact. A leaves the red lion shield readable past the tan horse and separates the right horses. In B, the grey horse swings obliquely, its rump/tail crowding the center soldier and brown horse, while the far-right bay shifts behind the foreground shield.

2. **First-Person March** ([Afirstmarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB366a/Afirstmarch.png), [Bfirstmarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB366a/Bfirstmarch.png)) — **Pick: A**
Weight/Grounding: A 4.5/10, B 4.0/10 | Realism: A 6.0/10, B 5.5/10
Nearly identical: rigid shield poses and a stiff rightmost soldier skimming the bare crest. Only visible difference: right of the center soldier's knees, A shows a smooth downward dark tail/limb curve, whereas B shows an awkward horizontal bent protrusion toward the bay horse's knee.

3. **Hero-Follow Crest** ([Aherocrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB366a/Aherocrest.png), [Bherocrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB366a/Bherocrest.png)) — **Pick: A**
Weight/Grounding: A 6.5/10, B 6.0/10 | Realism: A 7.5/10, B 7.0/10
Identical sunlight and soft hoof-to-rock occlusion. A frames opposing cavalry cleanly facing the plumed hero. B twists lower/middle horses uphill: the bottom-left bay avoids side-hilling, but the tan horse jams behind the top dark horse's rump, the right orange horse noses into the top-right horse's chest, and the middle-right horse turns off the hero.

4. **Hero-Follow March** ([Aheromarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB366a/Aheromarch.png), [Bheromarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB366a/Bheromarch.png)) — **Pick: Tie**
Weight/Grounding: A 6.5/10, B 6.5/10 | Realism: A 7.5/10, B 7.5/10
Visually identical. Strong sunlight and cast shadows help realism, but horses pinch the hero and cross boulders with uniform poses and soft hoof contact.

5. **Army-Command Crest** ([Aarmycrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB366a/Aarmycrest.png), [Barmycrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB366a/Barmycrest.png)) — **Pick: A**
Weight/Grounding: A 7.0/10, B 6.5/10 | Realism: A 8.0/10, B 7.5/10
Identical lighting and framing. A holds clean opposing ranks; B skews lower/middle horses into a tight inward V, twisting the bottom-left bay out of line and pinching neighbors.

6. **Army-Command March** ([Aarmymarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB366a/Aarmymarch.png), [Barmymarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB366a/Barmymarch.png)) — **Pick: Tie**
Weight/Grounding: A 7.0/10, B 7.0/10 | Realism: A 8.0/10, B 8.0/10
Visually identical. Long cast shadows ground mass effectively, though troops bottleneck near the top boulder and dark mound shadow hides right-flank footing.

**Regressions (B):** Crest horse twists cause nose-to-rump/chest crowding, overlap silhouettes, and break hero framing; [Bfirstmarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB366a/Bfirstmarch.png) adds an awkward bent protrusion behind the center soldier.

**Two Changes:**
1. **Slope IK and contact shadows:** Add foot/hoof terrain IK, pose/lean variation, and darker contact occlusion beneath boots and hooves (especially crest-ridge infantry).
2. **Formation clearance:** Enforce horse spacing and hero buffer radii so summit and march formations avoid bunching.
