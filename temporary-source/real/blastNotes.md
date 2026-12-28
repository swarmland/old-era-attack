## Fire on cobbles and turf

[Road comparison](pavingHitReview.html) · [Field comparison](strikeReview.html) · [Cooling, recovery and frost](recovery295.html)

Both reviewers received matching pairs for two moments in each camera per surface, with build labels reversed between surfaces and rotated each round. The baseline is 290. The field gallery uses the scene clock. The review prompts describe elapsed time since the hit, roughly 0.6 seconds later than the scene start. The casualties in the field obscure some of the scar. The road test isolates the effect. The broader eight scenes include additional gameplay concerns.

| Trial | Change | Road A | Road B | Field A | Field B | Independent reviews |
|---|---|---|---|---|---|---|
| 291 | Raised fragments and brighter mineral faces | 291 | 290 | 290 | 291 | [Road Gemini](roadAB291a.md) · [Road Claude](roadAB291b.md) · [Field Gemini](turfAB291a.md) · [Field Claude](turfAB291b.md) |
| 292 | Deeper recess, torn edges, separate paving and soil | 290 | 292 | 292 | 290 | [Road Gemini](roadAB292a.md) · [Road Claude](roadAB292b.md) · [Field Gemini](turfAB292a.md) · [Field Claude](turfAB292b.md) |
| 293 | Landing shadows linked to fragment motion | 293 | 290 | 290 | 293 | [Road Gemini](roadAB293a.md) · [Road Claude](roadAB293b.md) · [Field Gemini](turfAB293a.md) · [Field Claude](turfAB293b.md) |
| 294 | Narrower shadows, clumps in fans and less rim clipping | 290 | 294 | 294 | 290 | [Road Gemini](roadAB294a.md) · [Road Claude](roadAB294b.md) · [Field Gemini](turfAB294a.md) · [Field Claude](turfAB294b.md) |
| 295 | Torn turf, lower organic debris and deeper grass clearance | 295 | 290 | 290 | 295 | [Road Gemini](roadAB295a.md) · [Road Claude](roadAB295b.md) · [Field Gemini](turfAB295a.md) · [Field Claude](turfAB295b.md) |

In round 294 both reviewers preferred the revised road in all three cameras. On turf Gemini preferred the new first-person and hero-follow views while Claude preferred the original. Both tied overhead. The next trial addressed the scale and material of clods on grass. [Round 294 gameplay review from Gemini](p294a.md) · [Claude](p294b.md)

The landing shadows use 43 extra pairs of triangles per active mark in the existing batch. No frame-rate gain is inferred. Headless WebGL uses the compatibility renderer and dummy audio. Native runs log the macOS certificate warning. The web harness can report pointer-lock denial and shutdown warnings.

## Movement and sound

[Stereo recording](march295.wav) · [Levels and attenuation](audio295.log) · [Footfall events](hillstride295.log) · [Foot clearance](ridgegap295.log) · [Graphics tests](final295/graphics.log) · [Verification](verified295.log)

These checks measure channel direction, distance response, movement events and sole positions. They cannot establish subjective audio quality or how natural a moving formation looks.

In round 295, Claude preferred the new turf in all three cameras, with only a half-point advantage overhead. Claude favored the baseline road in first person, where a wizard partly hides the crater, and the revised road in hero-follow and command. The first-person road shot has the same obstruction on both sides.

The 7.99-second stereo run measured about 5.1 dB of channel separation for directional cues and a 14.37 dB falloff between 3 and 12 metres. The fire mark and debris have expired by 24.04 seconds. Frost then creates one mark and no fire debris.

Gemini preferred the revised road in every view (6, 7, 7.5) and the revised field in every view (6.5 each). Claude scored the new road 5, 6, 6 and the new field 6, 6, 5.5. Scores are in first-person, hero-follow and command order. The field still lacks apparent depth around the casualties, and a foreground chip looks isolated.
