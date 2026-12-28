**Photographic Plausibility (World, 1–10)**
- First person (`first.png`): 5/10. Believable sky, haze, and cobblestones, undercut by chunky stylized pistol/glove, clumpy foliage, and stiff treant.
- Hero-follow (`hero.png`, `battle.png`, `site.png`): 6/10. Strong sun, crisp shadows, and detailed bridge/scaffolding, but miniature proportions, blob AO, and stretched mound mud break realism.
- Overhead (`army.png`, `orders.png`, `after.png`): 6.5/10. Cohesive stone, mud ruts, and grass read best from above; mild tiling and flat unit shadows hold it back.

**Tactical UI Readability (Separate):** 8/10. Clear faction colors, brackets, waypoint path, and `ending.png` hierarchy; tight squad HP bars overlap slightly in `orders.png`.

**Game Feel Objectives (1–10)**
1. Camera & perspective: 7. Clean framing across views; `first.png` weapon feels oversized, `army.png` flattens wall height.
2. Weight & grounding: 5. Solid flat-road shadows (`hero.png`, `site.png`), but `battle.png` mounts/feet sit stiffly on steep dirt with blob AO.
3. Hit feedback: 4 (motion/shake unknown). `orders.png` shows an orange burst, but no sparks, stagger, or HP drop.
4. Terrain & water: 6.5. Appealing stepping-stone stream, lily pads, and wheel ruts (`hero.png`, `orders.png`); stretched dome mud and abrupt grass edge (`battle.png`).
5. Spatial audio & footfalls: Unknown (still captures).
6. Construction: 7.5. `site.png` reads via rafters, scaffolding, planks, and builder beside a finished twin; lacks disturbed earth/sawdust.
7. Impact marks: 6. `orders.png` to `after.png` leaves a clear soot patch, though flat/feathered without cratering or embers.
8. Atmosphere & lighting: 7. Cohesive warm sun, long shadows, and mountain haze (`first.png`); bridge lanterns cast no visible local light.
9. Commands: 7.5. Dashed path, "March" chevron, and command bar (`orders.png`) communicate intent cleanly.
10. Match ending: 7. `ending.png` is legible and structured (Regicide, K/D/A, gold CTA), though restrained.

**Frame Verification**
- `first.png`: Burgundy-gold pistol with cyan rear disc; antlered treant with green diamonds right.
- `hero.png`: Hooded blue-staff mage beside lanterned bridge and lily-pad stepping stones.
- `army.png`: Courtyard 8-point gold star; teal circle-diamond aura outside east gate.
- `battle.png`: Red-plumed knight between blue/red-lion cavalry on steep dirt dome.
- `site.png`: Straw-hatted builder at raftered cottage beside red-shingled house and gold-ore pile.
- `orders.png`: Clock 00:00, orange burst in enemy squad, "March" chevron.
- `after.png`: Clock 00:01, dark scorch mark after enemy shifts northeast.
- `ending.png`: Victory Regicide at 10:33; Vanguard 1/0/0, Grove King 0/1/0, gold PLAY AGAIN.

**Top 3 Actionable Art Changes**
1. Slope grounding & dome shader (`battle.png`): Align mounts/feet to normals, replace blob AO with contact shadows, add triplanar blending.
2. FPS viewmodel (`first.png`): Refine pistol/glove bevels and PBR wear to match world fidelity.
3. Grounded FX & bounce light: Add embers/grit to impacts (`orders.png`/`after.png`), foundation dirt (`site.png`), and warm lantern light pools (`hero.png`).
