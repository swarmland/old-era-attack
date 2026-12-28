**Overall:** Builds **A** and **B** are visually indistinguishable across all 12 frames (identical geometry, poses, shadows, lighting), giving a **tie** on every camera.

### First Person — **Tie**
- **A / B Scores:** Weight & Grounding 5/5; Terrain 5/5; Realism 5/5.
- **Evidence:** In *crest*, boots touch mossy rock with faint contact darkening, yet troops stand rigidly vertical on steep inclines. In *bank*, the rightmost soldiers stand flat-soled atop the smooth dirt dome without clear directional shadows across the crown; the bald summit looks stretched against crisp mountains. The stylized pistol clashes with medieval lighting.
- **Occlusion:** **High** in both—the uphill angle and crest conceal inner cavalry and far-side red troops.

### Hero Follow — **Tie**
- **A / B Scores:** Weight & Grounding 4/4; Terrain 4/4; Realism 5/5.
- **Evidence:** In *crest*, left-flank horses (tan, white) pitch steeply nose-up with stiff legs and fuzzy oval hoof-shadow blobs; red infantry stand stiffly upright on steep rock. In *bank*, right-side horses pitch awkwardly downhill and the front chestnut horse rests on blotchy shadows over a bald sandy cap. Crisp tree shadows help, but cloned poses and harsh rock-grass seams hurt realism.
- **Occlusion:** **Moderate in *crest*** (hero pressed against a bay horse); **severe in *bank*** (foreshortening stacks cavalry and red infantry over the hero).

### Overhead Command — **Tie**
- **A / B Scores:** Weight & Grounding 5/5; Terrain 3/3; Realism 5/5.
- **Evidence:** Long cast shadows anchor troops in *crest* and *bank*, though the rigid 4×4 grid ignores slope contours. In both positions, an artificial circular rocky mound abruptly swallows the cobblestone road; *bank* also exposes concentric heightmap stair-stepping rings on the lower-left slope.
- **Occlusion:** **Low in *crest***; **high in *bank***, where steep flank foreshortening compresses rows into a dense cluster.

### Two Most Important Improvements
1. **Terrain & road integration:** Remove heightmap stair-stepping and replace the circular mound with an organic slope blending smoothly into grass without burying the cobblestone road.
2. **Slope-aware grounding & shadows:** Add foot/hoof IK, cavalry pitch limits on steep banks, and crisp contact/cast shadows replacing fuzzy hoof blobs.
