## Cavalry spacing and footing

[Compare the same march and slopes from three cameras](inclineSpacing.html) · [Inspect the horse from six angles](saddlesSpacing.html)

The formation test spawns 16 units at identical simulation positions, moves the summit, then uses the game's walking routine for 0.72 seconds. The grid in the simulation remains fixed at spawn. Each pair shows the same scenario. Squad spacing, heading, animation and shadows in the rendered image can differ. Both reviewers independently saw the crest and march pairs for all three cameras. Bank frames are included as extra evidence. The close-ups use a single rider. Small differences in reviewer scores need caution, especially on unchanged images.

| Round | Focus | A / B formation | Paired review | Eight gameplay scenes |
|---|---|---|---|---|
| 296 | Rest spacing and heading | 295 / 296 | [Gemini](gradeAB296a.md) · [Claude](gradeAB296b.md) | [Gemini](p296a.md) · [Claude](p296b.md) |
| 297 | Lower saddle, articulated legs and dust | 297 / 295 | [Gemini](gradeAB297a.md) · [Claude](gradeAB297b.md) | [Gemini](p297a.md) · [Claude](p297b.md) |
| 298 | Moving files and clearance beside visible heroes | 295 / 298 | [Gemini](gradeAB298a.md) · [Claude](gradeAB298b.md) | [Gemini](p298a.md) · [Claude](p298b.md) |
| 299 | Reduced lateral drift, shoe orientation and foot shadows | 299 / 295 | [Gemini](gradeAB299a.md) · [Claude](gradeAB299b.md) | [Gemini](p299a.md) · [Claude](p299b.md) |
| 300 | Less knee flexion and closer contact shadows | 295 / 300 | [Gemini](gradeAB300a.md) · [Claude](gradeAB300b.md) | [Gemini](p300a.md) · [Claude](p300b.md) |

Single rider trial 297 with A = 296 and B = 297. [Gemini](hoofAB297a.md) · [Claude](hoofAB297b.md)

Single rider trial 299 with A = 299 and B = 296. [Gemini](hoofAB299a.md) · [Claude](hoofAB299b.md)

Single rider trial 300 with A = 296 and B = 300. [Gemini](hoofAB300a.md) · [Claude](hoofAB300b.md)

Both reviewers preferred 296 in the resting hero and command views. Neither saw gains during the march. Gemini preferred 297 at rest while Claude favored the baseline for hero and overhead. Gemini liked the 297 hoof finish. Claude saw a slight improvement on descent. In 298 both reviewers found the hero easier to distinguish in the moving column. Claude flagged a possible first-person overlap between two horses, while Gemini saw only a tail touching another silhouette. Trial 299 reduces side movement within the files.

Claude favored 299 in the hero view at rest and on the march. In the single-horse test it preferred 296 on the cross-slope. Gemini favored 296 in five of the six rider poses, noting cramped joints and pale bands above the hooves. Trial 300 returns to milder leg flexion and less dust, while keeping the animated shoe alignment.

In the 300 formation pairs Claude favored the new hero visibility during the march, with a first-person regression. Another horse is visible through the chestnut horse’s legs in that camera. Claude preferred 300 on the climb, front and rear close-ups but preferred the reference on the cross-slope.

Gemini preferred 300 over 295 in five of the six formation pairs, rating the hero march 7 for weight and 7 for realism compared with 3 and 4 originally. Claude tied that pair on both metrics and found the hero more legible. Both reviewers favored the original first-person march. The chestnut horse and the foot soldier overlap in projection. Both favored the original cross-slope close-up, where the shadows were less distracting. Gemini also preferred the original climb and descent. The broad gameplay review still scores weight at 4.5 and 5.

The next test should isolate pressure from other moving horses versus clearance for nearby heroes, reduce the slope-dependent penumbra, and test the stiff marching shield pose. Keep the crest, crossing and first-person march in the test set.

## Movement and sound

[Motion tests](final300/motion.log) · [Footfall events](hillstride300.log) · [Hero clearance](horseclear300.log) · [Baseline shoe measurements](toes298.log) · [Infantry boot measurements](ridgegap300.log) · [Stereo recording](march300.wav) · [Levels](audio300.log) · [Verification](verified300.log)

- In the hero march, the minimum distance from the hero centre to a 1.44 m centreline segment under each horse increased from 0.54 m to 0.83 m. This compares the same 144 poses with and without the new translation. It measures centreline clearance. It cannot rule out every mesh intersection. The 51 cm limit covers the combined cosmetic saddle offset, and interpolation lag during movement can add to it.
- All three camera roles registered both footsteps and hoofbeats on the march, with zero events during rise, rest and expiry. The counts matched 295. A test initially expected an open path while another horse was two metres ahead. It now asserts both the following distance and the return to normal on an open path.
- Each of three horse stances was sampled at 240 orientations and positions, 960 hooves per stance. The most extreme sole gaps were about 40 mm below and 30 mm above the surface. On samples away from high rock fragments, median vertical spread of the shoe edges relative to ground decreased from 11.4–11.7 mm to 9.8–10.0 mm. These geometric tests do not establish how natural the animation looks.
- Across 144 infantry samples on the march the average absolute boot gap changed from 3.77 mm to 4.41 mm. The largest penetration fell from 31.6 mm to 23.0 mm. Both sets stayed within 5 cm.
- The native 7.99-second stereo recording had about 5.1 dB of directional channel difference and 14.37 dB attenuation from 3 to 12 metres. Perceived spatial quality remains unscored.
- All tests and captures were headless. The web renderer used compatibility mode and dummy audio. Native logs contain the macOS certificate warning. Some web captures log pointer-lock denial or allocator cleanup warnings on exit. No GPU frame-rate claim is made.

The [local spacing benchmark](rankPerf299.log) measured the lookup and neighbour calculations only. With two summits, 1,024 trees and 16 moving units the median was 0.148 ms. At 256 units it was 0.873 ms. These exclude rendering, animation and the other gameplay systems.
