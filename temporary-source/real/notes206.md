## Fire damage

[Compare all 19 pairs](cinder.html) · [Gemini comparison](cinder206a.md) · [Claude comparison](cinder206b.md) · [Verification](verified206.log)

The goal was to keep an impact visible after the troops moved without turning the ground into a graphic symbol. In the paired review A was round 202 and B was round 206. Reviewers saw the same six pairs in separate sessions.

- Open ground shows the same spell at 0.35, 1.75 and 3.05 seconds in three cameras. [Scene](coal.gd) · [Timing](coal206.log)
- The encounter uses a simulated spell and march order at match times 0.95, 1.70 and 3.05 seconds. A passing soldier blocks much of the first-person view. [Scene](ash.gd) · [Timing](ash206.log)
- The staged road scene has a crowd moving past a blast two seconds after impact. Command overlays compete with the scorch for attention. [Scene](view.gd)

### Rejected trials

In round 203 the longer, brighter fragments scored 8 for readability in all three open-ground views from [Claude](cinder203b.md), but only 4–5 for photographic plausibility. [Gemini](cinder203a.md) preferred the more restrained original. The eight-scene reviews scored impact marks 6 from [Gemini](p203a.md) and 3 from [Claude](p203b.md). The first [ground emission trial](coal204/firstsettle.png) spread orange bands onto the grass. The [next trial](coal205/firstsettle.png) softened them but still left oversized streaks. Those two intermediate tests were screened locally.

Round 206 keeps the original fragment reach and glow. Smaller loose clods, a lower bank, thinner smoke and a broader windblown ash edge use the existing meshes and shader passes. The extra ash only appears for a matching crater on flat ground. These captures do not benchmark GPU cost.

### Sound and test evidence

All 2,913 checks in 17 headless suites passed. In the [current stereo recording](march206.wav), the hoof sample on grass was 5.07 dB louder on the right. The road sample switched to 5.07 dB louder on the left. Moving the same grass hoof sound from 3 m to 12 m reduced the stronger channel by 14.87 dB. [Measurements](march206.txt) · [Setup](march206.gd) · [Checks](check206.py)

In the [three-view replay](contacts142206.log) both units stopped producing steps during stagger and resumed afterward. This tests event scheduling. The stereo clip uses an isolated listener. Neither substitutes for a listening review of the mix in a crowded battle. The web captures used silent output. The renderer also logged a page allocator warning at shutdown after the frames were saved.
