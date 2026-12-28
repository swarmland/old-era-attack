## Water in all three views

[Compare the nine views](brook.html) · [Verification](verified242.log) · [Pool geometry](poolinfo236.log) · [Mesh cost](waterbench241.log) · [Graphics](final242/graphics.log) · [Motion](final242/motion.log) · [Sound](final242/sound.log)

The headless WebGL runs use the game renderer at 1152 × 720. They stage the same three cameras at the bend, ford and spring. Camera transforms are checked against round 236. Wave phase, foliage, lighting and animation can vary. Each pair of reviewers saw the same six matched views per trial. The gallery includes all nine. Scores describe still frames. They leave motion and sound ungraded.

- **238** · [Gemini](brookAB238a.md) · [Claude](brookAB238b.md) · A is 236. Matched the rotated spring surface and the reflection rays in world coordinates. Added refracted gravel, more sky and broken bank foam. A shader compile failure in 237 was excluded. Gemini preferred 238 in six pairs and Claude in five with one tie. The missing reeds and repetitive rings needed correction.
- **239** · [Gemini](fordAB239a.md) · [Claude](fordAB239b.md) · A is 239. Restored the aquatic vegetation by separating it from land scatter. Added foam fitted to each stone where it cuts through the water. Gemini preferred 239 in six pairs. Claude preferred it in four, favouring the old depth at the first-person and hero bends.
- **240** · [Gemini](fordAB240a.md) · [Claude](fordAB240b.md) · B is 240. Stopped forest litter entering the channel, dampened the bank and added wind ripples and intermittent pulses to the springs. Both preferred 240 in all six pairs. Both scored the first-person spring 7 against 4. The highlights and ford foam still repeated.
- **241** · [Gemini](fordAB241a.md) · [Claude](fordAB241b.md) · A is 241. Replaced the painted highlight contribution with view-dependent sky light. Filtered small waves and faded reflections skimming the water plane.
- **242** · [Gemini](fordAB242a.md) · [Claude](fordAB242b.md) · B is 242. The spring boulders have a porous damp band with a narrower reflective film. Faces exposed to fast water collect more froth than sheltered gaps.

The ford ribbon uses one indexed surface with 2,760 triangles across both crossings, no shadow casting, a 76 m visibility limit and the existing detail switch. The river and springs reuse the shingle texture. No new fullscreen pass was added. GPU frame time on a player's hardware remains unmeasured. The web runs log dummy audio playback warnings and a worker pool allocator error at shutdown after capture.
