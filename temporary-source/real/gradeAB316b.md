# Blind A/B review: 12 stills

Five of the six pairs look almost identical. The only clear difference is the camera framing in the hero rest view.

| Pair | A weight / realism | B weight / realism | Visible clue | Pick |
|---|---|---|---|---|
| First, rest | 6 / 6 | 6 / 6 | Same poses. Boots sit on the rock slope with weak shadow under them. Only the grass blades in the foreground differ, which fits normal vegetation variation. | Tie |
| Hero, rest | 6 / 6.5 | 6.5 / 7 | B's camera is lower and closer. In B you can see the bay and grey horses' hooves and the shadows under them more clearly, so they look heavier. A's higher view flattens the horses. This comes from framing, not a material change. | B (slight) |
| Army, rest | 5 / 7 | 5 / 7 | Pixel-level match. Horses read as orange smudges, and you can't make out legs or contact. | Tie |
| First, march | 5 / 6 | 5 / 6 | Identical. Infantry on the ridge look giant next to the small horse in the centre, so the scale is hard to believe. | Tie |
| Hero, march | 6 / 6.5 | 6 / 6.5 | Identical. Cast shadows tie the horses to the dirt, but the hooves at the back are hidden by the riders. | Tie |
| Army, march | 4.5 / 7 | 4.5 / 7 | Identical. Terrain and long tree shadows look good, but the unit is a blob of about 20 pixels and you can't tell horse from foot soldier. | Tie |

**Regressions:** I found none in either build. B is not worse anywhere. Its only edge, in the hero rest view, comes from camera framing, not from any change in models or lighting.

**Top two changes:**
1. **Horse-to-rider scale and contact.** Horses look pony-sized next to the infantry, and the feet and hooves have little contact shadow or ground occlusion, so they look pasted onto the rock. A slightly larger horse model plus darkening where hooves and feet meet the ground would add the most weight.
2. **Readability from overhead.** In the army views, horses can't be told apart from soldiers. Stronger dark outlines, a clear body-and-shadow shape for the horse, or a slightly lower default pitch would make cavalry recognisable.

The terrain, rocks and lighting are already the strongest part of both builds.
