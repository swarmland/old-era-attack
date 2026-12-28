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

The native test skins the boot and hoof vertices on the GPU model using the bone transforms and vertex weights on the CPU. It checks clearance against the continuous profile plus the topmost fragment. The sweep uses 40 heading and position pairs at six radii on one hill, two feet each for the soldier and archer and four for the horse. These are static placements. A moving leg and the rendered tessellation can give different results. A point within 5 cm of the surface can still look wrong.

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

