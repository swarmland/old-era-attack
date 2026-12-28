# Blind A/B review: slope formation captures

I looked at all 12 images. The troop placements, horse poses and unit scale are almost identical between A and B in every pair. The real differences are in the terrain.

| Pair | Weight/contact A / B | Realism A / B | Concrete clue | Pick |
|---|---|---|---|---|
| firstcrest | 6 / 6.5 | 6 / 6.5 | The rock outcrop in B is split into distinct slabs with darker creases, so the crest looks heavier and more solid. Feet planting looks the same. | B (slight) |
| herocrest | 6.5 / 6.5 | 6.5 / 6.5 | Horse hooves and shadows are the same. B's rocks at lower right are slightly darker and more defined. | Tie |
| armycrest | 6 / 6 | 6.5 / 5.5 | B's mound has concentric ring bands that look like contour lines or man-made terraces. A's slope reads as a natural rock dome. Units are equally readable from above in both. | A |
| herobank | 6 / 6.5 | 6 / 6.5 | B scatters pebbles across the dirt and has larger boulders in the foreground. These give a size reference next to the hooves and boots. | B (slight) |
| firstmarch | 5 / 6.5 | 5.5 / 6.5 | In A, the soldier on the right is outlined against the sky on a thin mossy edge and looks perched. In B the crest is higher, with lit dirt and stones, so he stands on visible ground. The bay horse's legs also meet the ground more clearly in B. | B |
| heromarch | 6 / 6.5 | 6 / 6.5 | B has more pebbles and sharper rocks near the camera. The riders are the same. | B (slight) |

## Regression

- **B, top-down view only:** the ring banding on the mound in armycrest makes it look man-made. I'd fix this before shipping.
- **Not regressions:** I found no foot sinking, floating or horse posture problems in either build.

## Top two changes in B

1. **Pebble and boulder scatter.** This is the main gain. It gives a sense of scale and visible ground under boots and hooves, especially in firstmarch and herobank.
2. **Reshaped crest terrain.** It has clearer outcrops and a higher top. This helps at ground level, but from overhead it creates the terraced banding described above.

Horse anatomy, rider seating and lighting are effectively the same in both builds. I made no judgment about movement quality, since these are still images.
