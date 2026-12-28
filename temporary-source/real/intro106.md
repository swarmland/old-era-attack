# Old Era Attack · Three camera views

[Compare squad movement](ranks.html) · [Eight gameplay scenes](index.html) · [Follow the encounter](cross.html?trial=105) · [Previous report](through100.md)

The goal remains open. Each reviewer needs to give at least 8/10. The two reviews use separate Antigravity sessions with Gemini 4 Neon High and Claude Opus 5.5 High. Both received identical PNGs without the goal or the other review. A score reflects one reading of a scene. The same baseline can receive different scores in separate comparisons.

## Movement orders

Four riders and four foot soldiers received a move order on the road. The simulation was sampled at 1.00, 1.95 and 3.75 seconds. Each camera recorded the same unit positions. The first version sent the group to a square grid in selection order. The revised version assigns neighbours to lanes, leaves room for allied heroes and aligns files with bridges. The command view shows the click and fading destination circles. The selection arcs follow the rendered feet.

[Original positions](ranks101.log) · [Final positions](ranks106.log) · [Pair distances](gaps106.log) · [Bridge sweep](sweep106.log) · [Shore sweep](shore106.log) · [RTS regression tests](final106/rts.log)

The bridge tests used seven spans, eight approaches and five group sizes. The shore tests used 165 locations, eight approaches and two sizes. All 2,920 plans had unique, walkable destinations. A 90-unit plan took under a millisecond at the 95th percentile in both local samples. These checks measure planning on one computer. They do not guarantee every path stays clear of buildings or other troops.

### Blind comparisons at 3.75 seconds

| Test | A | B | Gemini | Claude |
|---|---|---|---|---|
| 102 | Original | Straight ranks | [Review](rankcheck102a.md) | [Review](rankcheck102b.md) |
| 103 | Stagger | Straight ranks | [Review](rankcheck103a.md) | [Review](rankcheck103b.md) |
| 104 | Hero clearance | Original | [Review](rankcheck104a.md) | [Review](rankcheck104b.md) |
| 105 | Hero clearance | Wider clearance and contact shadows | [Review](rankcheck105a.md) | [Review](rankcheck105b.md) |
| 106 | Open flanks | Hero clearance | [Review](rankcheck106a.md) | [Review](rankcheck106b.md) |

At 104, command readability moved from 4 to 8.5 for Gemini and 4.5 to 8 for Claude. Both found the environment equally realistic within that pair. In 105 Gemini preferred wider clearance and Claude preferred the earlier arrangement. Both still saw overlapping silhouettes. The next test opened the outside files of mixed ranks.

