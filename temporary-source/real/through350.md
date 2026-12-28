# Old Era Attack · Three camera views

[Castle courtyard](keep.html) · [Fire strike](fire.html) · [Summit geology](rock.html) · [River and spring](wave.html) · [Match endings](honors.html) · [Firelight](flare.html) · [Cavalry spacing](brace.html) · [Cavalry](column.html) · [Ridge camera](inclineRidge.html) · [Melee impact](sparContact.html) · [Summit spacing](inclineContact.html) · [Formation spacing](inclineSpacing.html) · [Hoof contact](saddlesSpacing.html) · [Road impacts](pavingHitReview.html) · [Field impacts](strikeReview.html) · [Hall construction](yardReview.html) · [Spell transitions](returningReview.html) · [Cavalry in formation](inclineReview.html) · [Mounted balance](saddlesReview.html) · [Mounted sword drill](bladeReview.html) · [Paving](paving.html) · [Woodland](wood.html) · [Hillside stance](stances.html) · [Hillside formations](bank.html) · [Spell impact](strike.html) · [Water](brook.html) · [Footing](footing.html) · [Mounted troops](incline.html) · [Displaced soil](soil.html) · [Regrowth](lifesoil.html) · [Broadleaf trees](leaves.html) · [March](march219.html) · [Combat](hit218.html) · [Rock and footing](ridge.html) · [Swift pistol](swift.html) · [Command view burn detail](coals.html) · [Flame and soil](embers.html) · [Fire damage](cinder.html) · [Infantry stance](boots.html) · [Infantry across three views](bootviews.html) · [Summit and camera trials](hill195.html) · [Fire comparison](plume.html) · [Damage and orders](clashes.html) · [Simulated encounter](spell186.html) · [Horse stance](rider.html) · [Summit comparison](slopes.html) · [Construction](yard.html) · [Roof comparison](roof157.html) · [Compare scorched ground](earth.html) · [Compare squad movement](ranks.html) · [Eight gameplay scenes](index.html) · [Follow the encounter](cross.html?trial=105) · [Earlier framing](frame.html) · [Previous report](through346.md)

The goal remains open. Each objective needs at least 8 from both reviewers. Gemini used Antigravity and Claude used the read-only Claude Code CLI. Both reviewed the same screenshots independently, without seeing the target or the other review.

## All ten objectives

[Gemini](p350a.md) · [Claude](p350b.md) · [Eight staged scenes](index.html) · [Castle courtyard](keep.html) · [Motion and stereo](#timing-and-sound)

The ten topics are reconstructed from earlier work. Each model independently reviewed eight staged scenes from round 350. Tactical UI readability scored 8 from Gemini and 8 from Claude. The target requires at least 8 from each reviewer on every objective. Small changes in repeated ratings of unchanged scenes reflect judging variation.

| Photographic realism | Gemini | Claude |
|---|---|---|
| First person | 6 | 6 |
| Hero follow | 6 | 5.5 |
| Command | 5 | 7 |

| Objective | Gemini | Claude | Evidence or remaining issue |
|---|---|---|---|
| Camera and perspective | 7 | 7 | Clear camera angles, first-person weapon looks detached |
| Weight and grounding | 5 | 5 | Light contact shadows at the feet and uniform mounts on uneven ground |
| Hit feedback | 6 | 6 | Damage tags are visible, recoil is hard to see |
| Terrain and water | 6 | 7 | Detailed ford, sharp grass boundary at the raised summit |
| Spatial audio and footfalls | Unknown | Unknown | Stereo placement, distance and footfalls checked separately |
| Construction | 7 | 7 | Scaffolds and materials read clearly, little activity around the worker |
| Impact marks | 6 | 5 | The char lasts beyond twelve seconds but can look like a burst of debris |
| Atmosphere and lighting | 7 | 7.5 | Warm low sun and long shadows, flat distant fog |
| Commands | 7 | 8 | March path and marker are clear, health bars crowd the melee |
| Match ending | 8 | 8 | Readable scoreboard and victory portrait |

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
