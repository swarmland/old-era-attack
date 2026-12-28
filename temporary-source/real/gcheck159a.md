Scores (1–10): **W** weight/grounding, **T** terrain plausibility, **R** photographic realism.

**First Person (`firstcrest`, `firstbank`) — Prefer B**
A: W5/T4/R5 | B: W6/T6/R6
- `crest`: B projects dappled tree shadows onto the left rocky slope (flatly lit in A), boosting depth, though B's orange horse perches awkwardly on the right edge. `bank`: A's smooth dirt dome leaves the rightmost soldier perched; B's broader flagstone plateau grounds him and the full orange horse with clearer contact shadows. Sparse grass-through-rock and the stylized pistol hurt realism in both.
- Occlusion: Steep `crest` terrain and blue ranks hide nearly all red troops; B's higher ridge also crops the top-left soldier's head/torso. In `bank`, blue units mask red troops/hero, and A's dome hides the orange horse's legs (visible in B).

**Hero Follow (`herocrest`, `herobank`) — Prefer B**
A: W5/T5/R6 | B: W6/T6/R6
- `bank`: A's narrow curved cobble strip pitches the orange horse downhill and stair-steps blue infantry; B's wider flat stone summit levels blue cavalry and front infantry solidly. `crest`: B adds left-slope shadow contrast, though blue horses in both tilt rigidly ~35° uphill (matching red horses on `bank`'s steep east slope).
- Occlusion: `Aherobank` nearly buries the hero behind the orange horse/rider; `Bherobank` exposes her head/torso, though red cavalry still block red infantry. `Bherocrest` crops the bottom-left blue soldier out of frame.

**Overhead Command (`armycrest`, `armybank`) — Prefer B**
A: W6/T4/R6 | B: W7/T5/R7
- Both: B wraps western tree shadows and rock strata across the mound (faint/absent in A). `Barmybank` expands A's tiny apex cobble patch into a paved plateau, though the circular mound still artificially severs the straight road in both.
- Occlusion: `crest` reads cleanly; `bank`'s steep east face bunches red cavalry over red infantry and crowds the hero.

**Two Most Important Improvements**
1. **Slope-aware grounding:** Add infantry foot-IK and clamp horse pitch to eliminate rigid ~35° uphill tilting on steep banks.
2. **Terrain-road blending:** Smoothly blend the mound and grade/divert the cobblestone road instead of severing it with a circular bump.
