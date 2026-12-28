## Flame and soil

[Compare the 19 pairs](embers.html) · [Gemini comparison](cinder209a.md) · [Claude comparison](cinder209b.md) · [Test and image verification](verified209.log)

The broad review covers eight gameplay scenes. The focused comparison uses six matched pairs from the same builds. A is round 207 and B is round 209. It includes early flame, the settling crater from three angles, the simulated encounter in command view and the staged cavalry clash. The gallery also includes earlier and later frames outside those six pairs.

### The line through the fire

At 0.35 seconds, the translucent map visibility layer drew over a nearby fireball. The game now draws visible bursts after that layer and before the glints on struck units. The game still tests sight before spawning the effect and tests depth against opaque objects.

The largest change between adjacent rows in mean red minus blue across the fire was 56.37 levels [before](coal207/firsthit.png), 3.80 with [only the draw order changed](horizon208/firsthit.png) and 3.80 in the [combined build](coal209/firsthit.png). The sample covers columns 520–663 and rows 145–169 of the 1152 × 720 first-person frame. This measures the specific horizontal discontinuity. It cannot score realism.

[Row data](seam209.txt) · [Measurement code](seam.py) · [Four render order checks](final209/graphics.log)

### Displaced soil

The new rim has gaps, unequal heights and a different outline per impact. The shader moves shared points together, so adjacent sections stay joined. Blackened soil covers the inner slope and lighter earth shows on the outside. The aerial ash overlay now retains more of the original road surface. There are no extra mesh draws. GPU time was not measured.

The latest native replay and isolated recording are under [sound and test evidence](#sound-and-test-evidence). Only visuals changed in this pass. The web renderer uses silent output and reports a page allocator warning on exit after capture.

### Independent decisions

Both reviewers raised photographic plausibility in all six pairs, including the three crowded or distant shots. Gemini saw the horizon cut disappear and Claude described a fainter band. The background haze is still visible beside the flames. The road score for readability fell to 5 from both. These comparisons do not establish an 8 for either the effect or the whole game.

| View | Gemini realism before → after | Claude realism before → after | Readability after, Gemini / Claude |
|---|---|---|---|
| First person | 5 → 7 | 6 → 7 | 8 / 7 |
| Hero follow | 5 → 7 | 5 → 6 | 8 / 6 |
| Open command view | 4 → 7 | 5 → 7 | 7 / 6 |
| Early flame | 4 → 6 | 6 → 7 | 8 / 7 |
| Simulated field | 4 → 7 | 5 → 6 | 7 / 6 |
| Crowded road | 4 → 7 | 5 → 6 | 5 / 5 |
