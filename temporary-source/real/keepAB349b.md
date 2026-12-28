# Blind A/B review: castle renders

**What's the same in both builds:** camera framing, lighting, sky, cobble paving, the yard mosaic, the keep and its turrets, banners, windows and vegetation.

**What changed (B vs A):**
1. **Weathering on the walls.** B adds green moss patches and dark vertical streaks to the curtain walls, merlons, tower tops and parapet caps. A's stone is clean grey and tan.
2. **The guards are bigger.** In B the red-plumed guards are noticeably taller. In Bheroyard the lower guard is about 1.4× the height of the king standing next to it, while in Aheroyard they are about the same height. In the first-person yard view, B's guard is wider and hides the keep door.

## Scores (Architectural believability / Photographic realism)

| View | A | B | Pick |
|---|---|---|---|
| First-person yard | 6 / 5 | 6 / 5 | **A** (slightly) |
| First-person wall | 6 / 5 | 7 / 6 | **B** |
| Hero yard | 6 / 5 | 5.5 / 5.5 | **Tie** |
| Hero wall | 6 / 5 | 6.5 / 6 | **B** |
| Army yard | 6.5 / 6 | 7 / 6.5 | **B** |
| Army wall | 6.5 / 6 | 6.5 / 6 | **Tie** |

**What I saw in each view:**
- **First-person yard:** The walls are nearly identical; only the far right wall picks up B's green tint. B's oversized guard fills about 40% of the frame and blocks the keep entrance, so the scene reads less clearly. The mosaic still looks like flat painted tiles in both builds.
- **First-person wall:** B's darker runoff under the crenels and moss at the base of the wall make the masonry look aged. A's blocks look freshly cut. Both repeat the same arched window frames, with identical timber grilles and sill slabs.
- **Hero yard:** B's moss on the big flat parapet tops (right side of the frame) shows up as large, evenly spaced camouflage-like blotches. That looks less believable than A's plain stone, but it does break up A's smooth, flat-looking surfaces. Guard scale is worse in B.
- **Hero wall:** B's back wall has streaks between the arches, which helps. But the streaks sit at regular intervals, so the tiling is easy to spot.
- **Army yard:** B's moss along the base of the walls and at the corner towers adds age that shows at a distance. Its long flat wall walks look less like flat texture than A's. Shadows and the grass are unchanged.
- **Army wall:** At this zoom, B's olive patches on the merlon caps look noisy and samey. The tan stone in the right-hand tower looks camouflage-patterned. Overall it's about even with A.

## Regressions in B
- **Guard scale:** the guards now look taller than the king, and in first person one blocks the view.
- **Patterned weathering:** the vertical streaks repeat at a fixed spacing along the walls, and the moss covers flat, sheltered tops evenly instead of building up where water would collect: at joints, ledges and the base of the wall.

## Shared weaknesses (not regressions)
- The arched windows and banners repeat exactly.
- The mosaic tiles have no grout recess or wear.
- Stone near the camera looks blurry, especially the parapet blocks in the hero view.
- Shadows are soft with no contact darkening where the wall meets the paving. This is the same in both builds.

## Verdict
**B, narrowly.** The weathering makes the walls look more real in the wall and wide shots. A is better wherever B's guard scale or moss tiling stands out.

**Suggested fixes:**
1. Bring the guards back to about the king's height.
2. Drive the moss from a mask based on surface angle and wall-base position, and add random jitter to the streak spacing.
