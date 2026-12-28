# River bend and crossing review: build A vs build B

The two builds use the same camera angles, scenes, characters and props. They differ in three ways: how the water surface is shaded, how bright the stepping stones are, and how much foam sits along the banks. Everything else looks the same in each pair.

| Pair | A Water/Terrain | A Photo | B Water/Terrain | B Photo | Pick |
|---|---|---|---|---|---|
| First-person bend | 6.5 | 6 | 7.5 | 7 | **B** |
| First-person ford | 6.5 | 6 | 7 | 6.5 | **B** |
| Hero bend | 6 | 5.5 | 7.5 | 7 | **B** |
| Hero ford | 6.5 | 6 | 7 | 6.5 | **B** |
| Army bend | 6.5 | 6 | 7 | 6.5 | **B** |
| Army ford | 6 | 5.5 | 7 | 6.5 | **B** |

## Visible clues

- **First-person bend:** In A, the far-left water behind the stepping stones has regular horizontal stripes that look like a tiled texture. B's surface there is calmer and reflects the sky and reeds smoothly. The near water, the lily pads and how clear the water looks are effectively the same in both.
- **First-person ford:** A's slabs are a uniform dark grey-green, so they look flat. B's slabs have lighter, sunlit tops and darker sides at the waterline, which shows where they're wet and where they're dry. A's left pool repeats the stripe banding, while B's shows reed reflections. The white water between the stones is the same in both.
- **Hero bend:** This pair shows the biggest gap. A's water upstream of the crossing has bold, evenly spaced bright stripes that look like corrugated metal. B's is darker and finer, with some reflection, so the river reads as deeper. Depth near the hero and the lily pads match.
- **Hero ford:** A's upstream ripples are large and regular, too big for a stream this size. B's ripples are smaller and more random. B's stones stand out from the water more clearly. The foam below the stones is about equal.
- **Army bend:** A's water is a flat, dark teal. B has lighter streaks of flow along the banks and stones that stand out more clearly, so the bank edges look more natural.
- **Army ford:** A has dark, blotchy cloud-like patches in the channel. B's channel is cleaner, with paler shallow water and wet edges along both banks. The pond and bank rocks look the same.

## Regressions in B

1. **Foam rim in the army views:** B's pale foam band follows almost the whole bank at an even width. From above it can look like a drawn outline rather than water breaking on the bank.
2. **Close-up stones look dry:** In the first-person ford, the near slabs in B are bright and matte, with no darkening or sheen where they meet the water. A's darker slabs actually look wetter up close.

## Two suggested changes

1. Make the bank foam and wet edge vary in width. Have it thicken on the outside of the bend and around rocks, and break it up with noise, so it stops looking like an outline.
2. On stones, add a dark, slightly glossy band 5–15 cm above the waterline that fades towards the dry tops. This keeps B's lighting while bringing back the wet look A had.

**Overall: B is better in all six pairs**, mainly because the striped ripple artefacts are gone and the stones and depth read more clearly.
