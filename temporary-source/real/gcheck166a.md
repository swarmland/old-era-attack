**Scores (Weight & Grounding / Terrain Plausibility / Whole-Scene Realism)**
- **First Person:** A 5/7/5, B 4/4/4 — **Prefer A**
- **Hero Follow:** A 5/6/5, B 4/4/4 — **Prefer A**
- **Overhead Command:** A 6/4/6, B 5/3/4 — **Prefer A**

**First Person (Prefer A):**
In **crest**, A keeps a cohesive rocky slope; B smears stretched white cobblestones down the lower-right slope under the rightmost soldier. Both clip infantry uphill knees into rock and perch cavalry precariously. In **bank**, A’s muted earthy crest grounds boots and horse hooves cleanly; B’s overexposed pavers warp over the hump. **Occlusion:** Severe in both—blue troops and the ridge hide the hero and nearly all red units (worse in B’s bank, hiding horse legs visible in A).

**Hero Follow (Prefer A):**
In **crest**, A shows unified rock and tighter hoof shadows; B bleeds white road blotches through lower rocks with fuzzy dark hoof blobs. In **bank**, A’s weathered pavers ground the foreground orange horse naturally; B’s chalky stone exaggerates smudgy hoof blobs. Both rigidly pitch sloped horses uphill without leg flexion. **Occlusion:** Heavy in **bank**—foreground horses hide the red-haired hero and rear red infantry (A’s lower angle worsens bank occlusion and crops bottom **crest** troops; B’s higher angle reveals more troops, though the hero stays buried).

**Overhead Command (Prefer A):**
Both drop an artificial mound onto a straight road. In **crest**, A buries the road cleanly; B leaks speckled white blotches under the bottom row, muddying contact. In **bank**, A leaves a disconnected summit paver patch, yet B’s road arcs like a glowing white decal stretched over steep rock. **Occlusion:** Low in **crest**; moderate in **bank**, as right-side red infantry bunch behind sloped horses in shadow and the hero squeezes between center mounts.

**Two Most Important Improvements**
1. **Slope-aware limb IK and contact shadows:** Flex cavalry and infantry legs on slopes to fix rigid mount tilting and shin clipping, using tight contact shadows instead of fuzzy blobs.
2. **Road-terrain blending and exposure:** Match paver albedo and lighting to surrounding ground, grading or weathering road transitions naturally across slopes.
