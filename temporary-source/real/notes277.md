## Woodland checks

[Drag across the same six views](wood.html) to see the difference at eye level, behind the hero and from above. The retained canopy is 274. It shortens long leaf sprays, opens gaps between adjacent leaves and varies the lighting within each cluster. Bark follows the grain of each limb while the trunk keeps one continuous projection. The tests cover the wood and leaf data handed to the renderer. The comparison uses the same staged scenes, with some variation in wind, flags and lighting.

| Trial | Independent comparisons with 269 | Decision |
|---|---|---|
| 270 | [Gemini](slopeAB270a.md) · [Claude](slopeAB270b.md) | Kept the simpler stance. Removing lateral shifts improved one crest view for Gemini. Claude tied the six contact scores. |
| 271 | Native geometry test | Rejected before review. Some of the bent shoots stretched beyond the permitted aspect ratio. |
| 272 | [Gemini](woodAB272a.md) · [Claude](woodAB272b.md) | Fuller crowns helped at a distance. Close foliage stretched into streaks. |
| 273 | [Gemini](woodAB273a.md) · [Claude](woodAB273b.md) | Both preferred 269 overall. The bark changed direction halfway up the trunk. |
| 274 | [Gemini](woodAB274a.md) · [Claude](woodAB274b.md) | Gemini preferred the new trees in six views and Claude in five with a tie over the road. Close woods scored 6 and 6.5. Bare twigs and repeated root shapes remain visible. |
| 275 | [Gemini](woodAB275a.md) · [Claude](woodAB275b.md) | Gemini preferred this to 269. Claude preferred the original in four views. The raised branches merged into solid masses from above. |

The [mesh measurements](twigs277.log) show 2,592 triangles per tree or maple and 3,456 per coppice or copper mesh, unchanged from the previous leaf layout. The shader adds vertex and lighting calculations. These counts alone cannot establish frame rate. Broad reviews also covered [274 in Gemini](p274a.md), [274 in Claude](p274b.md), [275 in Gemini](p275a.md) and [275 in Claude](p275b.md).

## Paving and contact

[Compare the bridge approach and courtyard](paving.html) · [Gemini](slabAB277a.md) · [Claude](slabAB277b.md)

In 277 the shader uses broader patterns of damp stone, with shallower soil-filled joints and less variation across individual stone faces. The sun catches worn surfaces. Gemini preferred 277 in all six comparisons with the original material. Claude preferred it in five and tied the overhead road. The courtyard still needs better wear and dirt where stone meets masonry. The hero courtyard scored 6 from Gemini and 6.5 from Claude.

Both reviewers preferred the first paving revision in all five visible pairs. The sixth pair revealed a blocked hero camera. [Gemini](slabAB276a.md) and [Claude](slabAB276b.md) flagged the obstruction independently. The [earlier camera](slabs276/herowood.png) looked at the wall. The [new camera](slabs277/herowood.png) looks over it. Both sides of trial 277 use this change. [Overall Gemini review of 276](p276a.md) · [Overall Claude review of 276](p276b.md).

[Compare the camera alone](curtain.html). The [approach sweep](wallsweep277.log) kept the target inside the frame in 2,532 samples across both castles and three zoom levels. After settling, the maximum pitch step was 0.38 degrees at 60 Hz. This is a geometric test. It does not measure rendering speed.

The hero camera checks the two permanent cross walls near each castle and eases higher to clear their inner edges. The [map tests](final277/map.log) exercise both teams and the return to level terrain. Temporary walls and other buildings remain separate cases.

## Motion and audio verification

The [three-role probe](hillstride277.log) measured zero step events during summit rise, rest and collapse. The scripted march triggered 15 left and 16 or 17 right contacts per role. Mean absolute infantry sole separation fell from 4.26 to 3.77 mm. The worst upward gap rose from 18.70 to 27.95 mm and the deepest penetration fell from 34.51 to 31.62 mm. The [sole probe](ridgegap277.log) measures infantry in a scripted first-person march. It does not establish hoof placement or contact in every pose.

The [headless stereo recording](march277.wav) and [measurements](audio277.log) cover footsteps, hooves, wading and distance. Channel separation was about 5.1 dB in the expected direction. Hooves lost 14.37 dB between 3 and 12 metres. This checks the sound bank separately from the visual scenes. Neither reviewer scored sound from stills.

All 3,103 checks passed across 18 headless suites. The comparison pages also passed headless browser checks at widths of 390 and 1,280 pixels.

The [gameplay captures](pass277.log) used headless Godot WebGL with software rendering and dummy audio. The web driver warns about unsupported samples. Some comparison runs warn of remaining worker pages at shutdown after all images are saved. Native macOS runs also logged the existing certificate warning. See [graphics checks](final277/graphics.log) and [verification](verified277.log).
