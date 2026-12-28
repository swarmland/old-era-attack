## Stone, grass and contact

[Compare all three cameras](rock.html) · [First person](rock.html?view=first) · [Command](rock.html?view=army) · [Earlier scores](through324.md)

For 328, Gemini preferred the revised terrain in six pairs and Claude in five with one tie. Claude found photographic plausibility unchanged in both first-person and both hero images. Both pointed to the hard perimeter. Match ending reached 8 from both in this sample.

Each reviewer saw six pairs, covering two positions on the slope in three camera modes. They also saw eight staged scenes in an independent, unpaired assessment. March is a separate control. The march ran for 0.72 simulated seconds at the same positions in each run.

| Trial | What changed | Paired inspection | Eight scenes |
|---|---|---|---|
| 325, B | Baked contact shade around stone edges and fracture lines. Gemini preferred the original overhead, Claude preferred the revision. | [Gemini](rockAB325a.md) · [Claude](rockAB325b.md) | [Gemini](p325a.md) · [Claude](p325b.md) |
| 326, A | Softer crevices and shared road coordinates. A graphics test found an unbound turf normal map. Superseded. | [Gemini](rockAB326a.md) · [Claude](rockAB326b.md) | [Gemini](p326a.md) · [Claude](p326b.md) |
| 328, B | Restored the turf normals, limited cracks to exposed stone and applied the measured heights to grass and contact shadows. | [Gemini](rockAB328a.md) · [Claude](rockAB328b.md) | [Gemini](p328a.md) · [Claude](p328b.md) |
| 329, A | Recessed softer material around the base and blended grass using height. | [Gemini](rockAB329a.md) · [Claude](rockAB329b.md) | [Gemini](p329a.md) · [Claude](p329b.md) |

### Direct comparison

[Inspection slider](rock.html?trial=edge) · [Gemini](edgeAB329a.md) · [Claude](edgeAB329b.md) · [Height benchmark](toeCost.log)

Kept 328. Both reviewers called all six pairs ties. The localized erosion in 329 also raised median CPU time for 65,536 height lookups from 24.09 ms to 34.36 ms in a headless microbenchmark. The benchmark used the same seeded points for both profiles, alternating order and timing 13 runs after three warmups. This measures height lookup cost only. The original slope, its matching height map and the original spell mechanics are in the selected build.


327 was a diagnostic run before the map binding fix. The four rows above use 324 as the baseline. The extra comparison uses 328 as A and 329 as B. The paired labels identify the trial, with the other letter indicating the baseline. Each reviewer used a separate directory containing the same PNGs. These controlled formations make a direct visual comparison possible but do not measure live pathfinding or animation timing.

## Timing and sound

- [Graphics](final328/graphics.log) checked 1,560 samples of the baked height against the support mesh. The tolerance was 2 mm, with a separate check for relief switching by quality tier. The one 512 × 512 texture serves both teams. No additional mesh draw was needed.
- [Motion](final328/motion.log) sampled 2,880 hoof positions. The deepest penetration was 4.02 cm. [March log](hillstride328.log) shows 15/15, 15/16 and 15/16 contacts and no false steps during rise, rest or expiry. [More sole measurements](ridgegap328.log).
- [Headless stereo recording](march328.wav) had a 5.07–5.10 dB difference between channels with direction reversing by side. Hooves dropped 14.87 dB from 3 to 12 m. This verifies attenuation and stereo direction. It supplies no subjective rating.
- [Slope capture log](incline328.log) · [Eight-scene capture log](pass328.log). Headless software WebGL at 1152 × 720 used dummy audio. Browser pointer lock, readback and audio messages do not measure native play performance. Some captures logged a worker pool allocator warning on engine shutdown. The native headless runs logged a system certificate diagnostic.
