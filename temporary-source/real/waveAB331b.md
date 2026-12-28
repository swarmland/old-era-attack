# Blind A/B review: water in three scenes

I opened all 18 images. Both builds show the same scenes and camera angles. The terrain, rocks, characters and lighting look the same in each pair. The visible change is the water shading. Cattails and flowers move a little between some pairs, probably from wind animation.

| Pair | A water / photo | B water / photo | Pick |
|---|---|---|---|
| Bend, first-person | 6 / 6 | 7 / 6.5 | **B** |
| Bend, hero-follow | 6 / 6 | 6.5 / 6.5 | **B** |
| Bend, command | 6.5 / 6.5 | 6.5 / 6.5 | **Tie** |
| Ford, first-person | 6.5 / 6 | 6.5 / 6.5 | **B** |
| Ford, hero-follow | 6 / 6 | 6.5 / 6.5 | **B** |
| Ford, command | 6.5 / 6.5 | 6 / 6.5 | **Tie** |
| Pool, first-person | 7 / 6.5 | 6.5 / 6.5 | **A** |
| Pool, hero-follow | 6 / 6 | 6.5 / 6.5 | **B** (slight) |
| Pool, command | 6 / 6 | 6 / 6 | **Tie** (almost identical) |

## What I saw in each pair

- **Bend, first-person:** A is bright cyan, like a swimming pool, with the river bed clearly visible. B is darker, with small ripples and sky sheen on the surface, which looks more natural. But B loses A's reed reflections at the bank.
- **Bend, hero-follow:** A shows a clear reflection of the hero and bright foam on the right bank. B looks greyer and rippled, the hero reflection is weaker and the foam is duller.
- **Bend, command:** A has teal water with foam streaks. B has the same foam with less saturated colour.
- **Ford, first-person:** In the left pool, A reflects the reeds clearly. In B that pool looks choppy, almost like sea water. The foam between the stones looks the same in both.
- **Ford, hero-follow:** B's surface ripples catch the light, while A looks flat and over-saturated.
- **Ford, command:** A's teal is easier to read from above. B looks darker and muddier.
- **Pool, first-person:** A shows a clear, slightly broken reflection of the statue. In B that reflection is faint and the surface has more fine noise.
- **Pool, hero-follow:** B's dark surface fits better with the shaded rocks. A's teal looks pasted on.

## Both builds

- **Shoreline:** In both, the water stops sharply at the bank without blending into it, and nothing darkens the soil where it meets the water.
- **Wet rocks:** Both missing. The stepping stones in the ford look dry right down to the waterline.
- **Plant contact:** Neither shows rings or a meniscus where reeds and lily pads meet the water. B's lily pads stand out a little better against the darker surface.
- **Depth:** In A the shallows and deep water show clearly different colours. B mostly loses this.

## The two changes

1. B replaces A's bright, see-through teal with darker, less saturated water.
2. B adds stronger small ripples and more sky reflection on the surface.

## Regressions

- **B:**
  - Reflections are weaker: the reeds in both first-person river shots, the hero in the bend hero-follow shot and the statue in the pool.
  - The lily pad at the bottom of the bend first-person shot loses its vein texture and turns into a flat green blob.
  - The still left-hand pool at the ford looks choppy.
  - Depth is harder to read from the command view.
- **A:** The cyan, swimming-pool look is the main thing that stops it looking real.

**Overall: B, by a small margin.** It looks more natural at ground level but is a bit harder to read from above. The best fix would be to keep B's ripples and sky reflection and bring back A's reflections and depth colours.
