I looked at all twelve images, comparing each A/B pair. The first-person pairs show no visible differences, and the only clear changes are horse spacing around the hero.

| Pair | A weight / realism | B weight / realism | Visible clue | Pick |
|---|---|---|---|---|
| firstcrest | 6 / 6 | 6 / 6 | The troops, horses and hooves look the same pixel for pixel. Infantry boots press into the rock slope, but there are no contact shadows. | Tie |
| herocrest | 5 / 6 | 6 / 6 | In A, the bay horse's head nearly merges into the red-haired hero's shoulder. In B, that horse stands to the right with clear space, and all four hooves sit on the rock. | B |
| armycrest | 6 / 6 | 6 / 6 | From overhead, the four rows read the same. Only the horses in the centre row next to the hero move slightly. Their shadows and spacing look equally clear. | Tie |
| herobank | 4 / 5 | 6 / 6 | In A, the grey horse's head is jammed against the hero, and the bay horse on the right touches the hero's shield. In B, both horses stand apart with visible gaps and planted legs. | B |
| firstmarch | 5 / 6 | 5 / 6 | The images look identical. The soldier on the skyline seems to hover at the crest edge, and the horses look pony-sized next to the infantry. | Tie |
| heromarch | 5 / 5 | 5 / 5 | Nearly identical. Both show pale, blotchy dust patches under the horses that look like stickers. In both, the soldier beside the centre orange horse overlaps its flank. | Tie |
I'm not judging movement quality, because these are still images.

**Regressions:** Nothing clearly got worse in B. One minor risk: in B herocrest, the grey horse's rump now covers the infantryman on the left. I can't tell from a still whether that is just one in front of the other or the models passing through each other, so it's worth checking.

**Top two changes:**
1. **Ground contact:** Add contact shadows or ambient darkening under hooves and boots, and replace the bright dust patches with darker, softer ones. This should fix the hovering skyline soldier and the sticker look in the march views.
2. **Spacing and scale:** Keep B's wider spacing between the hero and nearby horses, and extend it to the infantry beside each horse. Also check horse scale: the horses look short next to the infantry in both first-person views, which weakens the sense of weight.
