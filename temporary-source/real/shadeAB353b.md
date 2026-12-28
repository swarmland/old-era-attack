# Blind A/B review: 12 renders (first person, hero follow, army command)

**Overall:** In every pair, A and B have the same camera, terrain, lighting, poses and unit placement. The one consistent visible difference is the heraldry. B draws a sharper, higher-contrast white saltire on the blue tabards and adds white crosses to the red team's tabards and shields. I found no change to weight, contact or crowding.

| Pair | Weight & grounding A / B | Realism A / B | Pick |
|---|---|---|---|
| First person, crest | 5 / 5 | 6 / 6 | Tie |
| First person, march | 5 / 5 | 6.5 / 6.5 | Tie |
| Hero, crest | 6 / 6 | 6.5 / 6 | A (slightly) |
| Hero, march | 6 / 6 | 6.5 / 6.5 | Tie |
| Army, crest | 6.5 / 6.5 | 7 / 7 | Tie |
| Army, march | 6.5 / 6.5 | 7 / 7 | Tie |

**Visible clues**
- **First person, crest:** In both, the infantryman near the centre stands on a steep boulder face with straight legs and no lean into the slope, so he looks placed rather than balanced. The two horses on the skyline are cropped and stacked behind the climbers. B's crosses are crisper; his stance may also be slightly wider, but it's too close to call. Weight reads the same.
- **First person, march:** In both, the figure on the crest holds his shield flat out to the side, stiff-legged with no stride, which reads like a T-pose. The horse at lower left cuts into a soldier. B's tabards read better from a distance, and nothing else differs.
- **Hero, crest:** The horses form a tight ring with heads almost touching riders, and the infantry are squeezed between the horses' flanks. That crowding appears in both. In B, the red team's tabards on the shaded right side show bright white crosses that don't darken with the shade, so they look like flat decals. That's why I score B slightly lower.
- **Hero, march:** In both, the column follows the slope well and the cast shadows fall correctly to the lower right. Horses stand nose to tail with no spacing. B's tabard crosses are clearer, which helps tell the teams apart but doesn't add realism.
- **Army, crest and march:** At this zoom the troops are a few pixels each, and I couldn't find any difference. Shadows and contact on the rock in both look convincing, while the march bunches into a tight blob with no files.

**Regressions (B vs A)**
1. B's white crosses look self-lit in shade (clearest in hero crest, right flank). They don't take the same shadowing as the cloth around them, which hurts the photographic look.
2. The B crosses are so clean and uniform that they read as printed onto the cloth rather than sewn or painted on. There's no wear and no variation with the cloth's folds.

No regressions in geometry or animation.

**Two changes I'd make**
1. **Make the heraldry take the scene lighting:** apply the cloth's own shading and ambient-occlusion darkening to the white crosses, and lower their brightness. That would keep B's readability gain without the decal look.
2. **Fix grounding on slopes and spacing:** tilt the hips and knees to match the slope where infantry stand on steep rock, and require a minimum gap of about half a body length between horses. That would remove the stiff posing on the crest and the head-to-rider overlaps in both builds.

**Verdict:** It's essentially a tie. B wins on telling the teams apart, A wins slightly on lighting in shade, and weight and grounding are unchanged.
