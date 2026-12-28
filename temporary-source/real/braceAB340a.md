### Blind Art Review

1. **First-Person Crest** ([Afirstcrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB340a/Afirstcrest.png) vs [Bfirstcrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB340a/Bfirstcrest.png)) — **Pick: B**
   - Weight/Grounding: A 6/10, B 7/10 | Photo Realism: A 7/10, B 7/10
   - Clue: In B, infantry two and three crouch wider and shift left into the slope, revealing the horse head and red shield behind soldier two, lowering the middle sword, and darkening boot grounding. Lighting and framing match; far-right soldier crowds closer to the horse.

2. **First-Person March** ([Afirstmarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB340a/Afirstmarch.png) vs [Bfirstmarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB340a/Bfirstmarch.png)) — **Pick: Tie**
   - Weight/Grounding: A 4/10, B 4/10 | Photo Realism: A 7/10, B 7/10
   - Clue: Visually identical. Rightmost soldier leans rigidly back with his front boot skimming the crest and shields held horizontally; middle infantry crowds the chestnut horse. Sky, mountains, and gun lighting look crisp.

3. **Hero-Follow Crest** ([Aherocrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB340a/Aherocrest.png) vs [Bherocrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB340a/Bherocrest.png)) — **Pick: A**
   - Weight/Grounding: A 6/10, B 5/10 | Photo Realism: A 7/10, B 5/10
   - Clue: B stamps harsh dark circular blobs under every hoof (glaring on center-right and bottom-right brown horses on bright rock) and pitches steeper, cropping the lake and horizon. Both crowd left infantry behind steeply tilted horses.

4. **Hero-Follow March** ([Aheromarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB340a/Aheromarch.png) vs [Bheromarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB340a/Bheromarch.png)) — **Pick: Tie**
   - Weight/Grounding: A 5/10, B 5/10 | Photo Realism: A 7/10, B 7/10
   - Clue: Poses, tight nose-to-tail cavalry crowding, lighting, and soft contact match identically (no dark hoof blobs in B), except a slight downward camera shift crops more of the top-left giant.

5. **Army-Command Crest** ([Aarmycrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB340a/Aarmycrest.png) vs [Barmycrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB340a/Barmycrest.png)) — **Pick: A**
   - Weight/Grounding: A 7/10, B 5/10 | Photo Realism: A 8/10, B 6/10
   - Clue: Framing and sun shadows match, but B stamps black dot-like shadow discs beneath every hoof and right-flank boot, making units look like pinned miniatures.

6. **Army-Command March** ([Aarmymarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB340a/Aarmymarch.png) vs [Barmymarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB340a/Barmymarch.png)) — **Pick: Tie**
   - Weight/Grounding: A 6/10, B 6/10 | Photo Realism: A 8/10, B 8/10
   - Clue: Visually identical. Long sun shadows ground the formation with strong lighting realism, though columns clump tightly on the crown with right infantry overlapping cavalry.

### Regressions (Build B)
- Harsh circular hoof/boot blobs in hero and army crest views break realism and grounding.
- Steeper camera pitch in B hero crest crops lake/horizon depth.
- Far-right infantry in B first-person crest crowds tighter into the adjacent horse.

### Two Changes
1. **Replace dark contact blobs with soft, sunlight-attenuated AO and slope IK:** keep shadows subtle in direct sun and align feet/hooves to terrain normals.
2. **Improve march posture and spacing:** add uphill torso lean, natural shield carry, firmer foot contact, and wider infantry-cavalry clearance.
