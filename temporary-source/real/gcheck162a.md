Builds A and B are visually indistinguishable across all twelve images, yielding identical scores and ties per camera.

**First Person (crest, bank)**
- **Scores (A/B):** Weight/grounding 4/4; Terrain plausibility 5/5; Photographic realism 5/5. **Preference:** Tie.
- **Evidence:** In crest, troops stand stiffly upright on steep rock—the center soldier’s uphill boot clips the boulder, with weak boot/hoof anchoring. In bank, the rightmost soldier stands flat-footed atop a smooth, smeared dome without ankle adaptation. Sky and mountains look credible, but the stylized pistol and stretched rock hurt realism.
- **Occlusion:** Heavy in bank (hill brow and foreground infantry hide most cavalry and red troops); moderate in crest (foreground blocks rear red riders).

**Hero Follow (crest, bank)**
- **Scores (A/B):** Weight/grounding 3/3; Terrain plausibility 4/4; Photographic realism 4/4. **Preference:** Tie.
- **Evidence:** Weakest grounding. In crest, left horses tilt rigidly upward over fuzzy dark hoof blobs, and the center horse’s muzzle nearly clips the hero. In bank, horses pitch sharply downhill/uphill with straight legs on a smeared summit while flank infantry stand rigidly upright on steep drop-offs.
- **Occlusion:** Severe in bank (foreground blue horses nearly hide the central hero and stack over rear ranks); minor edge cropping in crest.

**Overhead Command (crest, bank)**
- **Scores (A/B):** Weight/grounding 5/5; Terrain plausibility 3/3; Photographic realism 5/5. **Preference:** Tie.
- **Evidence:** Long sun shadows off the right slope (bank) aid macro grounding, though rim-perched troops still read like miniature tokens. Both views expose a glaring flaw: an artificial circular mound abruptly cuts across the straight cobblestone road, with bank clearly revealing concentric rock rings.
- **Occlusion:** Minimal in crest; notable vertical bunching in bank obscures the hero and interior cavalry.

**Two Most Important Improvements**
1. **Slope-aware limb IK and contact shadows:** Replace rigid horse tilting and fuzzy blob shadows with per-foot/hoof IK (stopping rock clipping) and crisp, sun-aligned contact AO.
2. **Natural terrain and road integration:** Replace the abrupt, concentrically terraced, smeared mound cutting the cobblestone road with sharper, organic landforms roads route around.
