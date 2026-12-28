## Worksite comparison

[Compare all three cameras](yardReview.html) · [First person](yardReview.html?view=first) · [Hero follow](yardReview.html?view=hero) · [Command](yardReview.html?view=army)

The site shows a half-built armory and a completed stable. Construction progresses here through a scripted fixture. The camera positions and building layout are fixed. The three-camera test examines the same structures more closely than the wider review, which only includes the worksite in hero follow.

- **Trial 285** tried extra screen-space shading at sharp depth changes. [Gemini](shadeAB285a.md) and [Claude](shadeAB285b.md) tied all six pairs. I removed that change to avoid extra depth samples.
- **Trial 287** added projecting foundation stones, shadows at scaffold and supply contacts, and an ankle-based contact batch for workers. Both [Gemini](yardAB287a.md) and [Claude](yardAB287b.md) preferred the earlier masonry in the two lower cameras. The trial applied plaster before the roof was finished.
- **Trial 289** restored exposed masonry, capped open walls, added boards and ties above the worker, and moved the sawhorse clear of the hero's staged position. [Gemini](yardAB289a.md) preferred it across three cameras. [Claude](yardAB289b.md) picked it in hero follow and overhead and tied first person. In the eight-scene review construction received [8 from Gemini](p289a.md) and [7.5 from Claude](p289b.md).
- **Trial 290** seats all three hall roofs above the same fifteenth course. Previously a tower or chimney changed the wall height at the start of roof work. I reduced the unfinished stone size, toned down the end grain, and moved hanging banners clear of timber rails. The [graphics tests](final290/graphics.log) check the course, wall caps, cloth clearance, loft opening and timber coordinates. The [motion suite](final290/motion.log) checks both builder boots.

[Gemini](yardAB290a.md) and [Claude](yardAB290b.md) both chose the revised site in all three views over 284. The reviewers saw the original as A and the new version as B. The scores below apply specifically to that paired worksite test.

| View | Gemini construction, before → after | Claude construction, before → after | Gemini photo, before → after | Claude photo, before → after |
|---|---|---|---|---|
| First person | 5 → 6 | 5 → 6 | 4 → 5 | 5 → 5.5 |
| Hero follow | 4 → 6 | 5 → 6.5 | 4 → 5 | 5 → 5.5 |
| Command | 4 → 6 | 5 → 6 | 5 → 6 | 5.5 → 6 |

Both still see unsupported scaffold ends and weak ground detail. The ladder and ties exist in the geometry but are hard to recognize. A thin blue strip remains visible beneath the loft. Moving the bench clears the staged view, with no change to pathfinding or collision around other props. The later eight-scene review scored construction lower from Gemini than in 289. Independent judgments vary across runs.

## Movement and sound

The [headless recording](march290.wav) measured [5.07–5.10 dB of stereo separation and a 14.87 dB falloff](audio290.log) between 3 and 12 metres. The [scripted march](hillstride290.log) produced no false step events at rest or when the hill appeared or expired. [144 sole samples](ridgegap290.log) averaged 3.77 mm of absolute clearance error. These measurements do not establish perceived realism. Audio received no rating from the still-image reviews.

All 3,145 automated checks passed in 18 suites. The native runs logged the existing macOS certificate warning. The [browser capture](pass290.log) used software WebGL with dummy audio and reported unsupported sample playback. The [worksite capture](yard290.log) requested pointer lock without a gesture after its final image. Frame times on player hardware remain unmeasured. [Verification](verified290.log)
