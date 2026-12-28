## Summit and movement

[Compare all nine slope views](footing.html) · [Verification](verified258.log) · [Graphics](final258/graphics.log) · [Motion](final258/motion.log) · [Sound](final258/sound.log) · [Stereo recording](march256.wav) · [Measured levels](march256.txt)

The 1152 × 720 headless WebGL shots show the same 16 troops on a crest, on a bank and 0.72 seconds into a scripted march. Each A/B review uses six of the nine pairs, including the crest from all three cameras. All the comparisons below use 243 as the original. Animation, lighting, foliage and camera elevation can vary. The grid placement is staged. Stills do not test continuity or audio.

- **244** · [Gemini](slopeAB244a.md) · [Claude](slopeAB244b.md) · B is 244. Broadened the crest, kept the radius and height fixed, and redistributed the falloff. Camera, simulation, support probes and shader use the same profile. Added separate shading beneath the chest and haunches. Claude saw mostly ties. Gemini flagged the infantry silhouette in the first-person march.
- **250** · [Gemini](slopeAB250a.md) · [Claude](slopeAB250b.md) · B is 250. More distinct strata, gravel, ledge shadows and uphill posture. Both liked the exposed rock along the bank and preferred the original overhead scene. The wider turns produced more slide and were dropped.
- **254** · [Gemini](slopeAB254a.md) · [Claude](slopeAB254b.md) · A is 254. Softened slab contrast at distance, shifted more of the resting incline into the legs, planted the loaded diagonal on turns and moved the walking pelvis and both ankle targets together. Both reviewers flagged a gap at the skyline.
- **256** · [Gemini](slopeAB256a.md) · [Claude](slopeAB256b.md) · B is 256. Sampled the rotated toe when testing tread against the ground. The stance cache now tracks both toe joints.

- **257** · [Gemini](slopeAB257a.md) · [Claude](slopeAB257b.md) · A is 257. Faded fracture bands at a distance, increased sky fill on upward-facing armor and deepened broad command-view contact shadows. The motion and sound code is unchanged from 256.

[Direct command comparison by Gemini](commandAB257a.md) · [Direct command comparison by Claude](commandAB257b.md)

For the three additional command comparisons A is 256 and B is 257. Claude preferred the revised bank and march but flagged heavy dark halos under horses.

- **258** · [Gemini](slopeAB258a.md) · [Claude](slopeAB258b.md) · B is 258. Narrowed the command shadow to fit the body, preserving shading beneath the individual boots and hooves. Softened the fracture line on the near slope. Movement code, routes and sounds remain identical to round 256.

### Headless movement checks

[Seven routes](traverses256.txt) · [Original boot samples](traverse243.log) · [Final boot samples](traverse256.log) · [Route script](traverse.gd) · [Original hooves](stance243.log) · [Final hooves](stance256.log) · [Stationary test](stance.gd)

The mean absolute distance between the lowest animated boot vertex and the supporting surface decreased from 1.26 cm to 0.45 cm across 1,008 samples per build. Samples outside ±3 cm fell from 54 to 6. The final range was −3.43 cm to +3.38 cm. One first step in the original march changed from −2.42 to −3.11 cm. Trial 255 addressed that individual step while increasing average error on starts, so it was discarded. Stationary tests sampled 1,500 seeded positions and orientations. None of the 6,000 loaded hooves missed support by more than 3.71 cm in the final build.

[Turn comparison](turn256.txt) · [Original route](pivot243.log) · [Final route](pivot256.log) · [Route script](pivot.gd)

The turn test takes the maximum horizontal movement of a hoof centre within 5.5 cm of the terrain per frame. Medians exclude frames with no near-ground shoe. The measure includes touchdown and toe-off. It is a proxy for sliding.

| Rate | Original median → updated | Original peak → updated |
|---|---|---|
| 30 Hz | 7.83 → 6.72 cm | 19.13 → 18.58 cm |
| 60 Hz | 5.72 → 3.83 cm | 9.66 → 8.87 cm |
| 120 Hz | 3.00 → 2.06 cm | 5.52 → 4.50 cm |

During the 60 Hz turn, frames with all shoes above the threshold increased from two to three. Straight-line median movement at 60 Hz rose from 0.93 to 0.97 cm. The 120 Hz turn's lowest hoof centre reached 0.99 cm below the surface against 0.74 cm originally. These test rates are scripted simulation steps. They do not measure device frame rate. The WebGL runs log dummy audio warnings and an allocator error at exit after capture.

The separate 8.08 second stereo recording uses the game audio mixer, with footsteps on grass, hooves on grass, hooves on road, wading and then more distant hooves. Switching sides changed the channel difference from +5.07 to −5.07 dB. Moving from 3 to 12 m reduced the louder channel by 14.87 dB. The headless motion tests also compare both hoofbeat cues to the animated shoe. These checks leave perceived audio quality unscored.

### Command detail in 258

[Gemini](commandAB258a.md) · [Claude](commandAB258b.md)

For this separate comparison, A is 258 and B is 257. Both preferred A in all three scenes. Gemini rated its photographic plausibility 8 in each, grounding 7–8 and troop distinction 6–7. Claude gave overall scene ratings of 7 at the crest and 6 on the bank and march. The lighter shadow leaves more separation between closely spaced riders. The direct comparison focuses on the local edit. The ten objective ratings above are from the broader eight-scene review.

### First-person crest

[Full first-person frame](incline258/firstmarch.png) · [Enlarged boot detail](crest258.png)

In the 243 versus 258 review, Claude preferred the newer first-person march and Gemini preferred the original, flagging the newer soldier as airborne. The enlarged crop shows a very narrow patch of contact near the toe, with sky under the heel and the opposite foot. The lowest point of the skinned boot can meet the surface while the stance still looks unconvincing. The numerical improvement does not resolve that visual disagreement.
