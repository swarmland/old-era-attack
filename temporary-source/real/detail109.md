## Building foundations

[First comparison](homes.html) · [Gemini](homecheck108a.md) · [Claude](homecheck108b.md) · [Second comparison](site.html) · [Gemini](sitecheck109a.md) · [Claude](sitecheck109b.md)

The first test reused the terrain normal map and darkened earth along foundations. A showed this change and B showed the original. Gemini saw a dark rectangle in the command view and lowered grounding from 6 to 4.5. Claude saw little difference. In the second test A was that first revision. B softened the soil edge, added two sleepers beneath the timber, lashed the lower ties and left a larger grass clearance around the site.

[Native readback](cpu109.log) · [WebGL readback](readback109.log) · [Initial test](initial109.log) · [Updated regression](final109/graphics.log)

The headless dummy renderer returned the original texture after an update. The CPU image and the WebGL texture both cleared the test points beside the lumber and trestle while retaining turf on the diagonal. Removing the plot restored the original centre pixel in WebGL. The native test now checks the mask before upload. The image tests remain important because grass outside a cleared cell can still overlap a building on screen.

## Rejected impact change

[Compare flashes](flash.html) · [Gemini](flashcheck107a.md) · [Claude](flashcheck107b.md) · [Trial encounter](cross.html?trial=107)

Both reviewers preferred the earlier command frame. Extending the hot core and widening the streaks raised Gemini's target clarity score from 3 to 4 while reducing realism from 5 to 4. Claude scored clarity 3 and realism 5 for both. The brighter version was removed. Time, health, assigned goals and effect counts matched the original simulation at all nine capture points.

## Verification for this build

[Evidence checks](verified109.log) · [Graphics](final109/graphics.log) · [Motion](final109/motion.log) · [RTS](final109/rts.log) · [Sound](final109/sound.log) · [Earlier review](through108.md)

The native test suite passed 2,545 checks across 15 suites, including 73 sound checks. Headless Chrome checked 864 image loads in the eight-scene gallery, 54 movement frames, 12 site images and six flash comparisons. Local script and shader logs were checked separately. Godot logged a macOS certificate warning. The WebGL runs reported unsupported sample playback, a pointer-lock warning and, on several runs, a worker allocator warning at shutdown after the captures. The sound tests cover playback logic and channel routing. The still-image reviewers could not rate the audio mix.
