## Castle trials

[Compare all three trials](keep.html) at two positions in each camera mode. Camera transforms were logged and matched across the four builds. Each reviewer received twelve images per trial in a separate folder. The order changed between comparisons. Both reviewers also saw the wider eight-scene set for each revision. Their scores can vary between rounds even on unchanged scenes.

| Round | A | B | Castle checks | Full game checks |
|---|---|---|---|---|
| 348 | Original 347 | First revision | [Gemini](keepAB348a.md) · [Claude](keepAB348b.md) | [Gemini](p348a.md) · [Claude](p348b.md) |
| 349 | Second revision | First revision | [Gemini](keepAB349a.md) · [Claude](keepAB349b.md) | [Gemini](p349a.md) · [Claude](p349b.md) |
| 350 | Latest revision | Original 347 | [Gemini](keepAB350a.md) · [Claude](keepAB350b.md) | [Gemini](p350a.md) · [Claude](p350b.md) |

The original arched openings used three flat strips of glass. The first revision introduced alternating oak shutters and leaded windows, irregular battlements and a radial mosaic. Both reviewers saw heavy grout and blotchy moss. In the second revision the grout faded with distance. Sentries got boot shadows, more natural proportions and individual shield poses. The lighter wall treatment made the modular repetition easier to spot. Round 350 restores some runoff below the ledges and adds staggered tilework at the gate.

## Final castle scores

Photographic realism on the dedicated castle frames, original to latest. [Antigravity Gemini](keepAB350a.md) chose the latest in every pair. [Claude](keepAB350b.md) counted five wins and one near tie. Claude gave both overhead frames equal photographic scores across builds, even though it preferred the new architectural details.

| Scene | Gemini | Claude |
|---|---|---|
| First person, yard | 4.5 → 6.5 | 5.5 → 6 |
| First person, wall | 4.5 → 6.5 | 6 → 6 |
| Hero, yard | 5 → 7 | 5.5 → 6 |
| Hero, wall | 4.5 → 7 | 5.5 → 6.5 |
| Command, yard | 5.5 → 7 | 6.5 → 6.5 |
| Command, wall | 5 → 7 | 6.5 → 6.5 |

The narrow star tips show stair steps. Runoff repeats and the courtyard stones look oversized. The nearest guard still covers much of the first-person frame.

## Render and motion checks

The headless run passed 3,650 checks across 25 suites. The same 144 sampled contact distances reproduced across rounds 346 and 350. Mean absolute sole clearance was 4.18 mm. The highest gap was 22.32 mm and the deepest penetration was 18.76 mm. These measurements cover sampled poses. They cannot establish how convincing the stance looks.

The graphics suite verifies that cooled char persists beyond twelve seconds on detailed terrain. In the two-second command capture Claude saw a particle burst and could not tell how long the mark lasted. The visible ground damage still needs work even though the lifetime check passes.

## Timing and sound

[Headless stereo capture](march350.wav) · [Channel measurements](audio350.log) · [Stride contacts](hillstride350.log) · [Boot and hoof checks](final350/motion.log) · [Visual regression tests](final350/graphics.log)

The stereo test puts footfalls, grass and road hooves, wading and distant hooves on alternating sides. The near sounds favor the intended channel by about 5.1 dB. Hooves lose 15.76 dB from 3 to 12 metres. The march recorded 15 and 15 contacts in first person, 15 and 16 for the other two modes. The rise, idle and collapse phases each recorded zero. These checks cover event timing, stereo direction and attenuation. Subjective sound quality remains unscored.

All images were captured in headless Chrome with local software WebGL. The native tests ran with Godot headless. Software rendering does not measure desktop GPU performance. The dummy browser audio driver warns about sample playback and the browser harness logs an allocator warning on exit. The native macOS certificate query also logged a noErr error.

Additional headless checks on the opposing side used the lowest graphics setting. [First person](bastionlow350/firstyard.png) · [Hero](bastionlow350/heroyard.png) · [Command](bastionlow350/armyyard.png). These six extra frames were outside the blind reviews.
