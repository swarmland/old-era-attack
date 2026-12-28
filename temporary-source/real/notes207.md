## Fire damage

[Compare all 19 pairs](cinder.html) · [Gemini comparison](cinder207a.md) · [Claude comparison](cinder207b.md) · [Verification](verified207.log)

The goal was to keep an impact visible after the troops moved without turning the ground into a graphic symbol. In the paired review A was round 207 and B was round 202. Reviewers saw the same six pairs in separate sessions.

- Open ground shows the same spell at 0.35, 1.75 and 3.05 seconds in three cameras. [Scene](coal.gd) · [Timing](coal206.log)
- The encounter uses a simulated spell and march order at match times 0.95, 1.70 and 3.05 seconds. A passing soldier blocks much of the first-person view. [Scene](ash.gd) · [Timing](ash206.log)
- The staged road scene has a crowd moving past a blast two seconds after impact. Command overlays compete with the scorch for attention. [Scene](view.gd)

### Blind comparison

Both preferred the new field and road shots overall. The overhead scores show a tradeoff. Both gave the field mark 8 for readability but only 5 for plausibility. The dark soot hides grass and ruts. The original scored 6 for field plausibility from each reviewer. The current version preserves the legibility gain while the realism issue remains open.

| Scene | Gemini readability / realism | Claude readability / realism | Preference from Gemini and Claude |
|---|---|---|---|
| First person | 8 / 6 | 7 / 6 | Revised, tie |
| Hero follow | 8 / 6 | 6 / 6 | Revised, tie |
| Command on open ground | 8 / 4 | 8 / 5 | Original, revised |
| Early flames | 7 / 5 | 7 / 6 | Tie, tie |
| Simulated field | 8 / 5 | 8 / 5 | Both revised |
| Staged road | 7 / 4 | 7 / 5 | Both revised |

The early flame still has a horizontal cut at the horizon. The remaining rim can read as a stone ring. These scores evaluate the effect only. The world ratings above cover whole scenes.

### Rejected trials

In round 203 the longer, brighter fragments scored 8 for readability in all three open-ground views from [Claude](cinder203b.md), but only 4–5 for photographic plausibility. [Gemini](cinder203a.md) preferred the more restrained original. The eight-scene reviews scored impact marks 6 from [Gemini](p203a.md) and 3 from [Claude](p203b.md). The first [ground emission trial](coal204/firstsettle.png) spread orange bands onto the grass. The [next trial](coal205/firstsettle.png) softened them but still left oversized streaks. Those two intermediate tests were screened locally.

In round 206 [Gemini](cinder206a.md) and [Claude](cinder206b.md) both preferred the wider ash on the crowded field and road but preferred the original first-person and hero views. They saw a spotted pattern around the burn and a loss of texture. The broad readings were [7 from Gemini](p206a.md) and [4 from Claude](p206b.md) on impact marks.

Round 207 fades the extra ash in gradually at camera heights from 7 to 18 metres. It preserves cobble joints by darkening the underlying surface. It keeps the original fragment reach and glow. Smaller loose clods, a lower bank, thinner smoke and a broader windblown ash edge use the existing meshes and shader passes. The extra ash only appears for a matching crater on flat ground. These captures do not benchmark GPU cost.

## Sound and test evidence

All 2,913 checks in 17 headless suites passed. In the [current stereo recording](march206.wav), the hoof sample on grass was 5.07 dB louder on the right. The road sample switched to 5.07 dB louder on the left. Moving the same grass hoof sound from 3 m to 12 m reduced the stronger channel by 14.87 dB. [Measurements](march206.txt) · [Setup](march206.gd) · [Checks](check206.py)

In the [three-view replay](contacts142206.log) both units stopped producing steps during stagger and resumed afterward. This tests event scheduling. The stereo clip uses an isolated listener. Neither substitutes for a listening review of the mix in a crowded battle. The web captures used silent output. The renderer also logged a page allocator warning at shutdown after the frames were saved.
