## Cavalry changes

[Compare all three views](column.html) · [Final pairs, Gemini](columnAB321a.md) · [Final pairs, Claude](columnAB321b.md)

Mounts are 10% larger. Their riders retain the same scale and sit relative to the saddle. The knee and ankle angles changed to reach the stirrups. This affects the displayed model and the length of its stride. Combat distances, pathfinding and troop positions in the simulation are unchanged.

In [317, Gemini](scaleAB317a.md) and [317, Claude](scaleAB317b.md), B was the larger horse. Both preferred it in first person and hero follow at rest and on the march. Gemini flagged nose-to-tail crowding. In [318, Gemini](scaleAB318a.md) and [318, Claude](scaleAB318b.md), A also had painted helmets. Both preferred steel up close but could distinguish factions better with colored helmets overhead. The new build uses steel in perspective views and emphasizes heraldry in command mode. All four simplified formation meshes were rebuilt. The [intermediate full review from Gemini](p318a.md) and [Claude](p318b.md) used the painted version.

The final pairs compare 316 (A) against 321 (B). They cover all three views at rest, first-person march, the hero camera during a turn, and a wide command view at zoom 44 with the simplified models active. The other gallery frames provide context. Claude preferred B for hero at rest and turning and for first-person march, with the remaining three tied. It still found cavalry hard to distinguish at zoom 44.

While turning on a hill, a rider now makes room for riders up to two ranks away. For 28 pairs over 18 frames, minimum center-line separation increased from [9.3 cm](axes318.log) to [42.2 cm](axes321.log). The intermediate versions reached [31.9 cm](axes319.log) and [31.4 cm](axes320.log). Those axes are an approximate crowding measure. They cannot rule out every mesh intersection. Minimum separation from the hero was [82.7 cm](horseclear321.log) using the shorter center segment from the previous test.

## Stride and sound

[Stride and saddle checks](final321/champion.log) cover the two mounted classes and compare a loaded hoof to a fixed world point over a 96-step trot. Maximum drift was 0.004 mm. A 15-frame test now checks leg opposition throughout extension because the last frame alone landed at the crossover. [Slope tests](final321/motion.log) cover three leads and 2,880 hoof samples. None sank more than 5 cm. The worst sole height deviations were about 4 cm in either direction.

The larger scale lengthens the stride. The [march test](hillstride321.log) counted one fewer mounted cue in each camera mode compared with [316](hillstride316.log). No cues fired at rest, on hill rise or expiry. The [stereo test](march321.wav) measured [5.1 dB separation and 14.87 dB attenuation](audio321.log) from 3 to 12 metres. The still-image reviews cannot judge audio, animation or input latency.

[Verification log](verified321.log) · [Original frames](column316.log) · [New frames](column321.log). All tests and recordings were headless. Both column captures logged a worker pool allocator error on shutdown after saving the last image. Native tests emitted a macOS noErr diagnostic. The software WebGL driver warned about sample playback, so audio was measured separately in Godot.

Gemini preferred the new first-person crest, hero crest, first-person march and command crest. It preferred the earlier hero turn because the larger horse obscured the hero. It tied the wide view overall but scored photographic realism 7 → 5 for the bright helmet colors. The measured distance between horses does not address overlap in the camera projection. Both reviewers preferred the new hero crest and first-person march. The broad scores above use a separate eight-scene review.

The browser check decoded 53 cavalry images and 16 gameplay images and tested page width at 390 and 1280 pixels. Zoom 44 is a wide test case, not the maximum of 88.
