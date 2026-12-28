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

[Earlier eight-scene review by Gemini](p125a.md) · [Claude](p125b.md)

## Ground contact and cost

- The [height comparison](height125.log) checked 58,081 samples on a 10 cm grid. The maximum difference between shader and gameplay height formulas was 0.162 mm. Triangle interpolation and visible contact remain separate issues.
- The [motion suite](final127/motion.log) checked 2,880 hoof contacts. Over 15 grades, rider head pitch stayed under 8 degrees and roll under 9 degrees. The pelvis stayed within 0.001 mm of its seat. Two ledge cases that failed during development now have regression tests.
- In the [6,000](hoof127.log) and [10,000](additional127.log) placement surveys, the worst gaps ranged from 4.91 cm below the surface to 3.33 cm above it. The 5 cm tolerance catches large errors. Smaller gaps can still look wrong.
- Resting horses reuse the foothold solution until their stance or terrain changes. In 1,743 stationary calls the median fell from 115 to 1 microsecond and the 95th percentile from 191 to 2. All 36 sampled transforms matched between the [uncached](cold127.log) and [cached](warm127.log) runs. This benchmark measures only the placement step.

## Verification for this build

[Graphics](final127/graphics.log) · [Motion](final127/motion.log) · [Sound](final127/sound.log) · [Headless summit capture](grade127.log) · [Eight scenes](pass127.log)

Native Godot ran 17 suites including 73 sound checks. The native logs include the macOS certificate warning. Headless WebGL ran with dummy audio. Sample playback and pointer lock warnings limit what can be inferred from these captures. Still images cannot establish frame pacing, motion or sound quality.
