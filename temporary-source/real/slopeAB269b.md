# Blind A/B review: slope formations

Most pairs look nearly the same. I'm only calling small differences, and none of them is large enough to rule out lighting or vegetation noise.

| Pair | Weight/contact A / B | Realism A / B | Visible clue | Pick |
|---|---|---|---|---|
| **firstcrest** | 6 / 6.5 | 6 / 6.5 | In A, tall single grass blades stand on bare rock and hide the boots of the top-left soldiers. In B the grass is shorter and mossier, and the boots visibly sit on the ground. | B (slight) |
| **herocrest** | 6.5 / 6.5 | 7 / 7 | Horse stance, hoof placement on the rock and the red-shield infantry column look the same. B's right column is a little more spaced out. | Tie |
| **armycrest** | 6 / 6 | 7 / 7 | The 4×4 block on the rocky mound is identical from overhead. Scale reads the same against the wall and trees, and so does legibility. | Tie |
| **herobank** | 6.5 / 6.5 | 7 / 7 | The bottom-right red infantry overlap the bay horse in both builds. Hooves and shadows sit the same way on the dirt. | Tie |
| **firstmarch** | 6.5 / 6 | 6 / 6 | In A, the right soldier's boots sit on the ridge line. In B the same soldier's feet look slightly above the crest against the sky. | A (slight) |
| **heromarch** | 6 / 6 | 6.5 / 6.5 | The column order and the orange horses' rumps and shadows look the same. B's formation is slightly tighter. | Tie |

## Regressions
- **B, possibly:** the ridge-top infantry in firstmarch may be floating. It's subtle, so check it against a clean ground-contact shot.
- **A:** nothing new is wrong, but its sparse tall grass on rock looks fake (firstcrest).

## Issues in both builds
- At ridge level the infantry look too tall next to the horses, which makes the mounted units look small.
- Soldiers and horses overlap in the hero views.
- Overhead, the riders are a gray blob with little contrast. The orange horses are the only thing that stands out.

## Top two changes
1. **Ground contact on crests and edges:** add contact shadows or ambient occlusion under boots and hooves, and snap feet to the slope. This would fix B's possible float and make every unit feel heavier.
2. **Scale and spacing:** bring infantry height in line with the horses and add spacing so soldiers don't overlap mounts. Keeping vegetation density consistent would also help, along with better overhead contrast, such as team-color saddle cloths that are readable from above.

**Overall:** the builds are effectively tied. B looks slightly more natural on the grassy crest, and A has slightly better foot contact on the ridge.
