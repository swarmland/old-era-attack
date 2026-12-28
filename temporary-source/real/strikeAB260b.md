# Blind A/B review: spell hit (0.70 s) and scar (3.80 s)

All 12 images were inspected.

## Hit frames (0.70 s): physical impact feedback

| POV | Winner | Impact A / B | Realism A / B | Visible clue |
|---|---|---|---|---|
| First-person | **A** | 7 / 5 | 6 / 5 | A's fireball is taller and has scattered ember sparks. B's flame is about half the size, and glowing spheres float at the horse's head and the archer's hand. |
| Hero | **A** | 7 / 5 | 6 / 5 | A's fire wraps the horse's front legs and lights the ground. B's flame is shorter and has the same orb on the horse's neck. |
| Army | **A** | 6 / 5 | 6 / 6 | A's orange burst under the "-113/-75" labels is brighter and wider. B's glow is muted and hard to tell apart from the sunlit grass. |

## Scar frames (3.80 s): impact marks

| POV | Winner | Marks A / B | Realism A / B | Visible clue |
|---|---|---|---|---|
| First-person | **A** | 7 / 5 | 5 / 6 | A has a dark smoke column rising into the sky and glowing red ember debris. B's smoke is faint and its rocks are neutral grey. |
| Hero | **A** | 7 / 5 | 5 / 6 | A's debris chunks are hot red and there's a smoke trail. B's chunks are dull grey. |
| Army | **A** | 7 / 5 | 6 / 6 | A's blackened patch has red ember speckles. B shows a smooth brown smudge that reads like mud. |

**Overall:** A gives stronger feedback in all six pairs. B looks slightly more photographic in the first-person and hero scar shots, but only because it does less.

## Regressions
- **B:** the floating glowing orbs on the horse and archer look like an unrelated light leak or particle bug. The hit flame is also noticeably smaller.
- **A:** the salmon-pink glowing chunks look like raw meat rather than embers, so they break realism at close range.
- **Both:** the tall green grass stays untouched right up to the scar, and corpses lie on top of the debris without any scorching on them.

## Two high-impact improvements
1. **Add a ground-coupled blast.** On impact, add a fast expanding dust/shock ring, thrown dirt clumps and a brief flash that lights the surrounding terrain. The flat fire sprite should also turn into rising smoke within about 0.3 s. Right now the fireball reads as a decal-like billboard with nothing pushing outward.
2. **Make the scorch affect its surroundings.** Grass inside the radius should be flattened or burnt, with a charred, ash-grey gradient from the center out to the rim. Corpses and armor nearby should get soot darkening. Keep the embers as small, dim orange-to-black specks instead of large saturated pink rocks.
