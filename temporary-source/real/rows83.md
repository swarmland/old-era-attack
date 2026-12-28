| [83](cross.html?trial=83) · [Gemini](crosscheck83a.md) / [Claude](crosscheck83b.md) | First person | 6 / 5 | 7 / 6 | 4 / 5 | 8 / 8 | 5 / 5.5 |
| 83 | Hero follow | 7 / 6 | 8 / 7.5 | 8 / 7.5 | 9 / 8.5 | 7 / 6.5 |
| 83 | Overhead | 6 / 5 | 7 / 6 | 4 / 4 | 8 / 7.5 | Unknown / Unknown |

Hero follow came closest on reactions with 8 / 7.5. First person and overhead are still hard to read. The mounted target is partly hidden behind friendly infantry in first person. Both reviewers saw the scorch in all three views.

An [instrumented run](bootcost83.log) used the [same CPU benchmark plus a closer command camera](bootcost83.gd). The standard scenarios did not exercise the boot shadow function. Command zoom 26 exercised it 8,826 times across 300 updates. The function cost 0.101 ms per update on average, 0.116 ms at p95. The entire close command update took 6.337 ms on average. These are CPU timings.
