# Blind A/B review: skirmish impact sequence

A and B look almost the same in every pair. Apart from one small label offset, I found no visible difference in effects, decals, lighting or units.

## Damage text (the same in A and B)
- "−62 each" / "3 units"
- "−49 each" / "3 units"

This reads as six enemy riders hit: 3 × 62 = 186 and 3 × 49 = 147, for 333 in total. The labels don't say which riders took which amount, and the red health bars don't drop enough to show it. The "after" frames show the timer at 00:01, not about 2 s.

## What changes on the ground over time (same in A and B)
- **Impact:** orange fire and embers on the enemy riders.
- **After:** a burst of brown and orange dirt with flying clods.
- **5 s:** a dark scorched patch with scattered clods. It looks like a flat dark smudge, with no depth or crater rim.
- **12 s:** the scorch is lighter and the clods are still there.
- **25 s:** the mark is completely gone and the grass looks untouched.

## One clue per pair
- **Orders:** B's labels sit about 1–2 px higher (y≈176/195, against A's 177/197).
- **After:** the dust cloud and debris layout match pixel for pixel.
- **5 s:** the clod scatter northeast of the king is the same.
- **12 s:** the faded scorch outline is the same.
- **25 s:** neither has any mark left.

## Scores (A / B)
| Aspect | A | B | Pick |
|---|---|---|---|
| Hit feedback | 7 | 7 | Tie |
| Damage label readability | 6 | 6 | Tie |
| Impact marks | 5 | 5 | Tie |
| Photographic realism | 7 | 7 | Tie |

- **Hit feedback:** the fire and the dirt burst land clearly.
- **Labels:** the text is small, and the labels sit among the red health bars.
- **Impact marks:** they last a reasonable time but disappear fully by 25 s.
- **Realism:** the lighting, cobbles and foliage look good. The scorch reads as a painted-on overlay rather than disturbed earth.

## Regressions
B shows no regression compared with A; the only difference is the label offset. These problems are in both builds:
- The ground mark fades away completely by 25 s, so the battlefield keeps no history of the fight.
- The scorch is a flat, even darkening with no displaced soil, crater rim or churned grass.

## Two priority art fixes
1. **Lasting, physical impact marks:** add a shallow crater rim, darker earth with torn grass edges, and lighting that responds to the surface. Let it fade to a faint mark that stays, rather than vanishing.
2. **Clearer damage labels:** use larger, higher-contrast numbers, show which unit took which hit, and keep the labels away from the health bars. Make health bars visibly lose 62 or 49 HP so the numbers match what you see.
