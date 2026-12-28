# Blind A/B review: slope and crest captures

I looked at all twelve images. Troop poses and placements look the same in both builds. The only consistent difference is the terrain: B adds raised rock slabs and scattered pebbles, and A blends the rock into the slope texture.

| Pair | Weight/contact A / B | Realism A / B | Concrete clue | Pick |
|---|---|---|---|---|
| firstcrest | 6 / 6.5 | 6 / 6.5 | The rock under the right-centre infantry is a shaded, solid boulder in B. In A it reads as a flat texture. | B |
| herocrest | 6 / 6 | 6 / 6.5 | The rim boulders in B add edge occlusion and make the hill read as a raised mound. Horses and hooves look the same in both. | B (slight) |
| armycrest (overhead) | 6 / 6 | 6.5 / 5.5 | B's slabs fan out like evenly spaced paving or scales, which looks artificial. The units are about equally easy to read in both. | A |
| herobank | 6 / 6.5 | 6 / 6.5 | B's pebbles give a sense of scale next to the infantry. In B the front chestnut horse's hooves sit near the edge of a slab, so they may clip into it. That's worth checking. | B |
| firstmarch | 6 / 6 | 6 / 6 | B's pebbles all look the same size, like pasted-on cut-outs. The crest soldier's feet look about equally grounded in both. | Tie |
| heromarch | 6 / 6.5 | 6 / 6.5 | The slab outcrop at the bottom centre of B makes the slope look stronger. Cavalry sit the same way in both. | B (slight) |

**Regression:** B looks worse only from the overhead camera (armycrest), where the regular slab layout makes the terrain look artificial. None of the stills show a regression in the troops. I didn't judge movement quality from these stills.

**Shared weaknesses (both builds):**
- Infantry and horses stand straight up on steep slopes, with no lean or uneven weight between legs.
- Feet and hooves have weak contact shadows and don't press into the soil.

**Top two changes:**
1. **Break up B's slab layout:** vary the slab sizes, sink their edges into the soil, cluster them by slope, and vary pebble sizes. This should keep B's close-up gains and fix the overhead regression.
2. **Ground the units:** add contact occlusion and small dirt or grass displacement under feet and hooves, and add some lean and uneven leg poses on slopes. This would raise the weight scores in every camera.
