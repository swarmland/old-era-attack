### Blind A/B Review

1. **First-Person Crest** ([Afirstcrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB362a/Afirstcrest.png), [Bfirstcrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB362a/Bfirstcrest.png)) — **Tie**
- Weight & Grounding: A 4/10, B 4/10 | Photographic Realism: A 5/10, B 5/10
- Clue: Framing, lighting, armor shading, sky, and faint blob boot shadows match. Only slight idle-phase drift appears: the far-left soldier's skirt compresses and a red shield peeks beside the center soldier's right hem in B. Both suffer slope foot-skating, stiff horses, and shield-to-flank crowding.

2. **First-Person March** ([Afirstmarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB362a/Afirstmarch.png), [Bfirstmarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB362a/Bfirstmarch.png)) — **Tie**
- Weight & Grounding: A 3/10, B 3/10 | Photographic Realism: A 5/10, B 5/10
- Clue: Both show the crest-top lead soldier leaning stiffly back with flat boots and zero ground shadow. Only stride timing shifts: the middle soldier's rear boot kicks higher in A, while the bottom-left background rider advances further into view in B.

3. **Hero Follow Crest** ([Aherocrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB362a/Aherocrest.png), [Bherocrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB362a/Bherocrest.png)) — **Tie**
- Weight & Grounding: A 5/10, B 5/10 | Photographic Realism: A 6/10, B 6/10
- Clue: Visually identical in lighting, poses, framing, and shading. Soft under-hoof darkening beats first-person contact, yet rigid symmetry crowds left infantry against horse rumps on rocky slopes without crisp cast shadows matching nearby trees.

4. **Hero Follow March** ([Aheromarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB362a/Aheromarch.png), [Bheromarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB362a/Bheromarch.png)) — **Tie**
- Weight & Grounding: A 6/10, B 6/10 | Photographic Realism: A 6/10, B 6/10
- Clue: Visually identical. Long directional shadows across the right dirt path improve weight and lighting cohesion, though the lead left-center horse still crowds the summit boulder and marching poses stay synchronized and stiff.

5. **Army Command Crest** ([Aarmycrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB362a/Aarmycrest.png), [Barmycrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB362a/Barmycrest.png)) — **Tie**
- Weight & Grounding: A 6/10, B 6/10 | Photographic Realism: A 6/10, B 6/10
- Clue: Visually identical. High framing hides minor contact flaws, but the symmetric troop grid sits artificially atop an abrupt rocky mound interrupting the cobblestone road, with muted troop shadows.

6. **Army Command March** ([Aarmymarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB362a/Aarmymarch.png), [Barmymarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/shadeAB362a/Barmymarch.png)) — **Tie**
- Weight & Grounding: A 7/10, B 7/10 | Photographic Realism: A 7/10, B 7/10
- Clue: Visually identical. Cohesive parallel shadows trailing upper-right anchor elevation and daylight realism well, though units bunch tightly against the northern boulder.

### Regressions
No art, lighting, framing, or grounding regressions appear between A and B; only tiny live-animation offsets occur in first-person shots (peeking red shield in Bfirstcrest; higher rear-boot overlap in Afirstmarch). Across both builds, close-up summit grounding trails march views due to missing directional shadows and uncompensated slopes.

### Two Changes
1. **Directional Shadows & Slope IK:** Enable sun-aligned unit shadows with tight contact AO at close range, and align feet, hooves, and torso pitch to terrain normals so crest-top troops stop floating.
2. **Spacing & Pose Staggering:** Increase unit/boulder clearance and desynchronize idle/march cycles to fix horse-infantry crowding, boulder clipping, and rigid grid silhouettes.
