**Pair Reviews (Readability / Plausibility, 1–10)**

- **first** (cobbles right, 3 glowing front streaks, distant mountains): **A 8/6**, **B 7/5** — **Prefer A**. A's darkened rim rocks and wider char look burned; B's bright tan stones look uncharred.
- **hero** (hooded mage with blue staff, upper-left boulder): **A 8/6**, **B 7/5** — **Prefer A**. A's darker halo and soot-stained stones anchor the impact better than B's pale rim.
- **army** (high view, lone unit on cobbles, lily pond upper-right): **A 8/4**, **B 6/6** — **Prefer B**. A reads clearly from afar, but its opaque black soot looks pasted-on; B's soft brown falloff preserves ground realism.
- **close** (0.35s active flames, flying orange ovals): **A 7/5**, **B 7/5** — **Tie**. Visually identical; neither shows the later outer-scorch split.
- **field** (marching squad, cyan order line, two red skulls): **A 8/5**, **B 6/6** — **Prefer A**. Amid unit icons and corpses, A communicates the blast footprint clearly; B nearly vanishes, though A's edge looks muddy.
- **road** (blue-circled troops vs. red-bar cavalry crowding crater): **A 7/4**, **B 5/6** — **Prefer A (slight)**. B gets lost in the crowd; A stays legible despite harsh black patches under enemy hooves.

**Artifacts**
- **Detail loss**: In `army`/`field`/`road`, A's dense black decal crushes grass and dirt ruts into a flat airbrushed smudge.
- **Scale/form**: The thick, even boulder ring reads like a campfire pit across all views, worsened by B's clean rocks.
- **Compositing**: In `close`, a straight horizontal fog band slices through the upper flames, and sparks read as flat ovals.

**Two Actionable Fixes**
1. **Midpoint char blend**: Dial back A's outer-soot opacity using multiply/height-masked blending so elevated views stay legible without flattening grass/dirt, while keeping A's blackened rim rocks.
2. **Organic crater & flame sorting**: Replace the symmetrical boulder ring with irregular charred clods/turf, and fix horizon-fog depth sorting over `close` flames.
