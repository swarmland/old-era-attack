## Mounted troops on slopes

[Compare all three cameras](incline.html) · [Intermediate review by Gemini](slopeAB232a.md) · [Claude](slopeAB232b.md) · [Stride review by Gemini](slopeAB235a.md) · [Claude](slopeAB235b.md)

The paired reviews use six matched scenes per build from nine available. All 16 troop locations are fixed for the first two shots. The march uses the same targets, speed and 18 walking steps in each trial. The models saw round 230 on side A for the first review and side B for the second and side A for the third. The broad reviews used eight staged shots per build. Reviewer variation on unchanged scenes limits interpretation of small score differences.

The [original placement test](hoof127230.log) found no gaps or penetrations over 5 cm in 6,000 stationary shoe samples. Round 232 moved shadow origins from the ankle to the centre of the animated shoe, varied idle headings and changed how riders lean into slopes. An earlier trial exceeded the rider lean limit and was discarded. Claude slightly preferred the new stance in two shots and Gemini judged the changes a tie. [Gemini](p232a.md) and [Claude](p232b.md) also reviewed the broader scenes.

Round 235 starts each horse in its resting stance, adjusts how the knee and hock flex during the loaded part of a trot and matches the distant leg cycle to the close skeleton. Hoof sounds and stamps use the touchdown beat. Scuffs on raised rock now follow the grade and release less pale dust.

[Gemini](p235a.md) and [Claude](p235b.md) assessed the eight wider shots. Both blind comparisons preferred the subtler dust during the hero march. Claude preferred the original stance in three stationary views. Gemini saw the hero overlapping a horse.

Round 236 reduces idle turning and leaves room for a visible hero in front of the horse. A [three-camera check](spacing236.log) kept all troop positions and target distances unchanged. The closest facing horses moved back by 39 and 44 cm visually in hero and command view. Clicking the original and shifted positions selected the same cavalry unit. This correction is bounded and does not prevent every possible overlap.

[Latest paired review by Gemini](slopeAB236a.md) · [Claude](slopeAB236b.md)

## Motion and sound in round 236

[Motion test log](final236/motion.log) · [Stride comparison](stride236.txt) · [Earlier route](approach232.log) · [Updated route](approach236.log) · [Infantry](climb235.log) · [Stereo recording](march235.wav) · [Levels](march235.txt) · [Verification](verified236.log)

In the 60 Hz route test, each frame measures the largest horizontal displacement among hoof centres within 5.5 cm of the surface. The median excludes frames without a near-ground hoof. Over the steady march it fell from 6.15 to 0.93 cm per frame. Seven of 48 frames had all four hooves above that threshold. During the turn the median fell from 9.01 to 5.72 cm, with a 9.66 cm peak. This is a proxy for sliding and includes the changing point of contact at toe-off. The horse no longer turns on spawn. Both beats fired within 1.2 cm of level ground in the separate 96-step rig test.

The 144 round 235 infantry samples across eight soldiers during the bank march used the lowest point on the skinned boots. Clearances ranged from 2.42 cm below to 4.48 cm above the terrain. This checks geometry but cannot establish perceived weight.

The game bus recorded 8.08 seconds of isolated cues. Channel balance changed by about 5.1 dB with source direction. Hooves lost 14.87 dB from 3 to 12 metres. Neither visual reviewer rated audio. Web captures ran muted in headless Chromium. Godot logged dummy sample-playback warnings and allocator messages at exit. Native tests ran with the headless driver.


The new joint fitting costs CPU time. In a [headless timing run](rigcost236.log) of the close mount alone, the median per pose was unchanged at 9 microseconds at rest. Walking on level ground rose from 9 to 20 microseconds and walking with terrain fitting from 83 to 96. Those timings exclude the rider and GPU. Distant troops use the formation shader.

## Latest comparison and limits

Both reviewers preferred the new hero view on the bank. On the crest Claude preferred the new spacing and Gemini tied the two. Both flagged that the grey horse now obscures more of the blue soldier behind it. This may be an overlap in projection. The stills do not resolve collision. Gemini preferred the revised marching scene for subtler dust. Claude tied that pair. Both tied the first-person comparisons and the overhead crest. Steep-slope posture and the appearance of unsupported heels remain unresolved.

All 3,064 checks passed in 18 native suites. The headless gallery test decoded 36 slope images and 16 broad comparison images and checked the slope gallery at widths of 390 and 1280 pixels.
