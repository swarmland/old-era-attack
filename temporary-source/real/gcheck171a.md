**Overall:** Builds **A** and **B** are visually indistinguishable across all 12 images (matching lighting, poses, shadows, and terrain), giving a **tie** on every camera.

**First person — Tie**
- **A/B scores:** Weight/grounding **5/5**, Terrain **5/5**, Realism **5/5**
- **Evidence:** In *crest*, the center-right blue soldier's uphill boot clips slightly into craggy rock with weak contact shadows and spiky grass. In *bank*, the smooth, texture-stretched dome leaves the rightmost soldier's boots perched lightly on the skyline rim. The stylized purple-gold pistol clashes with medieval troops, hurting photorealism.
- **Occlusion:** Severe in both—foreground blue infantry block cavalry and red troops in *crest*, while the summit crest hides nearly all far-side troops in *bank*.

**Hero follow — Tie**
- **A/B scores:** Weight/grounding **5/5**, Terrain **5/5**, Realism **6/6**
- **Evidence:** In *crest*, tan and grey horses pitch stiffly uphill on rocks while infantry stand strictly vertical, anchored only by soft circular shadow blobs. In *bank*, a smooth tan cap transitions abruptly to cracked grey rock and flat grass, with red cavalry pitched steeply on the rim. Haze and armor read well, but plastic speculars and uniform blobs limit realism.
- **Occlusion:** Moderate in *crest* (hero pressed against the center-right horse); severe in *bank*, where the hero is buried between horses and rear cavalry/red infantry overlap heavily.

**Overhead command — Tie**
- **A/B scores:** Weight/grounding **6/6**, Terrain **4/4**, Realism **5/5**
- **Evidence:** In *crest*, directional shadows anchor the spaced grid, but the circular mound abruptly severs the straight cobblestone road on both sides. In *bank*, concentric terracing rings show across the southwest rocky face as troops clump on the northeast rim.
- **Occlusion:** Low in *crest*; high in *bank* from tight crowding on the northeast slope.

**Two most important improvements:**
1. **Naturalize terrain and road:** Break circular dome symmetry, bald-cap texture stretching, and *bank* terracing rings; grade or curve the cobblestone road rather than severing it.
2. **Fix slope grounding and spacing:** Replace soft hoof/boot blobs with crisp contact occlusion plus slope-conforming IK, and preserve *bank* spacing to eliminate troop/hero overlap.
