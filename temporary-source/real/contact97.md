## Hit reactions across three views

[Compare the impact](impact.html) · [Gemini](contactcheck97a.md) · [Claude](contactcheck97b.md) · [Watch the sequence one frame at a time](cross.html)

Both reviewers saw six full-size stills at 0.75 seconds. A was round 97 with the change, B was 96. Each pair lists Gemini / Claude. Both picked A for hit clarity in all three views. Gemini preferred B for photographic realism throughout. Claude gave the same realism scores to A and B in the first two views and preferred B overhead.

| View | Clarity before | Clarity after | Realism before | Realism after |
|---|---|---|---|---|
| First person | 5 / 5 | 6 / 6 | 7 / 6 | 6 / 6 |
| Hero follow | 4 / 5 | 9 / 8 | 8 / 6 | 6 / 6 |
| Command | 5 / 4 | 6 / 5 | 7 / 6 | 6 / 5 |

The original camera clipped the mounted unit on the right. The close camera now eases toward a committed spell target by at most 1.91 metres, holds for 0.31 seconds after release, then recentres. Panning cancels it. A follow-up change lets a narrow view pull back by up to 4.5 metres when needed. In the [square viewport test](final98/map.log) the target moved from offscreen at 118% of width to 88%. The [first attempt](final97/map.log) put it at 98%. The target remained clickable at the measured position. Targets beyond this range can still fall outside the view.

The original contact effect only ran on surviving troops. A [visible fall](final98/motion.log) now receives a short rim flash and directed particles when the game confirms it. The same particle pool caps the number of simultaneous contacts at 16 on Ultra. Health bars follow the rendered movement of damaged troops in command view. [Layout tests](final98/king_ui.log) cover up to six bars in one location. Additional bars can overlap once nearby rows are full.

### Simulated encounter

[Scene setup](cross78.gd) · [Before](crossview96.log) · [After](crossview97.log) · [Nine frames reviewed by Gemini](crosscheck97a.md) · [Nine frames reviewed by Claude](crosscheck97b.md)

Each run starts with a squad order and a wizard spell. The simulation advances between captures. At 0.55 seconds the horse already has 124.1 of 170 health while the spell is pending. Other combat is active. At 0.75 seconds the spell has resolved and the horse has fallen. Active contact effects rose from 3, 3 and 4 to 6 in each perspective. The sampled health values and squad destinations match across revisions. At 2.45 seconds a persistent mark remains in all three views. The three samples cannot establish smoothness or exact frame timing.

| Round 97 | Hit clarity | Realism | Grounding | Impact persistence | Visible steps |
|---|---|---|---|---|---|
| First person | 5 / 5 | 6 / 5 | 6 / 6 | 8 / 8 | 5 / 4 |
| Hero follow | 8 / 7 | 7 / 6 | 7 / 7 | 8 / 8 | 8 / 6 |
| Command | 4 / 3 | 7 / 4 | 7 / 6 | 8 / 7 | Unknown |

The reviewers found the straight white rays too conspicuous, especially when combat coincided with the incoming spell. Round 99 shortens the trails, varies launch speed, concentrates heat at the moving tip and dims minor contacts. This change follows the eight-scene assessment. The dedicated encounter runs logged a worker allocator error on WebGL shutdown after writing all nine frames.
