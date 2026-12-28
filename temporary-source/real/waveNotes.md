## Water in three camera modes

[Drag to compare](wave.html) · [Hero view](wave.html?view=hero) · [Command view](wave.html?view=army) · [Previous scores](through328.md)

Kept 334. In the blind water pairs, Gemini chose the revision five times, the original once and tied three. Claude chose the revision six times, the original once and tied two. Both favored the first-person spring and the hero ford. Gemini preferred the original hero bend because of bands in the current. Claude preferred the original command ford for depth. Neither saw a decisive gain in the overhead spring. The wider terrain and water scores remain at 6 each.

The paired checks cover the bend, ford and spring at three fixed camera transforms per location. Each reviewer received 18 images labeled A and B per comparison in an isolated folder. The A/B key below identifies the newer version. Water and vegetation animation phase can differ between captures. The eight-scene scores above include other terrain, the ridge and the bridge approach. They are a separate judgment from the water pairs.

| Build | Change | Water pairs | Eight scenes |
|---|---|---|---|
| 330, B | Calmer sheltered water, closer reflection samples, revised foam and wet rock shading | [Gemini](waveAB330a.md) · [Claude](waveAB330b.md) | [Gemini](p330a.md) · [Claude](p330b.md) |
| 331, A | Lower lily pads with curled margins and radial veins, lighting for reeds, damp stains and moss | [Gemini](waveAB331a.md) · [Claude](waveAB331b.md) | [Gemini](p331a.md) · [Claude](p331b.md) |
| 332, B | Less cyan, moving foam streaks in the channel, irregular spring rim and sedges | [Gemini](waveAB332a.md) · [Claude](waveAB332b.md) | [Gemini](p332a.md) · [Claude](p332b.md) |
| 333, A | Wet spring gravel, less compressed rim, softened distant reflections and capillary ripples | [Gemini](waveAB333a.md) · [Claude](waveAB333b.md) | [Gemini](p333a.md) · [Claude](p333b.md) |
| 334, B | Brighter river plants, reduced wet-stone highlights and more visible movement down the center | [Gemini](waveAB334a.md) · [Claude](waveAB334b.md) | [Gemini](p334a.md) · [Claude](p334b.md) |

The five trials used 328 as their baseline. [Compare 332 and 333 directly](wave.html?trial=shore) with the [Gemini](shoreAB333a.md) and [Claude](shoreAB333b.md) assessments. A is 332 and B is 333 in this extra check. Both favored the added gravel in the close spring views. Against the original, both gave mixed feedback on 333 and called out the darker river banks. Version 334 separates the lighting of river plants from that of spring plants and softens the bright triangular facets on wet rock.

The two white triangles on the leading edges of ford stones are reduced in 334. In the same [hero view](brook334/heroford.png), two fixed rectangles contained 24 and 31 pixels above 0.85 display luminance in 333 and zero each in 334. [Pixel measurements](fordClip.log) · [Sampling code](fordClip.gd).

## Timing and sound

- [Native graphics tests](final334/graphics.log) cover shared surface maps, aquatic shading, pad geometry, a single spring draw, culling and quality changes. The spring adds 85 low stones to its existing near-view mesh. It adds 1,530 triangles per visible detailed spring for the stones. No frame rate claim follows from these tests.
- [Motion](final334/motion.log) sampled 2,880 hoof positions. The deepest penetration was 4.02 cm. [March events](hillstride334.log) matched the previous build, with no steps during rise, rest or expiry. [More sole measurements](ridgegap334.log).
- [Headless stereo recording](march334.wav) measured 5.07–5.10 dB of channel separation with direction reversing by side. Wading was 5.07 dB louder on the left. Distant hooves dropped 14.37 dB from 3 to 12 m. These measurements supply no subjective rating.
- [Water capture](brook334.log) · [Eight scenes](pass334.log) · [Shader diagnostic](brookProbe332/firstbend.png). The diagnostic encodes reflected screen coordinates in red and green and hit strength in blue. On the bend, the light patch near (809,373) samples the boulder around (867,118). Screen-space reflections depend on what the camera can see.
- Headless WebGL uses dummy audio. Browser pointer-lock and readback diagnostics appeared during captures. Some runs logged an allocator message after their final frame. Native tests logged the system certificate diagnostic.

## Graphics settings

[Potato](brookQuality334/quality0.png) · [Balanced](brookQuality334/quality1.png) · [High](brookQuality334/quality2.png) · [Ultra](brookQuality334/quality3.png) · [Switching log](brookQuality334.log)

The separate quality-switch run used 334. The lowest setting bypassed daylight. The other settings capped the reflection search at 9, 17 and 26 steps. These are upper bounds. The search exits early on a hit, at the viewport edge or when a ray is out of range.
