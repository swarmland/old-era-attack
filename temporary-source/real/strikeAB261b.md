# Blind A/B review: spell impact at 0.70 s (hit) and 3.80 s (scar)

| Pair | Pick | Impact/marks A / B | Realism A / B | Visible clue |
|---|---|---|---|---|
| First-person hit | **A** | 7 / 5 | 6 / 4 | A's flame is a single bright orange column that lights the horse's legs. B's fireball is a blotchy red/yellow pattern that looks like autumn-leaf camouflage, not fire. |
| Hero hit | **A** | 7 / 5 | 6 / 4 | A's fire under the horse has a hot glowing core that lights the ground. B's looks like a flat patterned sheet laid over the horse. |
| Army hit | **A** (narrow) | 6 / 5 | 5 / 5 | A's orange bloom is bigger and reads clearly next to the −113/−75 damage numbers. B shows only a smaller blob with a brighter centre. |
| First-person scar | **B** | 5 / 7 | 6 / 6 | B's dark smoke plume is taller and fuller, and the debris around the bodies is warmer and more broken up. A's smoke is thin. |
| Hero scar | **B** | 5 / 7 | 6 / 5 | B has glowing ember patches on the rock and ground, with smoke trailing toward the trees. A is a plain dark stain with a grey wisp. |
| Army scar | **B** | 6 / 7 | 6 / 6 | B's crater holds charred rubble with ember highlights. A's is a clean, even dark circle that looks more like a painted-on decal. |

**Overall:** A is better at the moment of impact and B is better at the aftermath. Neither build wins outright.

## Regressions
- **B's hit fire:** the flame is a noisy, mottled pattern with little brightness or depth. It reads as a camouflage texture rather than a burning volume.
- **B's scar embers:** the pinkish ember patches on rocks look flat and uniform, like stickers.
- **Both builds, hit:** nobody reacts at 0.70 s. The horse and rider stay upright and unmoved, with no flinch or knockback.
- **Both builds, scar:** the bodies and armour are untouched by fire, and full-height green grass grows right up to the scorch edge.

## Two high-impact improvements
1. **Combine the two hit effects and add a reaction.** Keep A's solid, bright flame and add B's debris and embers. Add a brief flash of light on the ground, a ring of dust pushed outward, and a visible flinch or stagger on whoever is hit.
2. **Make the burn mark physical.** Char the bodies and gear, flatten and blacken the grass across the blast radius, and spread soot outward from the centre. Make the embers glow, flicker and dim over time, and have the smoke rise from them.
