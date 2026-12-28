### Directional sparks

[Compare the updated contacts](spark.html) · [Gemini](contactcheck99a.md) · [Claude](contactcheck99b.md) · [Simulation log](crossview99.log)

This pair uses A for round 96 and B for round 99. Both reviewers still preferred the hero view with the new camera and shorter sparks. Neither found a clear benefit in the first-person or overhead view. The different ratings of the same baseline across blind pairs are a reminder that subjective numbers vary.

| View | Clarity before | Clarity after | Realism before | Realism after |
|---|---|---|---|---|
| First person | 4 / 4 | 4 / 4 | 6 / 5 | 6 / 5 |
| Hero follow | 4 / 5 | 8 / 7 | 6 / 6 | 7 / 6 |
| Command | 3 / 3 | 4 / 3 | 5 / 4 | 5 / 4 |

[Round 99 sequence](cross.html?trial=99) · [Gemini](crosscheck99a.md) · [Claude](crosscheck99b.md)

| Round 99 | Hit clarity | Realism | Grounding | Impact persistence | Visible steps |
|---|---|---|---|---|---|
| First person | 5 / 5 | 7 / 5 | 6 / 6 | 8 / 7 | 7 / 5 |
| Hero follow | 9 / 7 | 7 / 6 | 8 / 7 | 8 / 8 | 8 / 7 |
| Command | 3 / 3 | 6 / 5 | 7 / 6 | 8 / 7 | Unknown |

### Overhead health bars

[Original benchmark](barbench99.log) · [Optimized layout](opt99.log) · [Placement comparison](opt99.gd)

The layout checks the centre cell first and reuses the same nine offsets. Tests used grids of 16, 64, 160 and 320 bars with three spacings each. Each of the 12 comparisons gave the same anchors and occupied cells as before. In 160 iterations of the 320-bar case at 40% spacing, the median time fell from 1.698 to 0.850 ms and p95 from 2.136 to 1.142 ms. This measures only CPU layout. At this density just 81 of the bars found distinct slots, so substantial overlap remains in extreme crowds.
