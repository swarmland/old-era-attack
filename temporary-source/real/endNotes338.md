## Match endings

[Compare nine moments](honors.html) · [All 14 character choices](honorees.html) · [First revision, Gemini](courtAB336a.md) · [First revision, Claude](courtAB336b.md) · [Second revision, Gemini](courtAB337a.md) · [Second revision, Claude](courtAB337b.md) · [Final revision, Gemini](courtAB338a.md) · [Final revision, Claude](courtAB338b.md)

The game switches from each gameplay view to a dedicated results camera. The scenes use staged match outcomes. Both reviewers received the same five image pairs independently, without the target score or the other review. For 336, A was 334 and B was 336. For 337, A was 337 and B was 334. For 338, A was 334 and B was 338. Each trial compares against the same original.

The first revision moved the tables to the right and put an animated match leader beside the keep. Both reviewers picked it in all three final shots. They flagged studio lighting in the siege shots and a cropped figure at the bottom of the opening defeat. The second revision adds warm side light from the breach, keeps the opening stats in a panel, moves the keep into view, and gives tall staves and headgear more clearance. Both reviewers preferred the second revision in all three final shots. Some sword tips extended beyond the left edge. The gallery forces a unique leader to inspect every model. The siege examples exercise the tied-leader fallback.

The third revision records a hero who landed the decisive strike on the king. It prefers this hero over the takedown leader, turns the siege portrait toward the viewer, changes the colour of the fire, and replaces the outlined footer with a gradient. [Attribution tests](final338/protocol.log) check both teams and a match in which another hero leads in kills. [Review of 336 by Gemini](p336a.md) · [Claude](p336b.md) · [Review of 337 by Gemini](p337a.md) · [Claude](p337b.md).

## Timing and sound

- [Graphics](final338/graphics.log) and [menu](final338/menu.log) cover result camera motion, portrait reuse and cleanup, button placement and contribution text. [Sound tests](final338/sound.log) cover surface selection and voice allocation.
- [Motion](final338/motion.log) sampled 2,880 hoof positions. The deepest penetration was 4.02 cm. [March events](hillstride338.log) matched the earlier build, with no steps during rise, rest or expiry. [Sole measurements](ridgegap338.log).
- The [headless stereo recording](march338.wav) measured 5.07–5.10 dB of channel separation with direction reversing by side. Distant hooves dropped 14.87 dB from 3 to 12 m. In a louder mono listening copy of the same cues from [337](march337.wav), the road contacts have a sharper attack than the grass contacts. Wading has a short noisy tail and the repeated impacts sound mechanical. The visual reviewers received silent frames.
- [Results capture](outcomes338.log) · [Eight scenes](pass338.log) · [Lineup](inclineWinners338.log). Headless WebGL uses dummy audio. Browser readback diagnostics appeared during capture. The lineup logged an allocator diagnostic on shutdown after its final frame. Native tests logged the system certificate diagnostic.

### Updated audio

[Listen to the comparison](ear.wav) · [In-game stereo](march339.wav) · [Mixer measurements](audio339.log) · [Sound tests](final339/sound.log)

The comparison plays four old contacts then four new ones on grass, paving and water in turn. These are dry samples. The separate game recording uses the movement mixer, including direction, pitch variation and distance. The revised clips stagger the second hoof and toe strike and layer rising bubble tones under the water spray. All nine changes are baked offline, using the existing sample count and voice budget. The stereo peak measured −25.60 dBFS. Panning reversed with source direction, and hoof level fell by 14.87 dB from 3 to 12 metres. The in-game test fires cues at fixed intervals. It measures the mixer, while the march tests measure game event timing.

## Direct comparisons

| Final shot | Gemini ending | Claude ending | Gemini realism | Claude realism |
|---|---|---|---|---|
| Regicide victory | 5 → 9 | 5 → 9 | 6 → 6 | 6 → 7 |
| Siege defeat | 5 → 8 | 5 → 8 | 6 → 5 | 6 → 7 |
| Siege victory | 5 → 8 | 6 → 9 | 6 → 5 | 6 → 7 |

These scores compare 334 with 338. The two opening beats scored 6 and 7 for Gemini and 7 and 7 for Claude on ending quality. Gemini flagged the cropped crown behind the opening stats again after the footer change. It also judged both siege portraits less realistic. Claude favored the warmer fire. The eight-scene review above is a separate judgment and includes only one settled ending.
