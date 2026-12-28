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

The [mesh measurements](twigs276.log) show 2,592 triangles per tree or maple and 3,456 per coppice or copper mesh, unchanged from the previous leaf layout. The shader adds vertex and lighting calculations. These counts alone cannot establish frame rate. Broad reviews also covered [274 in Gemini](p274a.md), [274 in Claude](p274b.md), [275 in Gemini](p275a.md) and [275 in Claude](p275b.md).

## Paving and contact

[Compare the bridge approach and courtyard](paving.html) · [Gemini](slabAB276a.md) · [Claude](slabAB276b.md)

## Motion and audio verification

The [three-role probe](hillstride276.log) measured zero step events during summit rise, rest and collapse. The scripted march triggered 15 left and 16 or 17 right contacts per role. The [sole probe](ridgegap276.log) measures infantry in a scripted first-person march. It does not establish hoof placement or contact in every pose.

The [headless stereo recording](march276.wav) and [measurements](audio276.log) cover footsteps, hooves, wading and distance. Channel separation was about 5.1 dB in the expected direction. Hooves lost 14.37 dB between 3 and 12 metres. This checks the sound bank separately from the visual scenes. Neither reviewer scored sound from stills.

The [gameplay captures](pass276.log) used headless Godot WebGL with software rendering and dummy audio. The web driver warns about unsupported samples. Some comparison runs warn of remaining worker pages at shutdown after all images are saved. Native macOS runs also logged the existing certificate warning. See [graphics checks](final276/graphics.log) and [verification](verified276.log).
