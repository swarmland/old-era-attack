gem='5 / 5.5 / 6.5'
cla='5 / 5.5 / 6'
ui='8 / 7'
vals=['7 / 7','4.5 / 4','5.5 / 5','6 / 5','Unrated','7.5 / 7','7 / 3','7.5 / 7','8 / 7','8 / 7']
intro="""Round 79 still falls short of 8 from both reviewers. Both gave the staged scenes 5 in first person and 5.5 in hero follow. Overhead scored 6.5 / 6. The summit still looks faceted and the riders appear stiff. The reviewers disagreed on whether the scorch was readable in the staged aftermath.

The [headless CPU benchmark](bench79.log) recorded p95 update times of 3.754 ms in first person, 3.160 ms in hero follow and 7.423 ms overhead. Simulation hashes remained 1632432078, 1156767452 and 410289714. These measurements exclude GPU rendering."""
cross="""| View | Realism | Grounding | Hit reactions | Persistent marks | Visible steps |
|---|---|---|---|---|---|
| First person | 6 / 5 | 6 / 6 | 5 / 3 | 8 / 7 | 4 / Unknown |
| Hero follow | 7 / 7 | 8 / 7 | 8 / 6 | 9 / 8 | 7 / 6 |
| Overhead | 7 / 5 | 7 / 6 | 4 / 3 | 8 / 6 | Unknown / Unknown |

The [native replay](native79.log) matched the [WebGL capture](crossview79.log) on time, health, effects and impact marks at all nine samples and exited without the worker allocation error. Footprint counts varied. Both reviewers saw the rearing horse in hero follow. The reaction was hard to see from the other two viewpoints."""
