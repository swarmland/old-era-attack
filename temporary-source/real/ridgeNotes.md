## What changed on the ridge

[Compare all ten trials](inclineRidge.html) with round 301. In hero follow, the camera now checks how steeply the terrain rises both near the hero and four metres uphill. It shifts the aim point and pulls back to fit the nearest boots and the highest rider. Idle horses pitch less on steep slopes. A planted foot can lift slightly out of the ground, and the legs, shoulders and mount now use the same contact delay for a hit. Close armor reflects more sky and tunic color. Rock seams and grass clumps vary across the slope.

The fixed formation is deliberately dense. At four terrain offsets the original camera fit 54 of 64 head and foot marker sets vertically. The new one fits 64 at [12 frames](arrival316.log) and [after settling](projection316.log). Each comparison projects the same posed skeletons through the different lenses. The test cannot detect occlusion. In round 315 the lowest marker cleared the edge but the rendered boot was clipped. Round 316 reserves an extra 2% of screen height in the [regression test](final316/motion.log) and softens overlapping boot shadows on the rock.

The paired reviews cover six screenshots per build, with all three views at rest and marching. The second slope is included in the gallery for inspection. The earlier prompt for 307–309 described the camera and terrain as fixed too broadly. The simulation positions matched, but lenses and materials could differ. Starting at 310 the prompt explicitly allows those changes. Gemini's round 307 response was cut short. The eight-scene reviews are separate and determine the scores above.

| Trial | A / B | Summit checks | Eight scenes |
|---|---|---|---|
| 307 | 301 / 307 | [Gemini](gradeAB307a.md) · [Claude](gradeAB307b.md) | — |
| 308 | 308 / 301 | [Gemini](gradeAB308a.md) · [Claude](gradeAB308b.md) | — |
| 309 | 301 / 309 | [Gemini](gradeAB309a.md) · [Claude](gradeAB309b.md) | [Gemini](p309a.md) · [Claude](p309b.md) |
| 310 | 310 / 301 | [Gemini](gradeAB310a.md) · [Claude](gradeAB310b.md) | [Gemini](p310a.md) · [Claude](p310b.md) |
| 311 | 301 / 311 | [Gemini](gradeAB311a.md) · [Claude](gradeAB311b.md) | [Gemini](p311a.md) · [Claude](p311b.md) |
| 312 | 312 / 301 | [Gemini](gradeAB312a.md) · [Claude](gradeAB312b.md) | [Gemini](p312a.md) · [Claude](p312b.md) |
| 313 | 301 / 313 | [Gemini](gradeAB313a.md) · [Claude](gradeAB313b.md) | [Gemini](p313a.md) · [Claude](p313b.md) |
| 314 | 314 / 301 | [Gemini](gradeAB314a.md) · [Claude](gradeAB314b.md) | [Gemini](p314a.md) · [Claude](p314b.md) |
| 315 | 301 / 315 | [Gemini](gradeAB315a.md) · [Claude](gradeAB315b.md) | [Gemini](p315a.md) · [Claude](p315b.md) |
| 316 | 316 / 301 | [Gemini](gradeAB316a.md) · [Claude](gradeAB316b.md) | [Gemini](p316a.md) · [Claude](p316b.md) |

## Movement and sound

The [144 boot samples](ridgegap316.log) span 18 marching frames. Mean absolute sole error was 4.34 mm, ranging from 18.89 mm below to 27.90 mm above the surface. A deeper stance in [314](ridgegap314.log) reduced the maximum visible gap but roughly doubled the mean error. [Stride events](hillstride316.log) occur on the march in all three camera modes and stop at rest, while the hill rises and when it disappears.

The [8-second stereo test](march316.wav) includes boots, hooves, road and water. The [measurement](audio316.log) shows about 5.1 dB left/right separation and 15.84 dB attenuation from 3 to 12 metres. These checks verify direction and distance behavior. The still-image reviews cannot rate sound, control latency, camera smoothness or animation timing.

[Verification log](verified316.log) · [Camera tests](final316/map.log) · [Sound tests](final316/sound.log) · [Rider spacing](horseclear316.log). All runs were headless. Local Chrome captured software WebGL frames. Audio was measured separately in native Godot because the browser capture driver warned about unsupported sample playback. Native runs also logged a macOS noErr diagnostic.

## Which framing worked?

In round 316, A was the current build and B was round 301. Gemini preferred A on the hero crest, giving it 6 for weight and 7 for realism versus 5 and 6. Claude preferred B, giving A 6 and 6.5 versus 6.5 and 7. Both tied the other five pairs. We retained A to keep the foreground feet visible. Both called out weak overhead separation. The camera change alone did little for the first-person or command views.

The [incline capture log](incline316.log) records a worker pool allocator error on browser shutdown after the ninth screenshot. The suite checks the frame sequence, exact files supplied for review, and image decoding separately.
