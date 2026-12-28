# Old Era Attack · Three camera views

[Compare squad movement](ranks.html) · [Eight gameplay scenes](index.html) · [Follow the encounter](cross.html?trial=105) · [Construction](frame.html) · [Previous report](through108.md)

The goal remains open. Each reviewer needs to give at least 8/10. The two reviews use separate Antigravity sessions with Gemini 4 Neon High and Claude Opus 5.5 High. Both received identical PNGs without the goal or the other review. A score reflects one reading of a scene. The same baseline can receive different scores in separate comparisons.

## All ten objectives

[Gemini](p109a.md) · [Claude](p109b.md) · [Game captures](index.html) · [Sound checks](#movement-audio-across-all-three-views)

The ten topics were reconstructed from the earlier implementation and tests. The broad review covers eight staged scenes in round 109. It uses fixed positions for troops. The road encounter and squad trials use simulation orders. The final roof change was tested separately in round 110.

| Photographic realism | Gemini | Claude |
|---|---|---|
| First person | 5 | 5 |
| Hero follow | 5.5 | 6 |
| Command | 6.5 | 6 |

| Objective | Gemini | Claude | Remaining issue |
|---|---|---|---|
| Camera and perspective | 7 | 7 | Foreground scale |
| Weight and grounding | 5 | 5 | Hoof contact on the summit |
| Hit feedback | 4 | 4 | Overlapping silhouettes |
| Terrain and water | 6.5 | 6 | Abrupt transition to the summit |
| Spatial audio and footfalls | Unknown | Unknown | See separate audio and stride tests |
| Construction | 7.5 | 7 | Grass beside footings and timber |
| Impact marks | 7 | 3 | Scorch and debris hard to distinguish |
| Atmosphere and lighting | 7 | 7 | Bright sky and flat foliage |
| Commands | 8 | 7 | Crowded icons |
| Match ending | 7.5 | 7 | Static backdrop |

## Building foundations

[First comparison](homes.html) · [Gemini](homecheck108a.md) · [Claude](homecheck108b.md) · [Second comparison](site.html) · [Gemini](sitecheck109a.md) · [Claude](sitecheck109b.md)

The first test reused the terrain normal map and darkened earth along foundations. A showed this change and B showed the original. Gemini saw a dark rectangle in the command view and lowered grounding from 6 to 4.5. Claude saw little difference. In the second test A was that first revision. B softened the soil edge, added two sleepers beneath the timber, lashed the lower ties and left a larger grass clearance around the site.

Both reviewers preferred B in the second comparison for all three views. Neither increased whole-scene realism. The table gives structural grounding scores as Gemini / Claude for each version.

| Camera | Before | After |
|---|---|---|
| First person | 5 / 4.5 | 5.5 / 5.5 |
| Hero follow | 5 / 5 | 5.5 / 5.5 |
| Command | 5 / 5 | 6 / 5.5 |

### Exposed rafters

[Roof comparison](frame.html) · [Gemini](sitecheck110a.md) · [Claude](sitecheck110b.md)

A is round 109. B adds a ridge beam, braces and wider stone footings. The initial beam test ran at 9% construction, before the roof appeared. The corrected geometry check traces through the ridge between trusses at 51% construction, the same stage shown here.

Both reviewers preferred B in each view. Both raised scene realism by half a point and left grounding unchanged. Scores below list Gemini / Claude.

| Camera | Before | After | Grounding |
|---|---|---|---|
| First person | 5 / 5 | 5.5 / 5.5 | 5.5 / 5 |
| Hero follow | 5.5 / 5.5 | 6 / 6 | 5.5 / 5.5 |
| Command | 6 / 5 | 6.5 / 5.5 | 5.5 / 5 |


[Native readback](cpu109.log) · [WebGL readback](readback109.log) · [Initial test](initial109.log) · [Updated regression](final110/graphics.log)

The headless dummy renderer returned the original texture after an update. The CPU image and the WebGL texture both cleared the test points beside the lumber and trestle while retaining turf on the diagonal. Removing the plot restored the original centre pixel in WebGL. The native test now checks the mask before upload. The image tests remain important because grass outside a cleared cell can still overlap a building on screen.

## Rejected impact change

[Compare flashes](flash.html) · [Gemini](flashcheck107a.md) · [Claude](flashcheck107b.md) · [Trial encounter](cross.html?trial=107)

Both reviewers preferred the earlier command frame. Extending the hot core and widening the streaks raised Gemini's target clarity score from 3 to 4 while reducing realism from 5 to 4. Claude scored clarity 3 and realism 5 for both. The brighter version was removed. Time, health, assigned goals and effect counts matched the original simulation at all nine capture points.

## Verification for this build

[Evidence checks](verified110.log) · [Graphics](final110/graphics.log) · [Motion](final110/motion.log) · [RTS](final110/rts.log) · [Sound](final110/sound.log) · [Earlier review](through108.md)

The native test suite passed 2,546 checks across 15 suites, including 73 sound checks. Headless Chrome checked 864 image loads in the eight-scene gallery, 54 movement frames, 18 site images and six flash comparisons. Local script and shader logs were checked separately. Godot logged a macOS certificate warning. The WebGL runs reported unsupported sample playback, a pointer-lock warning and, on several runs, a worker allocator warning at shutdown after the captures. The sound tests cover playback logic and channel routing. The still-image reviewers could not rate the audio mix.

## Movement orders

Four riders and four foot soldiers received a move order on the road. The simulation was sampled at 1.00, 1.95 and 3.75 seconds. Each camera recorded the same unit positions. The first version sent the group to a square grid in selection order. The revised version assigns neighbours to lanes, leaves room for allied heroes and aligns files with bridges. The command view shows the click and fading destination circles. The selection arcs follow the rendered feet.

[Original positions](ranks101.log) · [Final positions](ranks106.log) · [Pair distances](gaps106.log) · [Bridge sweep](sweep106.log) · [Shore sweep](shore106.log) · [RTS regression tests](final106/rts.log)

The bridge tests used seven spans, eight approaches and five group sizes. The shore tests used 165 locations, eight approaches and two sizes. All 2,920 plans had unique, walkable destinations. A 90-unit plan took under a millisecond at the 95th percentile in both local samples. These checks measure planning on one computer. They do not guarantee every path stays clear of buildings or other troops.

### Blind comparisons at 3.75 seconds

| Test | A | B | Gemini | Claude |
|---|---|---|---|---|
| 102 | Original | Straight ranks | [Review](rankcheck102a.md) | [Review](rankcheck102b.md) |
| 103 | Stagger | Straight ranks | [Review](rankcheck103a.md) | [Review](rankcheck103b.md) |
| 104 | Hero clearance | Original | [Review](rankcheck104a.md) | [Review](rankcheck104b.md) |
| 105 | Hero clearance | Wider clearance and contact shadows | [Review](rankcheck105a.md) | [Review](rankcheck105b.md) |
| 106 | Open flanks | Hero clearance | [Review](rankcheck106a.md) | [Review](rankcheck106b.md) |

At 104, command readability moved from 4 to 8.5 for Gemini and 4.5 to 8 for Claude. Both found the environment equally realistic within that pair. In 105 Gemini preferred wider clearance and Claude preferred the earlier arrangement. Both still saw overlapping silhouettes. The next test opened the outside files of mixed ranks.


At arrival the closest two unit centres were 0.66 m apart in the original and 2.30 m apart with the open flanks. Seven original pairs were closer than 1.65 m. No pair was that close at any of the three sample times in the final run. The nearest unit finished 2.65 m from the mage. These are sampled distances, not continuous collision tests.

Both reviewers preferred the open flanks for readability in hero follow and command view. They disagreed in first person. Gemini saw a gap and hidden horses. Claude could distinguish more legs through the infantry. The world realism scores were unchanged within the pair. These are the open-flank scores, with Gemini first.

| Camera | World realism | Readability | Grounding |
|---|---|---|---|
| First person | 7 / 6.5 | 6 / 7 | 6.5 / 7 |
| Hero follow | 7 / 7 | 7 / 7 | 7 / 7.5 |
| Command | 7 / 6 | 8 / 7.5 | 7 / 7 |

## Road encounter

[Compare cameras](cross.html?trial=105) · [Gemini](crosscheck105a.md) · [Claude](crosscheck105b.md) · [Simulation](crossview105.log)

The three infantry received a march order. Health at 0.55, 0.75 and 2.45 seconds matched the previous run for each camera. In the command trial the guard had 2.05 health at impact and was down by 2.45 seconds. The other two trials had the guard down at impact. The cameras do not all run the same hero under player control.

Each cell shows Gemini / Claude. The strongest agreement was on the persistence of the impact in hero follow. Both found the overhead reaction difficult to read.

| Camera | Realism | Grounding | Reaction | Persistence | Visible steps |
|---|---|---|---|---|---|
| First person | 6 / 6 | 6 / 6 | 6 / 4 | 8 / 7 | 5 / 3 |
| Hero follow | 7 / 6.5 | 8 / 7 | 9 / 7 | 9 / 8 | 7 / 6 |
| Command | 7 / 5.5 | 7 / 6 | 4 / 4 | 8 / 7 | Unknown |

## Movement audio across all three views

[Game integration check](contacts101.log) · [Scene setup](contacts101.gd) · [Stereo recording setup](march83.gd)

A soldier and a mounted unit each generated four stride events in first person, hero follow and command view. The command run used distant batches. A second trial inflicted a heavy hit during the march. Both units stopped emitting steps at peak compression and each produced three new contacts during recovery in all three views. Troop contacts use the closest visible source in each group, subject to timing and available playback channels. Battle sounds can reclaim the channels. The [initial recording](march48.wav) exposed a misdirected onset after wading. Shortening the splash alone failed at the [faster cadence](march52.wav). Selecting an idle channel for each new contact resolved that issue in both recorded runs.

| Headless stereo test | Peak | Right minus left, grass hoof | Right minus left, road hoof | Attenuation from 3 to 12 m |
| --- | --- | --- | --- | --- |
| [Normal](march83.wav) · [measurements](march83.txt) | −24.66 dBFS | +5.07 dB | −5.07 dB | 14.87 dB |
| [Faster](fast83.wav) · [measurements](fast83.txt) | −24.72 dBFS | +5.07 dB | −5.07 dB | 15.38 dB |

The [normal check](check83.py) and [fast check](fast83.py) measure the game audio bus with isolated cues. The captures omit other game sounds to allow separate level measurements. Neither visual reviewer heard the audio.

