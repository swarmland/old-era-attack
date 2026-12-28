# Old Era Attack visual realism review

Two independent Antigravity print sessions used Gemini 4 Neon High and Claude Opus 5.5 High. Both saw byte-identical copies of seven images in separate folders. Both described all seven accurately enough to verify they saw the scenes. Scores are subjective judgments of the images, with 10 meaning indistinguishable from a photograph.

| View | Gemini | Claude |
|---|---:|---:|
| First person | 4 | 3 |
| Following hero | 3.5 | 2 |
| Overhead command | 3 | 3 |

## What the evidence supports

The ten objectives were reconstructed from the game-feel changes and regression tests. The [8s](a/demo8.jpg), [22s](a/demo22.jpg), [47s](a/demo47.jpg) and [72s](a/demo72.jpg) frames come from the edited gameplay demo. The [landscape](a/land.jpg) and [water and portraits](a/studies.jpg) are earlier studies. The [construction sheet](a/work.jpg) shows updated game meshes under proxy lighting on proxy terrain. None of these is a fresh full-game capture of the optimized build.

| Objective | Review finding | What to verify next |
|---|---|---|
| Camera and perspective | Three distinct views. Gemini liked the haze while Claude saw a hard band at the meadow edge. | Move from grove to field and watch the horizon during zoom. |
| Weight and grounding | Both saw weak ground contact in the cavalry cluster. Overlap in projection alone cannot prove collisions. | Inspect boot and hoof contacts on a slope from two angles during one replay. |
| Hit feedback | Rings and flashes communicate an event. Stacked labels obscure the target. | Step through a strike and check the reaction coincides with contact. |
| Terrain and water | Glints and depth hold up in isolation. The rocky shoreline turns abruptly. | Inspect the shore at hero height and follow one crossing for wet edges and splashes. |
| Spatial sound and footfalls | Unverified in stills. | Compare synchronized steps on stone, grass and shallow water with a camera turn. |
| Construction | Both read four stages. Claude flagged the clean foundation transition. | Check the same foundation in final lighting with disturbed soil, wear and building materials nearby. |
| Persistent marks | Neither could identify marks in these frames. The current code schedules some marks for 4.8 seconds on high and ultra. | Compare an eligible impact before, at 1 and 3 seconds, and after expiry. |
| Atmosphere and effects | Grove light is stronger than overhead battle light. Bright rings cast little visible spill. | Match the same event in all views and inspect shadows and reflected light. |
| Commands | Selection and orders are readable. | Preserve contrast and check the timing of the new confirmation label. |
| Match ending | Both recognized victory and team outcomes. | Review the transition from the final event through the score reveal with audio. |

## Recommended order

1. Start with the cavalry at 47s and 72s. Improve local shadows, slope alignment and visual separation while keeping the tactical overlays readable.
2. Check the raised surface at 72s and the coast at 47s for UV stretching and hard facets. Identify the surface in the effect before changing the terrain mesh.
3. Revisit the village. Add uneven soil, worn thresholds and small material piles at work sites. Judge these with the actual ground shader.
4. Reduce foreground foliage repetition and check the field transition from eye level.
5. Verify short-lived impact marks and local light in the current build before adding more effects.

The original responses are in [Gemini](gemini.md) and [Claude](claude.md). Their proposed targets are suggestions. Neither review measured performance, animation timing, sound or gameplay behavior.

