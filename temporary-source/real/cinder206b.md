**Blind A/B review: impact aftermath.** Scores are readability / plausibility, out of 10.

| Pair | A | B | Pick |
|---|---|---|---|
| first | 6/7 | 7/5 | A |
| hero | 5/7 | 8/4 | A |
| army | 5/6 | 8/7 | B |
| close | 6/6 | 6/4 | A |
| field | 3/5 | 7/6 | B |
| road | 3/5 | 7/6 | B |

All six pairs differ. In every pair B adds a large dark soot halo around the same glowing ember crater and ring of boulders.

**What I saw in each pair**
- **first:** A's scorch stays tight around the rocks, and the grass blades in front stay crisp. B's grey-brown halo spreads toward the gun and the cobble edge. The near grass turns into a blurry grey smear, so natural detail is lost.
- **hero:** B shows a clear circle with a leopard-spot pattern that repeats like stamped cells. It runs under the mage's feet and over the path verge, and it reads as a flat sticker. A is subtle but believable, with rubble, wisps of smoke and a soft brown edge.
- **army (top-down):** B's feathered dark ring makes the crater obvious beside the lone figure, and the spots barely show at this distance. A almost blends into the dirt track.
- **close (0.35s):** The flames and debris are the same in both. B's wide grey patch is already at full size while the burst is still going, and it washes out the foreground ground texture.
- **field:** In A the mark disappears under the soldiers, the skull icons and the cyan rings. B's dark ring, heaviest at the bottom, still reads through all of that.
- **road:** A shows only faint dust among the cavalry. B leaves a sooty patch from the grass across the dirt to the cobbles, so the impact is clear, though the edge is blotchy.

**Artifacts in B**
- The halo pattern repeats as cells.
- The halo outline is too perfectly round.
- The halo is too big for the close cameras.
- Underlying grass and stone detail is flattened, so the halo looks pasted on top of the ground.

**Two fixes**
1. **Swap the stamped halo for a soft soot gradient.** Darken the existing ground instead of covering it, so grass and cobble detail still shows through. Break up the round edge with uneven, directional streaks.
2. **Make the halo size and darkness depend on camera distance and time.** Use about 1.3× the crater radius on the first-person and hero cameras and full size top-down. Grow it in over roughly 1s rather than showing it at full size by 0.35s.
