## Taking cover

[Compare all three views at impact](cross.html?trial=100) · [Gemini encounter review](crosscheck100a.md) · [Claude encounter review](crosscheck100b.md) · [Simulation log](crossview100.log)

Round 100 adds a defensive crouch to nearby infantry and archers. A direct hit takes priority. At 0.75 seconds the two soldiers between the wizard and the fire bend at the knees. The horse stays within the frame. Both reviewers rated this view highest for hit clarity. The overhead units are still hard to distinguish and the first-person view is partly blocked by allies.

| Simulated encounter | Hit clarity | Realism | Grounding | Impact persistence | Visible steps |
|---|---|---|---|---|---|
| First person | 7 / 4 | 6 / 5 | 7 / 6 | 8 / 7 | 5 / 4 |
| Hero follow | 9 / 7 | 7 / 6 | 8 / 7 | 9 / 8 | 7 / 6 |
| Command | 5 / 3 | 7 / 4 | 7 / 5 | 8 / 7 | Unknown |

### Stride check after visual review

[Original measurement](reflex100.log) · [Corrected crouch](reflex101.log) · [Sampling method](reflex101.gd) · [Regression checks](final101/motion.log) · [Repeat encounter](crossview101.log)

The first crouch kept the feet planted but abruptly forced the knee to face forward. The revised solution starts from the leg's existing direction and turns it gradually during flexion. Both versions used the same 36 phase angles, three speeds, five crouch weights, two models and two feet. The largest knee shift at the onset sample dropped from 28.34 cm to 1.85 mm at running speed and from 4.12 cm to 7.15 mm at rest. Maximum ankle drift was under 0.41 mm across all 2,160 measurements after the change. These are differences from the underlying animation, independent of terrain placement. The two external reviews predate this last knee correction.

Final captures after correcting knee motion are available for [first person](crossview101/firstreaction.png), [hero follow](crossview101/heroreaction.png) and [command](crossview101/armyreaction.png). The march destinations, sampled health, effect counts and times agree across the last two runs. The [image check](repeat101.log) gives the mean absolute RGB difference followed by the percentage of pixels differing by more than 20 channel levels on average. Lighting, leaves and smoke also animate between runs, so a pixel difference cannot be attributed to knee motion alone.
