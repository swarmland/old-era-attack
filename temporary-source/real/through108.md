# Old Era Attack · Three camera views

[Compare squad movement](ranks.html) · [Eight gameplay scenes](index.html) · [Follow the encounter](cross.html?trial=105) · [Previous report](through100.md)

The goal remains open. Each reviewer needs to give at least 8/10. The two reviews use separate Antigravity sessions with Gemini 4 Neon High and Claude Opus 5.5 High. Both received identical PNGs without the goal or the other review. A score reflects one reading of a scene. The same baseline can receive different scores in separate comparisons.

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

## All ten objectives

[Gemini review](p105a.md) · [Claude review](p105b.md) · [Staged scenes](index.html) · [Audio tests](final106/sound.log) · [Movement and stereo checks](#movement-audio-across-all-three-views)

The eight-scene test uses fixed troop positions. It includes the shadow changes in 105. The subsequent open flanks only apply to group orders with mounted units or siege engines. The scene comparisons use the same light and camera settings across versions, with some variation in animated detail.

| World realism | Gemini | Claude |
|---|---|---|
| First person | 5 | 5 |
| Hero follow | 5.5 | 6 |
| Command | 6.5 | 5 |

| Objective | Gemini | Claude | Remaining issue |
|---|---|---|---|
| Camera and perspective | 7 | 6 | Foreground scale |
| Weight and grounding | 4 | 5 | Hoof contact on slopes |
| Hit feedback | 5 | 5 | Small reactions from overhead |
| Terrain and water | 6 | 6 | Cliff texture and abrupt grass edge |
| Spatial audio and footfalls | Unknown | Unknown | Listen separately. Claude scored visible steps 4. |
| Construction | 6 | 7 | Soil around the foundation |
| Impact marks | 6 | 6 | Faint tracks |
| Atmosphere and lighting | 7 | 7 | Haze and foreground light |
| Commands | 8 | 7 | Small resource text |
| Match ending | 7 | 7 | Static backdrop |

## Road encounter

[Compare cameras](cross.html?trial=105) · [Gemini](crosscheck105a.md) · [Claude](crosscheck105b.md) · [Simulation](crossview105.log)

The three infantry received a march order. Health at 0.55, 0.75 and 2.45 seconds matched the previous run for each camera. In the command trial the guard had 2.05 health at impact and was down by 2.45 seconds. The other two trials had the guard down at impact. The cameras do not all run the same hero under player control.

Each cell shows Gemini / Claude. The strongest agreement was on the persistence of the impact in hero follow. Both found the overhead reaction difficult to read.

| Camera | Realism | Grounding | Reaction | Persistence | Visible steps |
|---|---|---|---|---|---|
| First person | 6 / 6 | 6 / 6 | 6 / 4 | 8 / 7 | 5 / 3 |
| Hero follow | 7 / 6.5 | 8 / 7 | 9 / 7 | 9 / 8 | 7 / 6 |
| Command | 7 / 5.5 | 7 / 6 | 4 / 4 | 8 / 7 | Unknown |

## Test coverage

The headless native run passed 2,542 checks across 15 suites, including [motion](final106/motion.log), [render logic](final106/graphics.log), [command UI](final106/king_ui.log) and 73 sound checks. Native logs include a macOS certificate warning. Headless WebGL reported unsupported sample playback and a worker allocator warning on shutdown after the movement captures. The local gallery test decoded all 54 squad images and checked the slider, plus 848 image loads across the eight scenes. The image checks cannot rate motion smoothness or the quality of the audio mix.

## Earlier measurements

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

## Hit reactions across three views

[Compare the impact](impact.html) · [Gemini](contactcheck97a.md) · [Claude](contactcheck97b.md) · [Watch the sequence one frame at a time](cross.html)

Both reviewers saw six full-size stills at 0.75 seconds. A was round 97 with the change, B was 96. Each pair lists Gemini / Claude. Both picked A for hit clarity in all three views. Gemini preferred B for photographic realism throughout. Claude gave the same realism scores to A and B in the first two views and preferred B overhead.

| View | Clarity before | Clarity after | Realism before | Realism after |
|---|---|---|---|---|
| First person | 5 / 5 | 6 / 6 | 7 / 6 | 6 / 6 |
| Hero follow | 4 / 5 | 9 / 8 | 8 / 6 | 6 / 6 |
| Command | 5 / 4 | 6 / 5 | 7 / 6 | 6 / 5 |

The original camera clipped the mounted unit on the right. The close camera now eases toward a committed spell target by at most 1.91 metres, holds for 0.31 seconds after release, then recentres. Panning cancels it. A follow-up change lets a narrow view pull back by up to 4.5 metres when needed. In the [square viewport test](final98/map.log) the target moved from offscreen at 118% of width to 88%. The [first attempt](final97/map.log) put it at 98%. The target remained clickable at the measured position. Targets beyond this range can still fall outside the view.

The original contact effect only ran on surviving troops. A [visible fall](final98/motion.log) now receives a short rim flash and directed particles when the game confirms it. The same particle pool caps the number of simultaneous contacts at 16 on Ultra. Health bars follow the rendered movement of damaged troops in command view. [Layout tests](final98/king_ui.log) cover up to six bars in one location. Additional bars can overlap once nearby rows are full.

### Simulated encounter

[Scene setup](cross78.gd) · [Before](crossview96.log) · [After](crossview97.log) · [Nine frames reviewed by Gemini](crosscheck97a.md) · [Nine frames reviewed by Claude](crosscheck97b.md)

Each run starts with a squad order and a wizard spell. The simulation advances between captures. At 0.55 seconds the horse already has 124.1 of 170 health while the spell is pending. Other combat is active. At 0.75 seconds the spell has resolved and the horse has fallen. Active contact effects rose from 3, 3 and 4 to 6 in each perspective. The sampled health values and squad destinations match across revisions. At 2.45 seconds a persistent mark remains in all three views. The three samples cannot establish smoothness or exact frame timing.

| Round 97 | Hit clarity | Realism | Grounding | Impact persistence | Visible steps |
|---|---|---|---|---|---|
| First person | 5 / 5 | 6 / 5 | 6 / 6 | 8 / 8 | 5 / 4 |
| Hero follow | 8 / 7 | 7 / 6 | 7 / 7 | 8 / 8 | 8 / 6 |
| Command | 4 / 3 | 7 / 4 | 7 / 6 | 8 / 7 | Unknown |

The reviewers found the straight white rays too conspicuous, especially when combat coincided with the incoming spell. Round 99 shortens the trails, varies launch speed, concentrates heat at the moving tip and dims minor contacts. This change follows the [round 98 assessment](through98.md). The dedicated encounter runs logged a worker allocator error on WebGL shutdown after writing all nine frames.

### Directional sparks

[Compare the updated contacts](spark.html) · [Gemini](contactcheck99a.md) · [Claude](contactcheck99b.md) · [Simulation log](crossview99.log)

This pair uses A for round 96 and B for round 99. Both reviewers still preferred the hero view with the new camera and shorter sparks. Neither found a clear benefit in the first-person or overhead view. The different ratings of the same baseline across blind pairs are a reminder that subjective numbers vary.

| View | Clarity before | Clarity after | Realism before | Realism after |
|---|---|---|---|---|
| First person | 4 / 4 | 4 / 4 | 6 / 5 | 6 / 5 |
| Hero follow | 4 / 5 | 8 / 7 | 6 / 6 | 7 / 6 |
| Command | 3 / 3 | 4 / 3 | 5 / 4 | 5 / 4 |

[Round 99 sequence](cross.html?trial=99) · [Gemini](crosscheck99a.md) · [Claude](crosscheck99b.md)

| Round 99 | Hit clarity | Realism | Grounding | Impact persistence | Visible steps |
|---|---|---|---|---|---|
| First person | 5 / 5 | 7 / 5 | 6 / 6 | 8 / 7 | 7 / 5 |
| Hero follow | 9 / 7 | 7 / 6 | 8 / 7 | 8 / 8 | 8 / 7 |
| Command | 3 / 3 | 6 / 5 | 7 / 6 | 8 / 7 | Unknown |

### Overhead health bars

[Original benchmark](barbench99.log) · [Optimized layout](opt99.log) · [Placement comparison](opt99.gd)

The layout checks the centre cell first and reuses the same nine offsets. Tests used grids of 16, 64, 160 and 320 bars with three spacings each. Each of the 12 comparisons gave the same anchors and occupied cells as before. In 160 iterations of the 320-bar case at 40% spacing, the median time fell from 1.698 to 0.850 ms and p95 from 2.136 to 1.142 ms. This measures only CPU layout. At this density just 81 of the bars found distinct slots, so substantial overlap remains in extreme crowds.

## Follow camera and movement

[Compare the eight scenes](index.html) · [Blind camera review by Gemini](framecheck95a.md) · [Blind camera review by Claude](framecheck95b.md)

Reviewers received six stills in pairs. A was round 93, B was 95. The game positions stayed fixed. The closer lens goes from 44° to 38° and the angle down from 30.5° to 23.5°. The framing also moves the hero slightly lower in the image. The new shadow and pose changes are present in B.

Both reviewers picked the new lens for realism and the prior lens for click-to-move play in every pair. Gemini rated A 7 for realism in all three scenes, and B 8 at the bridge, 8 at the building and 8.5 on the hill. The broader eight-image review scored the same hero frames lower. The one-step zoom adjustment came after both reviews.

Claude gave B 7 for photographic realism and A 6 in all three scenes. For click-to-move, Claude preferred A at the bridge and construction site (8 vs 7 and 8 vs 6), and on the hill (7 vs 6). A shows more ground around the hero and clips fewer objects at the edge.

[Compare both camera distances in the current game](zoom.html). The WebGL worker allocator reported an error at shutdown after all six frames had been written.

### One step wider

The first camera test found the centre of remote inspection had drifted more than two metres from the selected point. The framing offset now fades entirely when leaving follow mode. The [motion check](zoom96/motion.log) measures a standing hero at 24.7% of the screen height, with head and feet at 44.5% and 69.2% from the top. The coverage test now targets 24–29% for the new framing, replacing the prior 14–24% range.

One wheel step out returns to 30.5°. The [input test](zoom96/map.log) measured an increase in visible ground toward the camera from 3.26 to 4.79 metres, and the horizontal distance at mid-screen from the hero to the right edge rose from 4.93 to 6.13 metres. It checks all four corner rays and visible ground bounds at 28 zoom settings. The culling region follows the camera's north-facing view and retains an 86 metre buffer behind the camera.

| Scene | Close | One wheel step out |
|---|---|---|
| Bridge | [Close](zoomframes96/hero.png) | [Wider](zoomframes96/hero_wide.png) |
| Building | [Close](zoomframes96/site.png) | [Wider](zoomframes96/site_wide.png) |
| Summit | [Close](zoomframes96/battle.png) | [Wider](zoomframes96/battle_wide.png) |

The [six-frame check](zoomframes96.log) uses a wheel event and 30 camera and world updates per scene. It follows the visual ratings. The [repeat gameplay run](pass96.log) checks culling and inspection changes before the wheel adjustment. The [per-pixel comparison](repeat96.log) lists mean absolute RGB error on a 0–255 scale and the percentage of pixels whose average channel difference exceeds 20. The frames vary with foliage, water and lighting.

### Resting horses

[Compare stances](summit.html?round=94&view=hero) · [Gemini](gradecheck94a.md) · [Claude](gradecheck94b.md)

In round 94 both reviewers called all three summit views a tie against 93. A shows 94 and B shows 93. Mounts vary which foreleg leads and turn their head and neck. Infantry and riders vary upper-body weight shifts. Ground shadows are tighter. The [motion sweep](zoom96/motion.log) covers three leads across 2,880 static hoof placements. None exceeded 5 cm of clearance or penetration. This measures placement only. Neither reviewer saw a gain in grounding.

## Summit comparison

[Drag to compare](summit.html) · [Capture setup](grade.gd) · [Gemini](gradecheck93a.md) · [Claude](gradecheck93b.md)

The reviewers saw the same six unedited PNGs, identified by view and letter. Neither received the revision key, scores or threshold. For this pair A is round 83 and B is round 93. Both chose B for photographic realism in each view. Both also scored visible grounding exactly as before. The camera and unit setup remain fixed within each pair. The first-person and overhead cameras here face the summit, unlike the road and castle in the broader eight-scene review.

Each pair is Gemini / Claude.

| View | Scene before | Scene after | Terrain before | Terrain after | Grounding after |
|---|---|---|---|---|---|
| [First person](summit.html?view=first) | 4 / 4 | 6 / 6 | 3 / 3 | 6 / 6 | 5 / 5 |
| [Hero follow](summit.html?view=hero) | 5 / 5 | 6 / 6.5 | 4 / 4 | 7 / 6 | 4 / 6 |
| [Overhead](summit.html?view=army) | 6 / 5 | 7 / 6.5 | 5 / 4 | 7 / 6 | Unknown |

### What changed between reviews

| Revision | Comparison | Reviewer observations |
|---|---|---|
| [84](summit.html?round=84) | A 84, B 83 · [Gemini](gradecheck84a.md) / [Claude](gradecheck84b.md) | Shared shading across soil, rock and fragments removed contrasting polygon edges. Both preferred the closer views. Gemini preferred the darker original at distance. |
| [85](summit.html?round=85) | A 84, B 85 · [Gemini](gradecheck85a.md) / [Claude](gradecheck85b.md) | Matching shadows to the sole and changing the road transition made little visible difference. Claude preferred the earlier overhead material. |
| [87](summit.html?round=87) | A 83, B 87 · [Gemini](gradecheck87a.md) / [Claude](gradecheck87b.md) | Both preferred the revised hill, which added gravel and brought the raised edge closer to the meadow. Both still found boot contact weak. |
| [92](summit.html?round=92) | A 92, B 83 · [Gemini](gradecheck92a.md) / [Claude](gradecheck92b.md) | Infantry shift their weight uphill. Horses find support at the rotated shoe and riders balance over the saddle. Claude preferred the original third-person relief. |
| [93](summit.html?round=93) | A 83, B 93 · [Gemini](gradecheck93a.md) / [Claude](gradecheck93b.md) | The short shadow follows the sun. Contact remains difficult to see. Both preferred the revised terrain. |

### Coverage of the contact measurements

[Original boots](stance84.log) · [First correction](stance85.log) · [Isolated heel contact](edge85.log) · [Latest sweep](stance92.log) · [Native regression results](final93/motion.log)

The native test reconstructs the animated boot and hoof surfaces from the mesh, bone transforms and vertex weights. It checks clearance against the continuous profile plus the topmost fragment. The sweep uses 40 heading and position pairs at six radii on one hill, two feet each for the soldier and archer and four for the horse. These are static placements. A moving leg and the rendered tessellation can give different results. A point within 5 cm of the surface can still look wrong.

| Model | Original cases over 5 cm deep | Latest cases over 5 cm deep | Largest penetration | Largest gap |
|---|---|---|---|---|
| Soldier | 240 / 480 | 0 / 480 | 4.69 cm | 3.69 cm |
| Archer | 235 / 480 | 0 / 480 | 2.62 cm | 1.26 cm |
| Horse | 19 / 960 | 0 / 960 | 4.88 cm | 0.86 cm |

Boot counts in the original sweep use measurements rounded to millimetres. One heel initially floated 5.8 cm above a sharp stone. The correction limits lift from an isolated contact. For horses, measuring the [rotated toe](hoof88.log) left ten deep contacts. [More flex](hoof89.log) left nine, [four lateral tests](hoof90.log) left two and [bounded placement](hoof91.log) cleared the rest.

### Performance and expiry

[Profile setup](profile93c.gd) · [Original error](profile93.log) · [Before caching](profile93b.log) · [After caching](profile93c.log) · [Graphics checks](final93/graphics.log)

The first benchmark found that a camera query between spell expiry and the visibility update could read a removed summit. Height and foot support now skip expired entries. A bounded cache reuses exact local positions on the same fragment mesh. Both changes came after the visual captures. Quality changes and hidden peaks bypass cached contacts as needed.

| View | Raised before, median | Raised after, median | Raised after, p95 | Level after, median |
|---|---:|---:|---:|---:|
| First person | 3.510 ms | 2.959 ms | 3.379 ms | 2.247 ms |
| Hero follow | 2.926 ms | 2.429 ms | 2.868 ms | 1.663 ms |
| Overhead | 2.877 ms | 2.357 ms | 2.804 ms | 1.604 ms |

Each run alternated raised and level ground for 300 camera and world updates per condition per view. The units were stationary. The timing excludes GPU work, network traffic and simulation ticks. The [summit capture log](grade93.log) includes a pointer lock warning and a WebGL allocation error at shutdown after all three screenshots. The [broader run](pass93.log) saved all eight frames without that error.


## Five captures of the same encounter

[Switch views and trials](cross.html) · [Initial setup](cross78.gd) · [Wider setup](wide82.gd)

Each role starts with the same order and spell. The controlled slot changes so combat can diverge. Regular captures show 0.55, 0.75 and 2.45 seconds at zoom 26 for command. Trial 82 shows 0.55, 0.95 and 1.55 seconds with command zoom 45 to inspect the transfer from grouped to individual models. The wider trial is a separate diagnostic. Each reviewer received nine original images without previous ratings or targets. Each pair lists Gemini then Claude.

| Trial | View | Realism | Grounding | Hit reactions | Persistent marks | Visible steps |
|---|---|---|---|---|---|---|
| [79](cross.html?trial=79) · [Gemini](crosscheck79a.md) / [Claude](crosscheck79b.md) | First person | 6 / 5 | 6 / 6 | 5 / 3 | 8 / 7 | 4 / Unknown |
| 79 | Hero follow | 7 / 7 | 8 / 7 | 8 / 6 | 9 / 8 | 7 / 6 |
| 79 | Overhead | 7 / 5 | 7 / 6 | 4 / 3 | 8 / 6 | Unknown / Unknown |
| [80](cross.html?trial=80) · [Gemini](crosscheck80a.md) / [Claude](crosscheck80b.md) | First person | 6 / 5 | 7 / 6 | 4 / 4 | 8 / 8 | 5 / 3 |
| 80 | Hero follow | 7 / 6 | 8 / 7 | 8 / 6 | 9 / 8 | 7 / 6 |
| 80 | Overhead | 7 / 6 | 7 / 6 | 3 / 3 | 8 / 7 | Unknown / Unknown |
| [81](cross.html?trial=81) · [Gemini](crosscheck81a.md) / [Claude](crosscheck81b.md) | First person | 6 / 5 | 6 / 5 | 4 / 3 | 8 / 7 | 4 / 4 |
| 81 | Hero follow | 7 / 6 | 7 / 6 | 8 / 7 | 9 / 8 | 7 / 7 |
| 81 | Overhead | 7 / 5 | 7 / 6 | 3 / 3 | 8 / 7 | Unknown / Unknown |
| [82](cross.html?trial=82) · [Gemini](crosscheck82a.md) / [Claude](crosscheck82b.md) | First person | 6 / 6 | 7 / 6 | 4 / 4 | 4 / 3 | 7 / 6 |
| 82 | Hero follow | 7 / 6.5 | 8 / 7 | 8 / 7 | 8 / 8 | 8 / 7 |
| 82 | Wide overhead | 6 / 6 | 7 / 6 | Unknown / 3 | 7 / 6 | Unknown / Unknown |
| [83](cross.html?trial=83) · [Gemini](crosscheck83a.md) / [Claude](crosscheck83b.md) | First person | 6 / 5 | 7 / 6 | 4 / 5 | 8 / 8 | 5 / 5.5 |
| 83 | Hero follow | 7 / 6 | 8 / 7.5 | 8 / 7.5 | 9 / 8.5 | 7 / 6.5 |
| 83 | Overhead | 6 / 5 | 7 / 6 | 4 / 4 | 8 / 7.5 | Unknown / Unknown |

Hero follow came closest on reactions with 8 / 7.5. First person and overhead are still hard to read. The mounted target is partly hidden behind friendly infantry in first person. Both reviewers saw the scorch in all three views.

An [instrumented run](bootcost83.log) used the [same CPU benchmark plus a closer command camera](bootcost83.gd). The standard scenarios did not exercise the boot shadow function. Command zoom 26 exercised it 8,826 times across 300 updates. The function cost 0.101 ms per update on average, 0.116 ms at p95. The entire close command update took 6.337 ms on average. These are CPU timings.


The [wide native replay](native82.log) and [browser replay](crossview82.log) agreed on time, health, effects, marks and whether each subject was rendered individually. At 0.55 s the rider and guard were both drawn as part of a group. At 0.95 s the rider was falling independently. At 1.55 s both were individual falling models. This fixes the disappearance but reviewers still found individual reactions hard to follow at that distance.

In [round 80](crossview80.log) the horse continued its rise with a pivot under the hind feet. The rider moved too far towards the frame edge. [Round 81](crossview81.log) reduced the angle and added a response to nearby visible blasts. The king raises his free arm and nearby troops duck. The movement was subtle enough that Claude still described the king as stationary. Round 82 broke up the rounded stone profile and projected rock texture from three axes.

The [current native replay](native83.log) and [current WebGL capture](crossview83.log) agreed on all nine samples of time, health, effects and marks at the original camera distances. WebGL still logged a worker allocation error at shutdown after saving the last image. Native runs finished without the worker error. The headless Mac build logged a system certificate warning. The WebGL dummy audio driver cannot play samples, so the audio evidence comes from separate native captures.

## Running foot contact

[Before](boot82.log) · [After](boot83.log) · [Regression checks](final83/motion.log) · [Test setup](boot83.gd)

A reviewer flagged a possible floating soldier in [hero follow](crossview81/heroclash.png). I sampled the lowest skinned boot vertex at 64 phases of the running clip on level ground. The maximum height is the peak clearance of the lower boot, so both feet can be in the air. Round 83 keeps the short airborne interval and anchors contact shadows to the moving boots in the existing shadow batch. Counts use the logs rounded to millimetres.

| Model | Max clearance before → after | Phases within 3.5 cm before → after | Deepest penetration after |
|---|---|---|---|
| Soldier | 19.6 → 11.3 cm | 25 → 54 | 1.5 cm |
| Archer | 18.3 → 10.0 cm | 24 → 56 | 1.3 cm |

## Cost and repeatability

[First run](bench83.log) · [Repeat](bench83b.log) · [Previous](bench79.log)

The two Ultra headless runs gave first person, hero follow and overhead CPU update p95 times of 6.858 / 5.265 / 8.406 ms and 4.032 / 3.369 / 7.817 ms. The previous run recorded 3.754 / 3.160 / 7.423 ms. Both new runs were slower. Load varied between runs and GPU cost was not measured. All three simulation hashes remained 1632432078, 1156767452 and 410289714.

## The visible hoof against the surface

[Compare the eight scenes](index.html) · [See the encounter timeline](command.html?trial=78) · [Three perspectives on one encounter](cross.html)

The prior test correctly located the four foot joints. It could miss a toe intersecting a raised rock. The new test also skins vertices bound to each foot and records the lowest clearance from the ground and visible rocks for 40 headings at six distances. It checks 960 stationary shoes with the game rig. It does not establish whether the moving gait is smooth or the shadows are convincing.

| Geometry and pose | Shoes buried over 5 cm | Worst penetration | Largest air gap |
|---|---:|---:|---:|
| [Previous](soles77.log) | 132 | 21.4 cm | 0.7 cm |
| [Six support samples per hoof](soles77b.log) | 34 | 17.5 cm | 2.1 cm |
| [First stone shelves](soles77c.log) | 25 | 15.4 cm | 2.0 cm |
| [Irregular plates and wider bevels](final79/motion.log) | 19 | 10.7 cm | 2.5 cm |

The [first shelves](pass77/battle.png) repeated the same six sides. The [next version](pass78/battle.png) varies the fracture direction, silhouette and soil cover. A shared mesh now uses 24,522 vertices instead of 26,820. The [camera check](final79/graphics.log) covers 3,564 points around the summit. The simulation and camera now follow the same ledges used by the poses. The radial collapse curve is unchanged. The correction arrived after round 78. [Round 79](pass79/battle.png) includes the aligned follow camera.

## Running encounters

Both reviewers checked [the earlier sequence](command.html?trial=77). [Gemini](fieldcheck77a.md) and [Claude](fieldcheck77b.md) gave grounding 6 / 5, hits 7 / 7, persistent marks 8 / 7 and orders 8 / 8. Gemini could not score footfalls and Claude gave them 2.

[Revised route](command.html?trial=78) · [Gemini](fieldcheck78a.md) · [Claude](fieldcheck78b.md) · [Matched event check](matched78.txt)

In round 78 the moving command sequence earned 8 / 8 for persistent marks and 8 / 8 for readable orders. Grounding was 6 / 6, hits 6 / 7 and visible footfalls unknown / 2. The recorded times, health and active effect counts agreed across rounds 77 and 78. Both command runs reported a worker allocation error after the last frame. The main staged runs completed without this message.

## What the shadows contributed

[Compare all three views](index.html) · [New command encounter](command.html?trial=76) · [Gemini](fieldcheck76a.md) · [Claude](fieldcheck76b.md)

The [diagnostic run](ground76.log) held shader time and the camera fixed using the round 75 summit geometry. Each capture waited for three rendered frames after switching effects. Starting with [both effects](ground76/original.png), I hid [the 48 contact patches](ground76/no_contacts.png), disabled [both layers](ground76/no_ao_contacts.png), then restored [contact alone](ground76/no_ao.png) and finally [both](ground76/restored.png).

The [measurement](light76.txt) uses the mean RGB value on a 0–255 scale for a lower slope rectangle, x 370–809 and y 415–624. Removing contact patches raised the mean by 7.39. Removing screen space occlusion raised it by 3.25. Restoring both reproduced the starting frame. [Measurement code](light76.py) · [Scene script](ground76.gd)

The [revised slope](pass76/battle.png) has lighter body shadows and narrower hoof shadows. The physical stance is unchanged. The [first-person camera](pass76/first.png) leaves more room to see the path when the hands are at rest. Command view uses projected pixel size to enlarge loose soil and dust around foot contacts, with a world size limit.

[Moving command sequence](command.html?trial=76) · [Gemini](fieldcheck76a.md) · [Claude](fieldcheck76b.md)

The two reviewers scored orders 8 / 8, persistent marks 8 / 7, hit feedback 6 / 7 and grounding 6 / 5. Gemini could not rate footfalls and Claude gave them 1. Neither could identify distinct steps. The [paired check](matched76.txt) matched orders, targets, sample times, health, effect counts and print counts across both runs. Pixel differences include moving foliage and lighting. The [command log](commandfight76.log) again reports an outstanding worker allocation on shutdown after all nine frames. The [standard capture log](pass93.log) does not.

## What changed in rounds 73 to 75

[Compare the three perspectives](index.html) · [See all nine command frames](command.html?trial=75) · [Gemini on the encounter](fieldcheck75a.md) · [Claude on the encounter](fieldcheck75b.md)

The [older tree](pass72/first.png) used a single broad spray per twig. The [new version](pass75/first.png) gives the four close deciduous meshes two smaller shoots at different angles. Distant meshes retain their original triangle count. Indexing lets the two triangles of each shoot reuse vertices. This adds detail to nearby crowns, with more geometry to draw in close views.

The road material originally transitioned 1.68 m inside the bridge. [The worn final course](pass75/hero.png) now slopes down from the deck to the cobbles. The [first gravel pass](final74/graphics.log) exceeded the 108,000 vertex budget. The [revised mesh](final75/graphics.log) uses 107,352 vertices for gravel and approaches.

[On impact](pass75/orders.png), the glint has a minimum size in screen pixels until it reaches its world size limit. [Two seconds later](pass75/after.png), hot seams remain visible in the crater floor. Compare the [previous crater](pass74/after.png). The command trial uses the same [simulation setup](kicks.gd) as round 68. The fixed summit view has no hit in progress.

In the running encounter, Gemini and Claude gave grounding 6 / 5, hits 6 / 6, persistent marks 8 / 7, commands 8 / 6 and footfalls 2 / 1. The [simulation log](commandfight75.log) recorded 45 prints at 2.45 s, including 20 recent ones. All nine frames were captured before Godot logged an outstanding worker allocation during shutdown. The main comparison did not log that error.

## Round 72 footfalls and performance

[Previous audio](march54.wav) · [New audio](march83.wav) · [Fast sequence](fast83.wav)

The new footsteps use shorter splash sounds and more grit on hard ground. The old rising chirp is gone. At speed the repeated pattern is still audible. The separate stereo measurements below test direction and attenuation. These clips do not establish how footsteps will sound under music and crowd noise.

The [Ultra benchmark](bench72.log) averaged 2.41 ms per CPU update in first person, 1.67 ms in hero follow and 3.62 ms in command view. All three state hashes match round 63. This test excludes GPU rendering and cannot measure the cost of the extra paving samples. The native runs logged a system certificate warning. The headless browser logged unsupported audio sample playback, so sound was recorded separately from the native audio bus.

## Slope and contact tests

[Round 69](pass69/battle.png) made the shadows too dark under the riders. [Round 70](pass70/battle.png) reduced broad shadows and kept the separate hoof contacts. The [close road](pass70/first.png) now uses up to four samples to estimate shallow mortar depth from the scan. This approximation can treat dark stone as a recess. The extra samples fade out by 13 metres and are disabled on reduced textures.

The [first asymmetric summit](pass71/battle.png) failed the [hoof](final71/motion.log) and [ankle](final71/champion.log) checks. The worst errors were 20.9 cm and 13.0 cm. The [revised profile](pass72/battle.png) spreads the same elevation change over wider slopes. [Motion](final72/motion.log) and [champion](final72/champion.log) now pass their original limits. The stationary mount test samples four animated hoof bones at 240 placements. The [graphics suite](final72/graphics.log) also checks for at least 1.2 m of elevation variation around the shoulders, and verifies the summit height and rim. Passing these tests cannot establish that the poses look convincing.

The [first-person view](pass72/first.png) uses more variation in low mist density and colour. The [hero view](pass72/hero.png) and [command view](pass72/army.png) use the same world. Overhead cameras skip the valley mist.

[Compare across three views](index.html) · [Watch the nine-frame command encounter](command.html) · [Gemini](fieldcheck68a.md) · [Claude](fieldcheck68b.md)

## Footsteps in command view

The [same squad order](kicks.gd) was repeated with a low puff moving back along the foot axis and a longer windblown plume. The [renderer log](commandfight68.log) counts active prints and those younger than 870 ms. The counts establish emission. The reviewers judged what could be distinguished from the grass and blast effects. The [native check](final68/graphics.log) verifies the three cards share a single footprint instance. This adds two triangles per print, with the existing cap of 156 prints. The sound checks are independent.

At 2.45 seconds, 20 of 45 tracked prints were recent. A separate [fixed shader time test](probe68.cjs) held the match still and switched only the dust layers off and on. The [first capture](dust68/clash.png) and [repeat](dust68/clash_repeat.png) matched in every RGB channel. With [dust disabled](dust68/clash_off.png) the change exceeded 16 of 255 levels in at least one channel at 1,548 pixels, or 0.19% of the frame. The [earlier sample](probe68.txt) at 1.60 seconds failed the repeat check and is excluded. This establishes that dust renders at 2.45 seconds. Neither reviewer could distinguish the individual footsteps in the normal encounter. The WebGL probe also logged the worker pool warning after capture.

| Subject | Gemini | Claude |
| --- | --- | --- |
| Weight and grounding | 6 | 6 |
| Visible hit feedback | 7 | 7 |
| Persistent marks | 8 | 8 |
| Readable orders | 8 | 8 |
| Visible footfalls | 1 | 2 |

[Compare all three perspectives](index.html) · [Inspect the first full squad order](command.html?trial=67) · [Command review by Gemini](fieldcheck67a.md) · [Command review by Claude](fieldcheck67b.md)

## Squad order with formation spacing

In the [first encounter](commandfight.gd) each soldier had a scripted march directive to one point. This caused stacking. The [second encounter](dispatch.gd) issued a single squad order. The [game](commandfight67.log) assigned three different positions. The route is now drawn under health bars and hero badges. Since both the order setup and the drawing changed, the two runs cannot isolate the effect of either change.

| Subject | Gemini | Claude |
| --- | --- | --- |
| Weight and grounding | 7 | 4 |
| Visible hit feedback | 7 | 6 |
| Persistent marks | 8 | 7 |
| Readable orders | 8 | 8 |
| Visible footfalls | Unknown | 2 |

All three command runs logged a worker pool allocator error on shutdown after all nine frames were written. Neither headless run establishes smoothness or hardware frame rate. The primary comparison still uses the same eight scenes across three views. The summit shot is a static formation and has no programmed hit.

[First command experiment](command.html?trial=66) · [Gemini](fieldcheck66a.md) · [Claude](fieldcheck66b.md)

## What changed in rounds 64–66

The [first pass](pass64/orders.png) widened short spark trails at distance and gave the route a dark backing. The [renderer](pass64.log) emitted three mounted and three infantry contacts. Both reviewers scored the hit 4 despite those events. The [worksite](pass65/site.png) then gained a loading bay and brighter airborne sawdust. The [measured position](bay64.log) of the builder put the original rail through the working space. A [mesh test](final66/graphics.log) now checks horizontal clearance at that point.

[Recent damage](pass66/orders.png) appears briefly on troop health bars, then recedes to the current value. [Turf](pass66/after.png) uses elongated marks rotated into eight directions. The [integration test](contacts101.log) checked two impacts per role at 35 and 105 ms, cleanup by 630 ms, and footsteps through interruption and recovery. The earlier stereo tests cover direction and volume. Neither reviewer listened to the audio.

## A command encounter at 20 simulation ticks per second

The [setup](commandfight.gd) stages a squad, other troops and a wizard with a single cast order. The [running simulation](commandfight66.log) handles movement and damage. The nine stills cannot measure the continuity of motion. These scores are separate from the overall eight-scene review.

| Subject | Gemini | Claude |
| --- | --- | --- |
| Weight and grounding | 7 | 6 |
| Visible hit feedback | 7 | 7 |
| Persistent marks | 8 | 8 |
| Readable orders | 8 | 7 |
| Visible footfalls | 1 | Unknown |

[First person](pass63/first.png) · [Hero follow](pass63/hero.png) · [Command](pass63/army.png) · [Worksite](pass63/site.png) · [Summit](pass63/battle.png)

The stepping stone material treated low roadside pebbles as wet because their tops sat below its water threshold. The roadside now uses a dry finish and six sides per stone. The [graphics check](final63/graphics.log) counted 103,680 vertices, or 34,560 triangles for 1,920 unindexed stones. The old twelve-sided version used 69,120 triangles for those stones. The same random samples preserve placement. Ambient light energy rose from 0.49 to 0.63.

[Compare mounted units](pass62/battle.png) · [Earlier formation](pass61/battle.png) · [Inspect roof weathering](pass62/site.png) · [Earlier roof](pass61/site.png)

Five shared finishes use stable unit IDs and the existing coat texture. The saddle region is masked in the rest pose. Roof tiles vary by course, with wear along the exposed edge, runoff below and patches of moss. The simulated fight and contact tests below predate these two changes.

[Inspect the spell and fall](livefight.html) · [Before the cast](livefight61/windup.png) · [First contact](livefight61/burst.png) · [At 1.6 seconds](livefight61/fight.png)

[Hear the new march](march54.wav) · [Hear a faster cadence](march53.wav) · [Inspect the slope](pass62/battle.png)

## Photographic plausibility

The three numbers in each cell are first person, following hero and overhead command. The initial assessment mixed earlier gameplay footage and asset studies. Subsequent rounds used staged Godot WebGL captures at 1152 × 720. The locations stayed fixed, although the staging, movement, camera distance and combat sequence evolved. Comparisons cannot establish hardware performance or the quality of motion.

| Round | Gemini | Claude |
| --- | --- | --- |
| Initial assessment | [3 views · 4 / 3.5 / 3](../realism-check/gemini.md) | [3 / 2 / 3](../realism-check/claude.md) |
| Troop shadows and terrain | [4.5 / 5.5 / 6.5](p2a.md) | [5 / 5.5 / 4.5](p2b.md) |
| Framing, ground marks and riverbanks | [4 / 5 / 4](p3a.md) | [5 / 5.5 / 5](p3b.md) |
| Rock scatter, foreground foliage and regicide | [4.5 / 5 / 6](p4a.md) | [5 / 5 / 6](p4b.md) |
| Ground shading and mount alignment | [5 / 6 / 6.5](p5a.md) | [5 / 6 / 4.5](p5b.md) |
| Broken ground, cooling fragments and char | [5 / 6 / 5](p6a.md) | [5 / 6 / 5](p6b.md) |
| Lower command camera, water, haze and individual hoof placement | [5 / 6 / 6](p9a.md) | [4.5 / 5.5 / 6](p9b.md) |
| Soil fragments, trampled grass, hoofprints and daylight glass | [5 / 6 / 5.5](p10a.md) | [6 / 6.5 / 5](p10b.md) |
| Road continuity and raised grass | [5 / 6 / 5](p11a.md) | [5 / 5.5 / 4.5](p11b.md) |
| Road lighting and torn soil | [5 / 6 / 6.5](p12a.md) | [5 / 5.5 / 5](p12b.md) |
| Cold ash, tread shapes and stone dust | [5 / 6 / 6](p13a.md) | [5 / 6 / 4–5](p13b.md) |
| Grass compression and scuffs | [5 / 6 / 5](p14a.md) | [5 / 6 / 5](p14b.md) |
| Mounted reaction | [5.5 / 6 / 6](p15a.md) | [5 / 6 / 6](p15b.md) |
| Forest ridges and weathered castle walls | [5 / 6 / 6](p16a.md) | [5 / 5.5 / 4.5](p16b.md) |
| Worksite and builder | [5 / 6 / 5.5](p17a.md) | [6 / 6 / 4.5](p17b.md) |
| Hillside paving | [5 / 6 / 6](p18a.md) | [5 / 5.5 / 4.5](p18b.md) |
| Slope mapping and hoof shadows | [5 / 6 / 6](p19a.md) | [5 / 5.5 / 4.5](p19b.md) |
| Rock shelves and mist | [5 / 6 / 5](p20a.md) | [5 / 5.5 / 5](p20b.md) |
| Beveled bridge and cooling debris | [5 / 6 / 6](p21a.md) | [5 / 5 / 4](p21b.md) |
| Overhead shadow projection and directional reactions | [4.5 / 5 / 5.5](p22a.md) | [5 / 5 / 5](p22b.md) |
| Recovery step, soil pressure and smoke | [5 / 6 / 6.5](p23a.md) | [5 / 5.5 / 4.5](p23b.md) |
| Castle celebration | [5 / 6 / 6.5](p24a.md) | [5.5 / 5.5 / 4.5](p24b.md) |
| Infantry stance and crumbling keep | [4 / 5.5 / 6.5](p31a.md) | [5 / 5.5 / 4.5](p31b.md) |
| Physical impacts and prints | [5 / 6 / 5](p35a.md) | [5 / 5 / 4.5](p35b.md) |
| Hero scale and health bars | [5 / 6.5 / 6](p39a.md) | [5 / 5.5 / 5](p39b.md) |
| Follow framing and summit rock | [5 / 6 / 7](p42a.md) | [5 / 5.5 / 4.5–5](p42b.md) |
| Smaller debris and revised burns | [4 / 6 / 6](p45a.md) | [6 / 6 / 6.5](p45b.md) |
| Rock support and canopy trial | [5 / 6 / 6](p47a.md) | [6 / 6 / 6.5](p47b.md) |
| Anchored ivy, hoof angles and debris | [5 / 5 / 6.5](p48a.md) | [6 / 6 / 5](p48b.md) |
| Projected contact and directional particles | [5 / 5 / 6](p49a.md) | [5 / 5.5 / 4.5](p49b.md) |
| Softer contacts, closer camera and wet ford | [5 / 6 / 7](p50a.md) | [5.5 / 6 / 6](p50b.md) |
| Stagger, charred soil and sky fill | [6 / 6 / 6](p52a.md) | [5 / 5 / 6](p52b.md) |
| Spreading fire and collision response | [5 / 6 / 6.5](p55a.md) | [5.5 / 6 / 6.5](p55b.md) |
| Close framing, ash floor and grass response | [5 / 6 / 6](p61a.md) | [5 / 5.5 / 5](p61b.md) |
| Varied mounts and weathered roof pitches | [6 / 6.5 / 7](p62a.md) | [5 / 5 / 5](p62b.md) |
| Dry roadside gravel and skylight | [5 / 6 / 6.5](p63a.md) | [5 / 5.5 / 5.5](p63b.md) |
| Projected sparks and order path | [5.5 / 6.5 / 6.5](p64a.md) | [5 / 6 / 5](p64b.md) |
| Open loading bay and sawdust | [5 / 6 / 6](p65a.md) | [6 / 6 / 5.5](p65b.md) |
| Health loss and directional tracks | [5 / 6 / 7](p66a.md) | [5.5 / 6 / 5.5](p66b.md) |
| Routes beneath health bars and badges | [4 / 5 / 6](p67a.md) | [5 / 6 / 5.5](p67b.md) |
| Directional heel dust and drift | [5 / 6 / 6](p68a.md) | [5 / 5.5 / 4.5](p68b.md) |
| Canopy, contact and rock detail | [4.5 / 6 / 6.5](p69a.md) | [5 / 6 / 6 (battle 5)](p69b.md) |
| Paving relief and softer body shadows | [5 / 6 / 7](p70a.md) | [5 / 5.5 / 5](p70b.md) |
| Steep ledges · rejected | [5 / 6 / 7](p71a.md) | [5 / 5.5 / 6.5](p71b.md) |
| Wider ledges and broken valley mist | [5 / 6.5 / 7](p72a.md) | [5 / 5.5 / 5.5](p72b.md) |
| Forked leaf clusters | [5 / 6.5 / 7](p73a.md) | [5 / 6 / 5](p73b.md) |
| Worn bridge approaches · exceeded gravel budget | [4.5 / 6 / 6](p74a.md) | [5.5 / 6.5 / 6](p74b.md) |
| Ember seams, smoke and hit glints | [5 / 6 / 6](p75a.md) | [5 / 6 / 5](p75b.md) |
| First-person framing and contact shadows | [5.5 / 6.5 / 7.5](p76a.md) | [4.5 / 5.5 / 5](p76b.md) |
| Sampled hoof contact and softer flame overlap | [5 / 5.5 / 6](p77a.md) | [5 / 6 / 5.5](p77b.md) |
| Fractured shelves and selection arcs | [5 / 5.5 / 6.5](p78a.md) | [6 / 6.5 / 5.5](p78b.md) |
| Shared elevation and clean rematches | [5 / 5.5 / 6.5](p79a.md) | [5 / 5.5 / 6](p79b.md) |
| Reactions and weathered outcrops | [5.5 / 6 / 6.5](p82a.md) | [5 / 6 / 5](p82b.md) |
| Boot pressure and stride | [5 / 6 / 6](p83a.md) | [5.5 / 6 / 6](p83b.md) |
| Summit shading and stance | [5 / 5.5 / 6.5](p93a.md) | [5.5 / 6 / 5](p93b.md) |
| Lower follow lens and mount variations | [5 / 5.5 / 6](p95a.md) | [5 / 6 / 6](p95b.md) |
| Visible falls and spell framing | [5.5 / 6 / 7](p98a.md) | [5.5 / 6 / 6](p98b.md) |
| Shorter sparks and bystander crouch | [5 / 6 / 7](p100a.md) | [5 / 5.5 / 5](p100b.md) |

## Historical scores through round 100

Each pair lists Gemini then Claude. Tactical UI readability scored 8 / 7 in round 100. The gameplay scores below come from the eight-scene review. The separate endings study follows. See [previous rounds](through98.md).

| Objective | Round 23 | Round 24 | Round 31 | Round 35 | Round 39 | Round 42 | Round 45 | Round 47 | Round 48 | Round 49 | Round 50 | Round 52 | Round 55 | Round 61 | Round 62 | Round 63 | Round 64 | Round 65 | Round 66 | Round 67 | Round 68 | Round 69 | Round 70 | Round 71 | Round 72 | Round 73 | Round 74 | Round 75 | Round 76 | Round 77 | Round 78 | Round 79 | Round 82 | Round 83 | Round 93 | Round 95 | Round 98 | Round 100 | Remaining issue |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Camera and perspective | 7 / 7 | 7 / 6 | 7 / 6 | 7 / 6 | 7 / 6 | 7 / 6 | 7 / 6 | 6 / 6 | 7 / 7 | 7 / 7 | 7 / 7 | 7 / 7 | 7 / 6 | 7 / 6 | 7 / 7 | 7 / 7 | 7 / 7 | 7 / 7 | 7 / 7 | 6 / 7 | 7 / 7 | 7 / 7 | 7 / 7 | 7 / 6 | 7 / 6 | 7 / 7 | 6.5 / 7 | 7 / 7 | 7.5 / 6 | 7 / 7 | 7 / 7 | 7 / 7 | 6.5 / 7 | 7 / 6 | 7 / 6 | 6.5 / 6 | 7 / 7 | 7 / 6 | Foreground scale and summit framing |
| Weight and grounding | 5 / 5 | 5.5 / 4.5 | 5 / 4 | 5 / 5 | 5 / 6 | 5 / 4 | 5 / 6 | 5 / 5 | 5 / 5 | 4 / 4 | 5 / 4 | 5 / 5 | 4.5 / 5 | 4 / 4.5 | 5.5 / 5 | 5.5 / 5 | 5 / 5 | 5 / 5 | 5 / 6 | 4 / 5 | 5 / 4.5 | 4.5 / 4 | 5 / 5 | 5 / 5 | 5 / 4 | 5.5 / 4 | 5 / 4 | 5 / 4 | 5.5 / 4 | 5 / 4 | 4.5 / 5 | 4.5 / 4 | 4.5 / 5 | 5 / 5 | 4 / 4 | 4.5 / 4 | 5 / 4 | 5 / 4 | Rigid ranks and weak contact on slopes |
| Hit feedback | 4 / 6 | 6 / 5 | 5 / 5 | 5 / 6 | 5 / 6 | 5 / 5 | 5 / 5 | 4 / 6 | 5 / 5 | 5 / 5 | 5 / 5 | 5 / 4 | 5 / 5 | 5 / 5 | 5 / 5 | 4 / 4 | 4 / 4 | 5 / 5 | 4 / 4 | 5 / 5 | 5 / 5 | 5.5 / 4 | 5 / 4 | 6 / 4 | 4 / 5 | 5 / 5 | 5.5 / 6 | 4 / 5 | 6.5 / 4 | 5 / 5 | 4 / 4 | 5.5 / 5 | 5.5 / 6 | 6 / 4 | 5 / 5 | 4.5 / 3 | 5 / 5 | 4 / 5 | Recoil hard to see |
| Terrain and water | 6.5 / 5 | 6.5 / 5.5 | 6 / 5 | 6 / 5 | 6.5 / 6 | 6 / 5 | 6 / 7 | 6 / 6 | 6 / 5 | 6 / 5 | 6 / 6 | 7 / 6 | 6 / 6 | 6 / 5.5 | 6.5 / 6 | 7 / 6 | 7 / 6 | 7 / 6 | 7 / 6 | 5 / 6 | 7 / 5.5 | 6 / 7 | 7 / 6 | 6 / 5.5 | 6.5 / 5 | 7 / 6 | 6.5 / 6 | 6 / 6 | 7 / 6 | 6 / 6 | 5.5 / 6 | 6 / 5 | 5.5 / 6 | 6 / 6 | 5 / 6 | 5.5 / 5 | 7 / 6 | 6 / 5.5 | Rock on the summit looks stretched |
| Spatial audio and footfalls | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | Unrated | See movement and stereo checks |
| Construction | 7 / 7 | 7.5 / 6.5 | 6.5 / 6.5 | 6 / 7 | 6 / 7 | 7 / 7 | 7 / 7 | 7 / 7 | 7 / 8 | 6 / 6.5 | 7 / 7 | 7 / 7 | 6 / 7.5 | 5 / 6.5 | 7 / 7 | 6 / 6 | 6 / 7 | 8 / 7 | 7 / 7 | 7 / 7 | 7 / 7 | 7.5 / 7 | 7 / 6 | 7 / 7 | 7 / 7 | 8 / 7 | 7.5 / 7 | 7 / 8 | 7.5 / 7 | 7 / 7 | 7.5 / 7 | 7.5 / 7 | 7.5 / 7 | 8 / 7 | 7.5 / 7 | 6 / 7 | 7 / 7.5 | 7 / 7 | Tool contact and material handling |
| Impact marks | 6.5 / 6 | 6.5 / 5 | 6 / 4.5 | 6 / 6 | 5.5 / 5.5 | 4 / 5 | 7 / 5 | 7 / 6 | 6 / 5 | 7 / 5.5 | 6 / 6 | 7 / 5 | 6 / 6 | 6 / 4 | 7 / 6 | 6 / 5 | 6.5 / 4 | 6 / 5 | 6 / 5 | 6 / 5 | 7 / 5.5 | 6.5 / 4 | 7 / 5 | 7 / 4 | 7.5 / 4 | 6.5 / 5 | 6 / 6 | 5 / 5 | 7 / 5 | 7 / 3 | 7 / 3 | 7 / 3 | 7 / 4 | 7 / 4 | 7 / 5 | 6 / 5 | 6 / 6 | 6 / 4 | Repeated specks and weak ground relief |
| Atmosphere and lighting | 7.5 / 7 | 7.5 / 6.5 | 6.5 / 6 | 7 / 6 | 7.5 / 7 | 7 / 6.5 | 7 / 7 | 6 / 7 | 7 / 7 | 7 / 6 | 7 / 7 | 7 / 7 | 7 / 7 | 6 / 6.5 | 7.5 / 7 | 7.5 / 7 | 7.5 / 7 | 7 / 7 | 7.5 / 7 | 6 / 7 | 7 / 6 | 7 / 7 | 7 / 7 | 7 / 7 | 7.5 / 6.5 | 7.5 / 7 | 6.5 / 7 | 7 / 7 | 7.5 / 6 | 7 / 7 | 7 / 7 | 7.5 / 7 | 7 / 7 | 7 / 6.5 | 6.5 / 7 | 6.5 / 6 | 7.5 / 7 | 7 / 6.5 | Overhead depth and foliage |
| Commands | 8 / 7 | 8 / 7.5 | 8 / 7 | 8 / 7 | 8 / 7 | 8 / 7 | 8 / 8 | 7 / 7 | 8 / 7 | 8 / 7 | 8 / 7 | 8 / 7 | 7.5 / 7 | 7 / 7 | 8 / 7 | 8 / 6 | 8 / 7 | 8 / 7 | 7.5 / 7 | 8 / 8 | 8 / 7 | 8 / 7 | 8 / 7 | 8 / 7 | 8 / 7 | 7.5 / 7 | 7.5 / 8 | 8 / 8 | 8 / 7 | 8 / 7 | 8 / 7 | 8 / 7 | 8 / 7 | 8 / 7 | 7.5 / 7 | 7.5 / 7 | 8 / 7 | 8 / 7 | Path and badges overlap in dense groups |
| Match ending | 5 / 8 | 7.5 / 7 | 7 / 8 | 7 / 7 | 6.5 / 8 | 7 / 7.5 | 8 / 8 | 7 / 7 | 8 / 7 | 8 / 7.5 | 8 / 8 | 8 / 7 | 8 / 7.5 | 7 / 7 | 7.5 / 8 | 8 / 7 | 7.5 / 8 | 7 / 8 | 7.5 / 8 | 7 / 8 | 8 / 7 | 8 / 8 | 7 / 7 | 8 / 6 | 7.5 / 7 | 8 / 7 | 7.5 / 8 | 7 / 7 | 8 / 7 | 7 / 7 | 7.5 / 7 | 8 / 7 | 6 / 7 | 8 / 7 | 7 / 8 | 7.5 / 7 | 7.5 / 7.5 | 7 / 8 | Full sequence still feels static |

## Endings under closer inspection

[Inspect the staged matches](outcomes.html). Each reviewer received nine stills across a King win by regicide, a Shooter loss by siege and a Wizard win by siege. The [test setup](outcomes.gd) sets the clocks and positions, then triggers an actual kill or a fatal siege hit. The short scenarios produce mostly zero statistics. Round 26 was an internal camera check. Timing and smoothness require a continuous playback test. The [comparison](index.html) uses round 48. The dedicated study also tests the revised title fade.

| Revision | Match feel | World realism | Result clarity |
| --- | --- | --- | --- |
| Castle reveal [Gemini](resultcheck24a.md) · [Claude](resultcheck24b.md) | 5 / 6 | 4 / 4 | 8 / 7 |
| Delayed panels and muted loss [Gemini](resultcheck25a.md) · [Claude](resultcheck25b.md) | 5 / 6 | 4 / 5 | 8 / 8 |
| Falling palace [Gemini](resultcheck27a.md) · [Claude](resultcheck27b.md) | 6 / 6 | 4 / 4 | 8 / 7 |
| Delayed scoreboard and leader [Gemini](resultcheck28a.md) · [Claude](resultcheck28b.md) | 5 / 6 | 4 / 4.5 | 8 / 8 |
| Instanced rubble [Gemini](resultcheck31a.md) · [Claude](resultcheck31b.md) | 6 / 6 | 4 / 4 | 8 / 8 |
| Fading header [Gemini](resultcheck32a.md) · [Claude](resultcheck32b.md) | 6 / 6 | 4 / 4 | 8 / 8 |

The closing scene uses the actual palace mesh with a shader that folds and clips the upper floors. The smoke uses a camera-facing plane. A [single instanced mesh](../../masonry_fall.gd) adds 448 independent ballistic trajectories and 22 dust puffs timed to landings. The rubble follows an authored height distribution with one bounce. Pieces have no rigid-body interaction with one another. The dedicated review flagged early buttons, chunky rubble and flat fire. The final revision delays the panels to 3.15 seconds, keeps exit and replay available and credits a unique takedown leader. The [source](../../results.gd) contains the camera, display and scoreboard logic.

## A spell during a simulated fight

[Inspect nine frames](livefight.html) · [Game log](livefight52.log) · [Setup](livefight52.gd) · [Gemini](fightcheck52a.md) · [Claude](fightcheck52b.md)

The initial positions of four nearby units were staged. The wizard issued one spell command. The game then ran its normal 20 Hz match loop through 3.95 seconds. The HUD was hidden. At 0.65 seconds cavalry health reached zero, the nearby infantry unit had 25 health left and the allied soldier had 81. At 1.15 seconds the infantry unit was still alive. By 1.60 seconds it had fallen. The reviewers saw the images separately, without these health values.

Both reviewers interpreted the infantry unit behind the horse as a rider still sitting on the fallen mount. A [native replay](fallcheck52.log) tracked each skeleton. At 1.6 seconds the rider’s head was 0.25 m above ground, with the infantry unit’s head at 1.54 m. The figures overlap from the follow camera. The archer did disappear by 2.45 seconds.

The second build keeps nearby fallen infantry visible for 4.6–5.46 seconds within the same per-tier limit and adds contact under the resting body. The [second native replay](fallcheck53.log) confirms all three fallen units remain at 3.95 seconds. See the [second capture](livefight53.log) and [scene setup](livefight.gd).

| Fight | Hero realism | Grounding | Hits | Visible steps | Marks |
| --- | --- | --- | --- | --- | --- |
| Original · [Gemini](fightcheck52a.md) / [Claude](fightcheck52b.md) | 7 / 6 | 5 / 4 | 4 / 5 | 4 / 2 | 6 / 6 |
| Extended aftermath · [Gemini](fightcheck53a.md) / [Claude](fightcheck53b.md) | 6 / 6 | 5 / 4 | 4 / 5 | 5 / 3 | 7 / 6 |
| Firelight · [Gemini](fightcheck54a.md) / [Claude](fightcheck54b.md) | 6 / 6 | 5 / 4 | 4 / 6 | 4 / 2 | 7 / 7 |
| Sidestep · [Gemini](fightcheck55a.md) / [Claude](fightcheck55b.md) | 5 / 6 | 4 / 5 | 5 / 5 | 4 / 2 | 6 / 6 |
| Interrupted step · [Gemini](fightcheck56a.md) / [Claude](fightcheck56b.md) | 6 / 6 | 5 / 5 | 6 / 6 | 6 / 3 | 7 / 7 |
| Recessed earth · [Gemini](fightcheck58a.md) / [Claude](fightcheck58b.md) | 6 / 6 | 5 / 5 | 5 / 6 | 6 / 2 | 7 / 7 |
| Ground cover · [Gemini](fightcheck60a.md) / [Claude](fightcheck60b.md) | 6 / 6 | 4 / 4 | 5 / 5 | 3 / 2 | 6 / 6 |
| Diving cast · [Gemini](fightcheck61a.md) / [Claude](fightcheck61b.md) | 6 / 6 | 5 / 4 | 5 / 6 | 4 / 3 | 6 / 6 |

The [first change](livefight54.log) gave allied strikes a thin timing edge. Enemy warnings retain danger hatching. The moving core and trailing envelope sample a changing density field along the line of sight. Fire borrows a light from the existing three-light pool at the highest detail. The [second change](livefight55.log) spreads ground damage over 0.27 seconds and varies the launch times of soil fragments. Nearby infantry sidestep a visible fallen mount. That offset affects only the rendered model. The [third change](livefight56.log) carries the loss of balance into the fall when a soldier goes down mid-step.

At 1.6 seconds, the infantry head height changed from [1.40 m](fallcheck55.log) to [0.74 m](fallcheck56.log). The fallen rider was at 0.25 m in both native replays. At all nine sample times the clock, pending strikes and three reported health values matched the original round 53 run. Both reviewers noticed the warm light and gave the marks 7. Neither rated grounding above 5. The mount intersects the crater rim, and Claude still mistook the second falling soldier for a rider. Both reviews are of nine stills and the stationary wizard does not exercise follow-camera motion.

The [first soil pass](livefight58/end.png) added a recessed floor and compressed the rim under a fallen mount. The [next pass](livefight60/end.png) moved five ground materials onto the same impact and footprint data. Stalks cleared the hole, but both reviewers scored persistent marks lower. The new [ash floor](livefight61/end.png) has more reflected light and displaced material under the flank.

At short range, the [incoming fireball](livefight60/windup.png) overlapped the target's head. A separate attack streak appeared around the time the spell landed. The [revised flight](livefight61/windup.png) accelerates into the same hit tick. Close follow uses a 44° field of view and raises the look point by up to 61 cm. The offset eases away during remote inspection. Both reviewers saw the incoming fire above the target. Persistent marks remained at 6 from both, and Claude still found the ash border repetitive. Neither considered the bodies convincingly grounded.

The original web run and [teardown check](livefight52exit.log) both logged a worker pool allocator error after the final frame, including when given three extra redraws to finish. The same message followed the ninth frame in rounds 53 through 56, 58 and 60 and 61. The native replays exited without that error. Software rendering and the browser’s dummy audio driver cannot establish framerate or the final game mix.

## Independent sequence checks

The numbers in each cell are Gemini and Claude. The closer camera exposed problems the full scenes missed.

| Movement run | Grounding | Hit response | Visible footfalls | Lasting marks |
| --- | --- | --- | --- | --- |
| Original scripted paths · [Gemini](timingA.md) / [Claude](timingB.md) | 4 / 4 | 3 / 5 | 3 / 3 | 2 / 2 |
| Cold ash · [Gemini](seq13A.md) / [Claude](seq13B.md) | 4 / 4 | 3 / 5 | 1 / 1 | 4 / 6 |
| Grass compression · [Gemini](seq14a.md) / [Claude](seq14b.md) | 4 / 4 | 3 / 5 | 4 / 1 | 5 / 5 |
| Game movement and mounted reaction · [Gemini](seq15a.md) / [Claude](seq15b.md) | 5 / 5 | 3 / 4 | 4 / 2 | 6 / 5 |
| Game movement with glowing debris · [Gemini](walkcheck21a.md) / [Claude](walkcheck21b.md) | 5 / 4 | 3 / 5 | 4 / 3 | 6 / 6 |
| Directional shadows and first reaction · [Gemini](walkcheck22a.md) / [Claude](walkcheck22b.md) | 5 / 6 | 3 / 4 | 4 / 3 | 5 / 6 |
| Recovery step, smoke and ground pressure · [Gemini](walkcheck23a.md) / [Claude](walkcheck23b.md) | 5 / 5 | 3 / 6 | 4 / 3 | 6 / 6 |
| Initial broken turf · [Gemini](walkcheck33a.md) / [Claude](walkcheck33b.md) | 5 / 6 | 3 / 4 | 4 / 3 | 3 / 4 |
| Paired hoofprints · [Gemini](walkcheck34a.md) / [Claude](walkcheck34b.md) | 5 / 5 | 4 / 6 | 3 / 4 | 5 / 5 |
| Connected earth rim · [Gemini](walkcheck35a.md) / [Claude](walkcheck35b.md) | 6 / 5 | 4 / 5 | 5 / 3 | 7 / 6 |
| GPU timing · [Gemini](walkcheck38a.md) / [Claude](walkcheck38b.md) | 5 / 4 | 4 / 5 | 4 / 1 | 6 / 6 |
| Projected contacts · [Gemini](walkcheck50a.md) / [Claude](walkcheck50b.md) | 6 / 6 | 5 / 5 | 4 / 3 | 6 / 6 |
| Deeper catch · [Gemini](walkcheck51a.md) / [Claude](walkcheck51b.md) | 6 / 4 | 5 / 5 | 4 / 3 | 6 / 5 |
| Less ash, sky fill · [Gemini](walkcheck52a.md) / [Claude](walkcheck52b.md) | 5 / 5 | 4 / 5 | 4 / 3 | 6 / 5 |

In an earlier round the reviewers disagreed about the prints. Gemini saw large ovals, while Claude saw none. The [capture log](walk50.log) confirms 103 active tracks at 8.04 seconds. Counting them does not tell us if players can see them. The [pixel comparison](pixels.log) found identical starting frames followed by widespread differences, so these runs cannot isolate the effect of the timing change.

In the earlier movement study both reviewers recognized the cast shadows and scuffs. Both still had trouble reading the physical response to the blast. The hits coincide with a turn and the next movement order. Overlap in the staged formation makes it difficult to see the moment when a hoof or boot touches the ground.

## Mounted fall

[Compare the falls](rider.html). The first three runs use a [fixture](rider38.gd) that applies lethal damage directly, with a fixed camera and stationary bystanders. There is no attack animation in this test. The scores reflect that missing cause, the short fall and the stiff final poses. For a separate nonlethal case the [pose probe](probe-37.log) measured a strong mounted reaction that was hard to spot in the crowded formation.

| Version | Weight | Impact readability | World realism |
| --- | --- | --- | --- |
| Initial separation · [Gemini](ridecheck36a.md) / [Claude](ridecheck36b.md) | 4 / 3 | 2 / 4 | 5 / 4 |
| Separate shadows and longer rest · [Gemini](ridecheck37a.md) / [Claude](ridecheck37b.md) | 4 / 4 | 2 / 3 | 5 / 5 |
| Earlier separation and flash · [Gemini](ridecheck38a.md) / [Claude](ridecheck38b.md) | 5 / 4 | 2 / 3 | 5 / 5 |
| Spell cast with golden burst · [Gemini](ridecheck41a.md) / [Claude](ridecheck41b.md) | 4 / 4 | 6 / 5 | 5 / 5 |
| Fire burst · [Gemini](ridecheck43a.md) / [Claude](ridecheck43b.md) | 4 / 3 | 6 / 5 | 5 / 3 |
| Lower bank and smaller fragments · [Gemini](ridecheck44a.md) / [Claude](ridecheck44b.md) | 4 / 4 | 6 / 6 | 5 / 4 |
| Level control · [Gemini](flatcheck59a.md) / [Claude](flatcheck59b.md) | 5 / 5 | 6 / 6 | 5 / 4 |
| Full effect · [Gemini](ridecheck60a.md) / [Claude](ridecheck60b.md) | 4 / 4 | 6 / 6 | 5 / 4 |

The [level control](flat.gd) removes the orange effect after damage, retaining the same fall. Compare [level ground](rider59/ending.png) with the [full effect](rider60/ending.png). These captures precede the change to flight timing and the final ash shader. The separate simulated encounter at 3.95 seconds measured a change in minimum skinned vertex height from [59.4 mm](measure56.log) to [7.6 mm](measure60.log) above the original plane. This checks one pose. It cannot establish contact over the whole body or on irregular terrain.


The [spell test](rider.gd) gives the wizard one skill rank and stages an injured mounted unit with 85 HP next to an infantry unit at full health. The [simulation](rider41.log) resolves the cast at 0.66 seconds. A nearby soldier survives at 25 HP. Both reviewers saw a clearer impact. The changed scene makes it impossible to attribute that difference to the artwork alone.

The two fire runs use the same fixture. [Round 43](rider43/t16.png) buried much of the action under debris. In [round 44](rider44/t16.png), the flames still obscure the horse. The [two-second view](rider44/ending.png) shows a smaller bank of soil, with some grass and geometry still intersecting the bodies. Gemini gave unchanged scores and Claude raised all three by one point.

## Heavy impacts and recovery

Infantry now drop the pelvis and fold the trailing knee on a major hit. A short delay based on each unit’s ID spreads the landings out. A rearing mount holds direction through the rear hoof plant. The visual response temporarily slows tracking of the next movement order. The simulation position and damage are unchanged. Very close ranks can still obscure the pose. The [first trial](walk51/char.png) removed residual green from the crater, but both reviewers saw a pale halo. The [revision](walk52/char.png) softens the ash, lifts deep shadows in command view and retains the broken rim.

The [summit](pass52/battle.png) replaces paving with gravel and exposed bedrock on steep slopes. The [first-person view](pass52/first.png) uses transmitted light through thin outer foliage. The geometry of the crowns remains a visible limitation.

## Hoof shadows and visible reactions

[First trial](pass49/battle.png) · [Revised summit](pass50/battle.png) · [Stream before](pass48/hero.png) · [Stream now](pass50/hero.png)

In the first trial both reviewers scored grounding 4/10. Dark patches overlapped around the hooves. In the revision the shadow keeps a soft edge at the hoof and fades across the body. A depth sample projects the contact onto grass and stone. On slopes the hero patch follows the gradient, and each boot uses its final pose and the stone height. The patch still approximates occlusion and can darken low geometry.

The follow camera moved from 11.5 to 10.35 metres and from 33° to 30.5°. The ford now has a wider wet band on low stones and short waves downstream. The exposed edges of the summit stones share the hillside normal at their base. The placement of the troops on the hill is scripted.

A loss of health now triggers a short fan of particles at the affected unit, with dust at its feet. The pool allows 0, 6, 12 or 16 active reactions by detail setting. The [movement log](walk50.log) records six active reactions at 0.08 seconds. The [closer sequence](sequence.html) separates this effect from the command UI. These captures cannot measure input response, frame pacing or real gameplay difficulty.

## Visible rock contact

A [native sweep](contact47.gd) samples the four hoof joints at 720 stationary placements. Each joint uses its own flat-ground clearance. A downward ray samples the top visible rock triangle, using a shared summit-local mesh. With the same lowered rocks, [397 of 2,880 samples](contact47.log) were more than 5 cm below the support surface with the new solver disabled. None exceeded that threshold with the solver enabled. The [earlier test](contact46.log) with taller rocks produced 423 and 4 respectively. These are joint positions, so the shape of the shoe, the swing phase and the perceived weight still require visual judgment. The [automated regression](../../test_motion.gd) samples a further 960 positions. No simulation heights changed.

The first canopy trial stretched [ivy across the wall](pass47/army.png). The wall mesh now marks its own fixed anchors so the crown deformation skips it. [Corrected view](pass48/army.png). The latest spell uses smaller flame lobes and closed soil fragments, and the airborne chips flatten into short radial scuffs as they settle.

## Movement audio across all three views

[Game integration check](contacts101.log) · [Scene setup](contacts101.gd) · [Stereo recording setup](march83.gd)

A soldier and a mounted unit each generated four stride events in first person, hero follow and command view. The command run used distant batches. A second trial inflicted a heavy hit during the march. Both units stopped emitting steps at peak compression and each produced three new contacts during recovery in all three views. Troop contacts use the closest visible source in each group, subject to timing and available playback channels. Battle sounds can reclaim the channels. The [initial recording](march48.wav) exposed a misdirected onset after wading. Shortening the splash alone failed at the [faster cadence](march52.wav). Selecting an idle channel for each new contact resolved that issue in both recorded runs.

| Headless stereo test | Peak | Right minus left, grass hoof | Right minus left, road hoof | Attenuation from 3 to 12 m |
| --- | --- | --- | --- | --- |
| [Normal](march83.wav) · [measurements](march83.txt) | −24.66 dBFS | +5.07 dB | −5.07 dB | 14.87 dB |
| [Faster](fast83.wav) · [measurements](fast83.txt) | −24.72 dBFS | +5.07 dB | −5.07 dB | 15.38 dB |

The [normal check](check83.py) and [fast check](fast83.py) measure the game audio bus with isolated cues. The captures omit other game sounds to allow separate level measurements. Neither visual reviewer heard the audio.

## What the physical tests establish

In a [controlled render](shadow22.log), [the earlier projection](shadow22/before.png) showed almost no long unit shadows. A [tighter projection](shadow22/tuned.png) restored them. The camera now uses a 112 m far plane in command mode and 192 m in both perspective views. A [wide render](lod23/orders.png) confirmed the [batched models](lod23.log) also cast shadows.

A [native replay](probe23.log) measured the head and root of each unit. At the 0.24 s sample, one infantry root had moved 0.35 m farther outward than in the [earlier replay](probe22.log). The renderer removes the temporary displacement before the next interpolation. Tests exercise recovery after turning, switching detail and returning to rest. These measurements establish motion in the rig. Both reviews still found it difficult to see in the frames.

## How to interpret the movement checks

The [nine-frame viewer](sequence.html) shows thirteen runs at matching simulation times. The camera is closer than the standard command camera and the HUD is hidden. The two scripted runs move troops directly through coordinates. Only those two isolate the grass change. The [latest run](walk.gd) uses the game’s movement, pathfinding and collision handling toward staged destinations. It also includes a mounted reaction to heavy damage. Different paths make its scores unsuitable for measuring the isolated effect of a single change.

The [original sequence](sequence10.log) had an active mark at eight seconds. Both reviewers thought the ground looked clean then. A later build separates ember light from the ash and retains cold char for up to 24 seconds. In the [latest capture](walk52.log), the camera samples through 10.08 seconds. Automated checks cover recovery beyond that. The 256 × 256 pressure field covers 48 metres around the camera, with no more than 156 simultaneous footprint effects on Ultra. A separate history retains up to 192 depressions for 11 seconds. Both grass distances and the ground use the same texture.

The first-person log confirms all three foreground assets loaded. The appearance of the models is still a concern. A single-scene summit preview logged a worker allocation error at shutdown. The latest [gameplay run](pass100.log) and [movement run](walk52.log) completed without that error.

## What changed in the game

- The [follow camera](../../game.gd) now starts at 11.5 metres with a 33° downward angle. The [motion test](../../test_motion.gd) checks the projected height and ground picking. The [summit](../../summit.gdshader) uses a smaller texture scale and tilted bedding planes. The shared rock mesh has deeper ledges with darker bases.
- The [spell](../../wizard.gd) now emits the fire effect and keeps the rally cue separate. Animated noise replaces the stripes on the [fireball](../../arcana_glow.gdshader). The first fire pass obscured the fall. The next pass reduces fragment size, lowers the earth bank and caps the central disturbance radius at 2.75 metres. The gameplay spell radius is unchanged. Round 45 includes the revised impact. The spell sequence separately shows its lead-in.

- The hero scale multiplier dropped from 1.43 to 1.10. Hero selection height follows the rendered model, and HUD badges sit closer to the head. Ordinary infantry and cavalry use compact health bars at command distance. Claude still saw overlap and found the hero small in the follow view.

- [Impacts](../../ejecta.gd) throw 54 clods and leave an irregular bank of earth made of 80 joined sections. The [mount](../../steed.gd) uses animated hoof positions for the paired tracks. Heavy hits briefly slow turning and displace the recovery step.
- The [fall](../../collapse.gd) preserves the interrupted pose, folds the legs and separates rider and horse. Each has a contact shadow. Visible fallen troops can remain for 5.5 seconds within the existing display budget.
- [Footprints](../../impacts.gd) now age in a shader. Eviction moves the last active slot into the gap. At 156 prints, median CPU time per update fell from [90.71 µs](print-before.log) to [1.53 µs](print-after38.log) in the [isolated test](printbench.gd).

- The [slope stance](../../champion.gd) uses both ankle positions, corrects pelvis height for the lower foot and rotates the soles toward the terrain. Jumping, prone, seated and mounted actors keep their own animation. The [stance checks](../../test_champion.gd) measure both ankles and the first pose after leaving the incline.
- The summit now varies the soil and rock boundary with the root cover, with narrower texture transitions between projection axes. The gameplay height function stays unchanged.

- Camera motion now damps small vertical changes. Hero follow is closer, and the command camera tilts more to show the fronts of buildings.
- Troops share a ground contact batch. The summit surface, mouse picking and contact patches follow the same folds. Close mounts adjust each lower leg independently after the stride animation. Distant batches keep body tilt.
- Impacts now include radial reactions, ballistic fragments, light and cooling residues. Nearby footfalls can leave impressions. Terrain shading handles the four newest scars and preserves the underlying surface.
- Field grass, banks, water reflections, distance haze, foliage visibility, castle finishes and construction stages changed. The scaffold scene uses partial roof framing, building material piles and less grass through the site.
- Footfalls alternate accents. The combat mix responds to distance and direction. The command path, order indicators, match result and victory artwork changed.

- The panorama includes overlapping forest ridges shared by the sky and reflections. Masonry has runoff stains, varied ivy and fewer repeating flags.
- Construction clears a wider patch for materials and adds trestles and sawdust. Nearby builders emit chips as the mallet swings. The [round 17 capture](pass17.log) logged an active emitter, although individual chips and the trestles are hard to distinguish. The worker now faces the wall through the construction routine and the camera samples a later stroke.
- Round 18 changes the slope thresholds for exposed bedrock and paving. [Capture log](pass18.log)

- The [round 19 scene](pass19.log) adds animated hoof shadows and measures distance over the slope for paving coordinates. The [round 20 scene](pass20.log) adds shelves and a layer of low mist between near geometry and the skyline.
- Bridge stones have recessed joints and individually beveled edges. Impact marks gain a dark core with brighter fissures, glowing fragments and longer smoke. The nine-frame run preceded the bridge edit. The eight-scene run includes both changes.

After round 21, the order status changed to “Marching” to match the “March” waypoint and button. The round 21 scores refer to the earlier wording. Rounds 22 and 23 show the updated panel. The [headless follow-up](labels21/orders.png) shows the corrected panel. All 195 checks across the King UI, squad and RTS suites passed again.

## Verification

Twelve native Godot headless suites passed 2,257 checks. Graphics had 637, forest 40, menu 426, stronghold 132, motion 256, King UI 59, arcana 29, RTS 106, squad 39, sound 73, map 175 and champion 285. Checks include the summit height bounds, fog visibility, independent leg adjustment and reset, command input and spatial panning. The edited scripts passed lint and the tracked diff passed whitespace checks.

A verbose graphics run identified 14 Ogg stream and playback objects still allocated at shutdown. The test now gives the audio driver time to process each cue and avoids replacing it with a fresh match intro in the same frame. Two subsequent graphics runs, one verbose, exited without the leak warning. The verbose run also logged glTF stride warnings. Gallery checks decoded 832 comparison images and thirteen match result images and stepped through 117 movement and 72 mounted fall frames, plus 72 frames of the simulated fight. The latest review copies matched the original captures byte for byte.

The [stereo capture](test.wav) runs for 13.93 seconds. The [measurements](audio_stats.txt) put the peak at −12.44 dBFS. When the camera bearing flips, the first sound favors the right channel by 5.06 dB and the second favors the left by 5.07 dB. The [measurement script](verify_audio.py) uses the observed cue windows in this specific recording. This verifies panning and headroom. It cannot establish how believable the mix sounds.

The [round 63 CPU run](bench63.log) averaged 2.94 ms for first person, 1.76 ms for hero follow and 5.09 ms for command. The state hashes match round 62. The triangle reduction only affects graphics work, which the headless CPU run omits.

Before the gravel change, two native headless Ultra runs measured CPU updates for first person, hero follow and overhead. The [first run](bench62.log) averaged 4.62, 3.58 and 7.30 ms. The [repeat](repeat62.log) averaged 4.77, 3.17 and 6.17 ms. Simulation hashes matched across those runs. The first-person hash differs from round 38, and load was uncontrolled. These runs were slower and do not establish the cost of any single change or GPU performance.

The following measurements predate the latest camera and fire changes. The [round 38 CPU benchmark](bench38.log) averaged 2.27, 1.61 and 3.34 ms per update for first person, hero and command. The [prior run](benchmark-37.log) averaged 3.97, 2.87 and 6.34 ms. Machine load varied. The footprint savings explain only a small fraction of the difference. Both runs produced the same simulation hashes. Native headless mode does not measure rendered FPS. The browser used software WebGL with a dummy audio driver and a separate Godot audio capture. The native runner printed a system certificate warning, and WebGL warned about unsupported sample playback.

The [capture scene](view.gd) stages positions, construction progress, a command and the end condition. It moves troops by script to expose the ground under a hit. A still cannot show the full gait, response time, flinch, sound or duration of an effect. The castle scene and the construction scene cover different buildings. The gallery uses the actual game renderer, with no paint-over.
