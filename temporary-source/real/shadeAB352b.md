# Blind A/B review: summit at rest and on the march

**Summary:** Each A/B pair uses the same camera, poses, unit placement, lighting direction and shadows. I could not see any difference in the troops, horses, contact points or crowding. The only change I could see is in the ground surface. B adds a fine, regular crosshatch or dither grain to dirt and grass. Up close it reads as a screen-door pattern rather than natural detail.

| Pair | Weight/grounding A / B | Photo realism A / B | Concrete clue | Pick |
|---|---|---|---|---|
| First person, crest | 5 / 5 | 6 / 5 | In B, the dirt in the lower-left foreground and around the front rock has a visible mesh-like grain. A's dirt is smoother and more organic. Boots on the rock slope are identical in both: the front soldier's feet sit on the rock edge without bending to it. | A |
| First person, march | 5 / 5 | 6 / 5.5 | In B, the bare summit dirt on the right shows the same regular hatching. The figures standing against the sky have the same small foot shadows in both, so they feel light either way. | A (slight) |
| Hero, crest | 6 / 6 | 6.5 / 6.5 | The horse hooves, the rock seams and the ring of cast shadows look identical. I could not find a clear difference at this distance. | Tie |
| Hero, march | 6 / 6 | 6.5 / 6.5 | The orange horses' shadows fall across the rocks the same way in both, and the grass and dirt look the same. | Tie |
| Army, crest | 6 / 6 | 7 / 6.5 | B's meadow and the summit's earth look slightly grainier and noisier. The tree shadows and the unit cluster are unchanged. | A (slight) |
| Army, march | 6 / 6 | 7 / 6.5 | Same as the crest shot: B's grass in the lower-left quadrant has more high-frequency noise. The column's shape and shadows are identical. | A (slight) |

**Weight, pose and contact (same in both builds):**
- In first person, the infantry stand upright on a steep rock slope. Their legs don't bend for the incline and there are no darkened contact patches under their boots, so they look placed rather than planted.
- In the march shots, the soldiers on the summit hold their shields stiffly out to the side, the same pose in both builds. It reads more like a mannequin than a marching stride.
- The hero-view crest packs horses and infantry nearly flank to flank on the rock. It's plausible, but the horses would have no room to shift their weight.
- Lighting is consistent across all six pairs: low sun from upper right with long shadows. These are the strongest grounding cue in the overhead views.
- Framing: the first-person weapon covers the lower-right corner in all four first-person shots, and in the crest view it partly hides the nearest soldier's contact with the ground.

**Regressions:**
1. B's terrain grain is the one regression I can see. It looks like ordered dithering or a tiling detail normal map at too high a frequency, and it's clearest in close first-person shots.
2. Nothing in B fixes the existing problems with how the units sit on the ground.

**Two recommended changes:**
1. Fade out B's new high-frequency terrain detail with distance and lower its contrast, or remove it. If it's dithering, run temporal anti-aliasing over it so the pattern doesn't stay visible.
2. Add contact grounding: soft contact shadows or ambient occlusion under feet and hooves, and leg poses that adjust to the slope. That would give both builds real weight on the rocky summit.

**Overall:** A is slightly ahead on photographic realism because its terrain is cleaner. Weight and grounding are tied in every pair. The difference between the builds is small, and because the pairs are so close I may have missed other subtle changes.
