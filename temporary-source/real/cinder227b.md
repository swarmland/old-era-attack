**Blind A/B review of the impact aftermath (scores: readability / plausibility)**

| Pair | A | B | Preference |
|---|---|---|---|
| first | 7 / 6 | 7 / 7 | **B, slight** |
| hero | 7 / 6 | 7 / 6 | **A, slight** |
| army | 6 / 6 | 6 / 6 | **Tie** |
| close | 7 / 5 | 7 / 6 | **B** |
| field | 5 / 6 | 5 / 6 | **Tie** |
| road | 4 / 5 | 5 / 5 | **B, slight** |

**What I saw in each pair:**
- **first:** A adds a ring of thin black, charred grass stalks in the foreground, plus grey smoke wisps rising from the centre of the ember bed. The stalks are hair-thin, all alike and evenly spaced, so they look like stamped copies rather than burnt grass. B keeps the green tufts and the rocks look sharper, but there's no smoke, so the mark looks a bit flat and finished.
- **hero:** In A, two smoke columns rise beside the robed caster and the scattered stones read as solid grey rocks. In B the stones blend into the ember texture.
- **army:** The two are nearly identical from above. A shows a faint ring of pale stones; B's centre is slightly redder. Neither scorch spreads past the stone ring.
- **close (0.35s):** The fireball and debris are the same in both. A already has the black charred stalks at 0.35s, which is too early to be believable and suggests they're pre-placed. B's glowing ember specks on the rocks look better.
- **field:** Units, markers and the dashed command line mostly hide the mark. A's rim is a little lighter and tan; B's is darker. I couldn't see a real difference.
- **road:** A's heavy dark-grey smoke hides the crater between the infantry block and the cavalry. In B the smoke is lighter, so reddish ember dots and a darker centre show near the crowned unit.

**Artifacts (both versions):**
- The ember bed has the same tiling red speckle everywhere, with no gradient from centre to edge.
- In the top-down views the rocks look pasted on: no sunk-in shading, no soot on them.
- The scorched area ends at a hard, flat edge around the stones.
- A's charred grass repeats the same blade over and over and has no thickness.
- Nothing is noticeably floating.
- Near the mark, the grass and dirt have lost their natural detail. They look like a smooth brown smear.

**Fixes:**
1. Fade the scorch outward from a black centre through brown to lightly singed grass at the edge, broken up with noise and a few gaps. Keep the dirt's own texture showing through, and make the embers glow most at the centre and die down over time.
2. Bring the charred grass in over about 0.5–1.5s instead of having it from the first frame. Vary blade height, thickness and lean, and keep some tufts half-green. Use thinner smoke in crowded scenes so it doesn't hide the mark.
