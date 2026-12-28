# River bend and ford review: build A vs build B

The terrain, rocks, grass, stepping stones and lighting look the same in both builds across all 12 images. The only differences I can see are in the water.

| Pair | A water / photo | B water / photo | Visible clue | Pick |
|---|---|---|---|---|
| First-person bend | 7 / 6.5 | 6.5 / 6 | B's far water near the stepping stones (top-left) shows evenly spaced horizontal stripes that look like a repeating texture. B also adds a little more foam along the near-right bank. A is smoother, and the reed reflections and the visible stream bed are the same in both. | **A** |
| First-person ford | 7 / 6.5 | 6.5 / 6 | B's left pool has harsher parallel ripple lines. The foam between the stones is nearly identical in both. A's pool reads as calmer, deeper water. | **A** |
| Hero bend | 7 / 6.5 | 6 / 6 | Upstream of the crossing, B's channel has clear, regularly spaced stripes. A's channel goes from a clear stream bed near the camera to darker water further away without that stripe pattern. | **A** |
| Hero ford | 7 / 6.5 | 7 / 6.5 | B's upstream water has a bit more ripple glitter, but it starts to look like cells. Downstream foam and the rocks look the same. | **Tie** |
| Army bend | 6.5 / 6 | 7 / 6.5 | B shows lighter shallow water and white foam along the banks and just below the stepping stones, so the edge looks wet. A is a flatter, darker teal. | **B** |
| Army ford | 6.5 / 6 | 7 / 6.5 | B has foam trails downstream of the stones and lighter water at the edges, which makes the flow readable. A shows more variation in depth but looks still. | **B** |

**Overall:** It's close, with a slight edge to A. A wins in the low and medium camera angles, and B wins from the top-down army view.

## What changed between A and B
1. **Ripples:** B has stronger and more regular ripples. Up close they read as more lively surface movement. At low viewing angles they turn into evenly spaced stripes, which looks artificial.
2. **Foam and edge brightening:** B adds more foam at the banks and behind the stones, and lightens the shallow water near the edges. This helps most from far away (the army views).

## Regressions in B
- The stripe pattern at low angles shows up in the first-person bend, first-person ford and hero bend images. It's the main thing hurting realism. A likely fix is to fade the ripple strength as the view gets lower or the distance grows, or to make the ripple pattern less regular.
- From above, B's lighter shallows make A's sense of depth a little weaker.

## What didn't change
- Reflections are the same strength in both. Reeds and the hero reflect the same way.
- The waterline against the rocks, and the rocks themselves, are the same in both. The stepping stones look flat-topped and placed on the water, with no wet, darker band at the waterline in either build.
- Distant water in both builds fades into a grey, flat area that doesn't connect to the far landscape (visible in the hero views).

**Suggested next step:** Keep B's foam and edge brightening, but reduce B's ripple strength at low angles and distance. Separately, add a darkened wet band where water meets the rocks.
