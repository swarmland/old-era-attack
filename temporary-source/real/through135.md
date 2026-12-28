# Old Era Attack · Three camera views

[Compare squad movement](ranks.html) · [Eight gameplay scenes](index.html) · [Follow the encounter](cross.html?trial=105) · [Construction](frame.html) · [Previous report](through110.md)

The goal remains open. Each reviewer needs to give at least 8/10. The two reviews use separate Antigravity sessions with Gemini 4 Neon High and Claude Opus 5.5 High. Both received identical PNGs without the goal or the other review. A score reflects one reading of a scene. The same baseline can receive different scores in separate comparisons.

## Hit reactions and march orders

[Three cameras at four times](falls.html) · [Command HUD](orders135.html) · [Original replay](crossview129.log) · [Revised fall](crossview134.log) · [Revised HUD](crossview135.log)

The three runs use the same opening positions, march order and spell. The controlled role changes between cameras. By 0.75 seconds the horse has lost all its health in every view. The guard has 2.05 health in command and zero in the other two. The 0.95 second image catches the dismount before landing. The first-person and follow runs hide the HUD. Reviewers saw the two middle times for each fall trial and all four times for the command trial.

| Compared with 129 | A / B | What changed | Reviews |
|---|---|---|---|
| 130 | 130 / 129 | Earlier reach, separation from saddle and last health interval. Neither reviewer saw a meaningful gain. | [Gemini](fallcheck130a.md) · [Claude](fallcheck130b.md) |
| 131 | 129 / 131 | Faster fall, command highlights and leader lines. Both preferred the new command feedback, but joint measurements showed clipping. | [Gemini](fallcheck131a.md) · [Claude](fallcheck131b.md) |
| 134 | 134 / 129 | Boots slow the descent before the hips land. New regression coverage samples both falls every 10 ms. | [Gemini](fallcheck134a.md) · [Claude](fallcheck134b.md) |

The round 131 [rider probe](extremes131.log) found a toe joint 32.4 cm below the local floor. An [infantry probe](extremes133.log) found a 23.5 cm dip. The [revised tests](final135/motion.log) measured four ankle and toe joints over 71 mounted and 89 infantry samples. Both minima were 4.5 cm above the local floor. These are level-ground joint checks. The boot mesh and uneven ground can still produce visible gaps or intersections.

The current fall scored as follows against round 129. Scores refer to two frames and cannot establish animation quality through the entire fall. Each pair shows original → current.

| Camera | Gemini hit identification | Claude hit identification | Gemini reaction physics | Claude reaction physics |
|---|---|---|---|---|
| First person | 2 → 3 | 4 → 4 | 3 → 4 | 3 → 3 |
| Hero follow | 8 → 7 | 6 → 6 | 5 → 6 | 5 → 5 |
| Command | 3 → 6 | 5 → 4 | 4 → 4 | 3 → 3 |

World realism was unchanged in all three comparisons. Gemini scored first person, follow and command 6, 7 and 7. Claude scored them 7, 7 and 6. The tradeoff is visible in the follow frame, where a more decisive dismount places the rider near the edge. The foreground mage, overlapping bodies and fire still obscure the action. The subsequent command comparison below isolates the route and status changes.

### Command feedback

[Gemini](ordersreview135a.md) · [Claude](ordersreview135b.md)

The last health interval now drains over a confirmed visible fall. Live troop bars keep priority. A line follows the falling torso where the last interval sits farther away. The route clears the centre of a visible impact. Selected marching troops show “March · In combat” while acting or recovering from a hit, then revert to “Marching”. Simulation orders are unchanged.

Both preferred round 135. Gemini scored order clarity 6 → 7 and Claude 5 → 7. Both gave HUD readability 6 in both versions. For hit identification Gemini gave 6 → 7 and Claude 4 → 4. The reviewers flagged small status text and units obscured by the fire. The HUD change did not raise world realism. Gemini gave the world 6 in both versions and Claude gave it 3 in both.

[Verification](verified135.log) includes 2,799 checks in 17 native suites, with [69 command UI checks](final135/king_ui.log) and [73 sound checks](final135/sound.log). The [movement replay](contacts135.log) again produced four contacts per unit, none at peak stagger and three during recovery in every view. Headless Chrome checked 48 fall image paths and eight command paths. The WebGL capture logs include dummy sample playback, pointer lock and worker cleanup messages. The native runs logged a certificate warning.

## All ten objectives

[Gemini](p127a.md) · [Claude](p127b.md) · [Game captures](index.html) · [Sound checks](#movement-audio-across-all-three-views)

The ten topics were reconstructed from the earlier implementation and tests. The broad review covers eight staged scenes in round 127. It uses fixed positions for troops. The road encounter and squad trials use simulation orders. The separate summit comparison shows the same 16 troops at each camera distance.

| Photographic realism | Gemini | Claude |
|---|---|---|
| First person | 5 | 6 |
| Hero follow | 6 | 6 |
| Command | 7 | 5.5 |

| Objective | Gemini | Claude | Remaining issue |
|---|---|---|---|
| Camera and perspective | 7 | 7 | Foreground scale and depth |
| Weight and grounding | 5 | 4 | Weak contact on slopes |
| Hit feedback | 5 | 5 | Unit response hard to see |
| Terrain and water | 6 | 6 | Bare rock and repetitive grass |
| Spatial audio and footfalls | Unknown | Unknown | See separate audio and stride tests |
| Construction | 8 | 7 | Worker and footing contact |
| Impact marks | 7 | 5 | Debris and persistence unclear |
| Atmosphere and lighting | 7 | 6 | Uniform haze |
| Commands | 7 | 6 | Formation overlaps targets |
| Match ending | 7 | 7 | Static backdrop |


The largest shared gaps are slope contact and the visibility of a hit. The staged battle shows units standing close together. It cannot establish whether their movement and reactions work in play. The separate movement tests below check their timing.

## Summit and rider changes

[Compare all three views](summit.html) · [Gemini](gradecheck127a.md) · [Claude](gradecheck127b.md)

The new summit has an asymmetric ridge, channels and exposed rock. The rock projection now follows the visible face. The rider counters pitch and bank through the spine and neck while the pelvis stays on the saddle. Resting horses can move a hoof to a nearby foothold on a ledge. Contact shading is narrower around the hoof and avoids projecting onto raised legs.

| Round | A / B | Decision | Independent reads |
|---|---|---|---|
| 112 | 112 / 111 | Rejected the bright rock at eye level | [Gemini](gradecheck112a.md) · [Claude](gradecheck112b.md) |
| 118 | 111 / 118 | Both preferred the ridge at eye level and in follow view. Command was split. | [Gemini](gradecheck118a.md) · [Claude](gradecheck118b.md) |
| 125 | 125 / 118 | Retained the rider balance change. Both preferred the earlier first-person terrain. | [Gemini](gradecheck125a.md) · [Claude](gradecheck125b.md) |
| 126 | 125 / 126 | Discarded the grass and broken paving experiment | [Gemini](gradecheck126a.md) · [Claude](gradecheck126b.md) |
| 127 | 111 / 127 | Combined the revised rock and riders with the earlier grass and paving | [Gemini](gradecheck127a.md) · [Claude](gradecheck127b.md) |
| 128 | 128 / 127 | Rejected the softer soil blend. Both preferred 127 from all three cameras. | [Gemini](gradecheck128a.md) · [Claude](gradecheck128b.md) |

Both reviewers raised the first-person summit scene from 5 to 6 and terrain material from 4 to 6 in the direct 111 versus 127 comparison. Gemini preferred 127 from all three cameras. Claude preferred the old summit in follow and command views. The weaker shadow beneath individual boots remains visible even when the feet pass the height checks.

[Earlier eight-scene review by Gemini](p125a.md) · [Claude](p125b.md)

## Ground contact and cost

- The [height comparison](height125.log) checked 58,081 samples on a 10 cm grid. The maximum difference between shader and gameplay height formulas was 0.162 mm. Triangle interpolation and visible contact remain separate issues.
- The [motion suite](final127/motion.log) checked 2,880 hoof contacts. Over 15 grades, rider head pitch stayed under 8 degrees and roll under 9 degrees. The pelvis stayed within 0.001 mm of its seat. Two ledge cases that failed during development now have regression tests.
- In the [6,000](hoof127.log) and [10,000](additional127.log) placement surveys, the worst gaps ranged from 4.91 cm below the surface to 3.33 cm above it. The 5 cm tolerance catches large errors. Smaller gaps can still look wrong.
- Resting horses reuse the foothold solution until their stance or terrain changes. In 1,743 stationary calls the median fell from 115 to 1 microsecond and the 95th percentile from 191 to 2. All 36 sampled transforms matched between the [uncached](cold127.log) and [cached](warm127.log) runs. This benchmark measures only the placement step.

## Earlier summit verification

[Graphics](final127/graphics.log) · [Motion](final127/motion.log) · [Sound](final127/sound.log) · [Headless summit capture](grade127.log) · [Eight scenes](pass127.log)

[Verification](verified128.log) covered 2,780 checks in 17 native Godot suites including 73 sound checks. The native logs include the macOS certificate warning. Headless WebGL ran with dummy audio. Sample playback and pointer lock warnings limit what can be inferred from these captures. The summit run logged worker pages still allocated at shutdown after saving the images. Headless Chrome checked 896 image loads in the broad gallery, 42 summit images and three audio durations. Still images cannot establish frame pacing, motion or sound quality.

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

[Game integration check](contacts135.log) · [Scene setup](contacts135.gd) · [Stereo recording setup](march83.gd)

A soldier and a mounted unit each generated four stride events in first person, hero follow and command view. The command run used distant batches. A second trial inflicted a heavy hit during the march. Both units stopped emitting steps at peak compression and each produced three new contacts during recovery in all three views. Troop contacts use the closest visible source in each group, subject to timing and available playback channels. Battle sounds can reclaim the channels. The [initial recording](march48.wav) exposed a misdirected onset after wading. Shortening the splash alone failed at the [faster cadence](march52.wav). Selecting an idle channel for each new contact resolved that issue in both recorded runs.

| Headless stereo test | Peak | Right minus left, grass hoof | Right minus left, road hoof | Attenuation from 3 to 12 m |
| --- | --- | --- | --- | --- |
| [Normal](march83.wav) · [measurements](march83.txt) | −24.66 dBFS | +5.07 dB | −5.07 dB | 14.87 dB |
| [Faster](fast83.wav) · [measurements](fast83.txt) | −24.72 dBFS | +5.07 dB | −5.07 dB | 15.38 dB |

The [normal check](check83.py) and [fast check](fast83.py) measure the game audio bus with isolated cues. The captures omit other game sounds to allow separate level measurements. Neither visual reviewer heard the audio.

