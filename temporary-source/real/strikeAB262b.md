# Blind review: A vs B impact frames

Within each pair the composition is almost identical. The differences are in the VFX, smoke and debris.

| Pair | Pick | Impact/marks A / B | Realism A / B | Visible clue |
|---|---|---|---|---|
| First-person hit | **A** | 7 / 5 | 6 / 5 | A's fireball is about 40% larger and has spark streaks and flying chunks. B's flame is small, and the glowing yellow dots on the horse's neck and the archer's chest look like floating lamps, not hits. |
| Hero view hit | **A** | 7 / 5 | 6 / 5 | A's fire column covers the horse's legs and lights the grass under it. B's fire is thinner and smudgier, and it has the same floating dots on the horse and archer. |
| Army view hit | **A** | 6 / 4 | 5 / 5 | A's burst is bright with clear sparks and reads well under the damage numbers. B's is a dim smear you can barely see at RTS zoom. |
| First-person scar | **A** | 7 / 6 | 6 / 6 | A has a tall, dark smoke column in the sky and steam rising from the horse. B's smoke is faint, but the scorched ground looks the same. |
| Hero view scar | **A** | 7 / 5 | 5 / 6 | A has embers glowing on the debris and smoke streaming off it. B's chunks are plain grey, which looks more natural but reads less as burnt. A's reddish chunks look slightly like lava or gore. |
| Army view scar | **A** | 7 / 6 | 5 / 6 | A has more rubble and smoke, with a red tint at the edges. B's dark circle is cleaner and reads more like a real burn mark, but it's flatter. |

## Regressions in B
- The blast is much weaker in all three views.
- The glow on the embers and most of the lingering smoke are gone.
- It adds small yellow flashes on the bodies that look gamey, not physical.

## Problems in both builds
- The fireball is a flat, solid orange sprite. There's no shockwave, dust kick-up or flash on the ground.
- The corpses are piled on top of each other, with the horse lying on the soldiers and clipping through them. Nobody is thrown outward.
- The grass inside the scorch mark stays green and upright.

## Two high-impact improvements
1. **Physical blast:** Add a quick flash of light on the ground, a ring of dust spreading outward, and a fireball with volume that changes colour from white-hot to dark smoke. Throw bodies outward along the blast direction, not straight down.
2. **Believable scar:** Darken the ground most at the centre, fading outward, and flatten or blacken the grass inside it. Spread the debris out, keep a few embers that fade over time, and let thin smoke drift with the wind. Don't use red-tinted rubble.

**Overall: A**, because its impact is much clearer. B's scars are slightly more realistic at rest.
