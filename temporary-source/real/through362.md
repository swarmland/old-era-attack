# Old Era Attack · Three camera views

[Summit footing](shade.html) · [Shield reach](ward.html) · [Castle courtyard](keep.html) · [Fire strike](fire.html) · [Summit geology](rock.html) · [River and spring](wave.html) · [Match endings](honors.html) · [Firelight](flare.html) · [Cavalry spacing](brace.html) · [Cavalry](column.html) · [Ridge camera](inclineRidge.html) · [Melee impact](sparContact.html) · [Summit spacing](inclineContact.html) · [Formation spacing](inclineSpacing.html) · [Hoof contact](saddlesSpacing.html) · [Road impacts](pavingHitReview.html) · [Field impacts](strikeReview.html) · [Hall construction](yardReview.html) · [Spell transitions](returningReview.html) · [Cavalry in formation](inclineReview.html) · [Mounted balance](saddlesReview.html) · [Mounted sword drill](bladeReview.html) · [Paving](paving.html) · [Woodland](wood.html) · [Hillside stance](stances.html) · [Hillside formations](bank.html) · [Spell impact](strike.html) · [Water](brook.html) · [Footing](footing.html) · [Mounted troops](incline.html) · [Displaced soil](soil.html) · [Regrowth](lifesoil.html) · [Broadleaf trees](leaves.html) · [March](march219.html) · [Combat](hit218.html) · [Rock and footing](ridge.html) · [Swift pistol](swift.html) · [Command view burn detail](coals.html) · [Flame and soil](embers.html) · [Fire damage](cinder.html) · [Infantry stance](boots.html) · [Infantry across three views](bootviews.html) · [Summit and camera trials](hill195.html) · [Fire comparison](plume.html) · [Damage and orders](clashes.html) · [Simulated encounter](spell186.html) · [Horse stance](rider.html) · [Summit comparison](slopes.html) · [Construction](yard.html) · [Roof comparison](roof157.html) · [Compare scorched ground](earth.html) · [Compare squad movement](ranks.html) · [Eight gameplay scenes](index.html) · [Follow the encounter](cross.html?trial=105) · [Earlier framing](frame.html) · [Previous report](through350.md)

The goal remains open. Each objective needs at least 8 from both reviewers. Gemini used Antigravity and Claude used the read-only Claude Code CLI. Both reviewed the same screenshots independently, without seeing the target or the other review.

## All ten objectives

[Gemini](p362a.md) · [Claude](p362b.md) · [Eight staged scenes](index.html) · [Summit footing](shade.html) · [Motion and stereo](#timing-and-sound)

The ten topics are reconstructed from earlier work. Each model independently reviewed eight staged scenes from round 362. Tactical UI readability scored 8 from Gemini and 8 from Claude. The target requires at least 8 from each reviewer on every objective. Small changes in repeated ratings of similar scenes reflect judging variation.

| Photographic realism | Gemini | Claude |
|---|---|---|
| First person | 5 | 6 |
| Hero follow | 5 | 6 |
| Command | 6 | 5.5 |

| Objective | Gemini | Claude | Evidence or remaining issue |
|---|---|---|---|
| Camera and perspective | 7 | 7 | Steep summit crowds the cavalry and the hero camera sits high |
| Weight and grounding | 5 | 5 | Hooves appear to hover on steep rock |
| Hit feedback | 6 | 7 | Damage panels cover the action and recoil is hard to see |
| Terrain and water | 6 | 5 | Painted ripples and abrupt shore and rock edges |
| Spatial audio and footfalls | Unknown | Unknown | Stereo direction, attenuation and footfall timing tested separately |
| Construction | 7 | 8 | Convincing scaffolding and supplies, little visible builder activity |
| Impact marks | 7 | 6 | Scorch visible in the follow-up frame, limited depth and smoke |
| Atmosphere and lighting | 7 | 7 | Long shadows and haze, weak indirect light |
| Commands | 8 | 8 | Clear march path and selection rings |
| Match ending | 8 | 8 | Readable outcome and scoreboard, dim castle background |

## Contact and movement

[Compare shield strikes](ward.html) · [Compare summit poses](shade.html) · [Full scene comparison](index.html)

The first change moved some ambient shadow samples into short rays toward the sun. Claude saw hatching in the first-person dirt and neither reviewer found a clear contact improvement. I removed that screen effect. The retained changes use the existing unit shadow batches, vary the soldiers’ resting bearings and worn cloth, and soften glossy highlights on the horses. A stronger crouch looked sunk in grass, so the last pass reduced both the extra bend and idle rotation.

The second sword strike missed the shield after the resting angles changed. Facing into the windup fixed the original duel, but seven of 24 strike samples still missed when the test varied the soldiers’ identities. The defender now raises the shield towards an incoming frontal melee strike. The elbow moves the wrist to meet the thrust, and the hand resets between poses. The sparks use the posed shield center, then detach. This changes the animation and visual feedback. Damage still occurs on the original simulation tick.

| Headless measurement | Earlier trial | Latest |
|---|---|---|
| Blade tip inside the shield bounds at the contact frame, same 12 pairings | [17 of 24](aim355.log) | [24 of 24](aim362.log) |
| Maximum blade tip distance from the shield center over 36 pairs at 60 Hz | [4.52 cm](aim359.log) | [1.98 cm](aim362.log) |
| Lead mount axis clearance from the mine during the staged 18-frame march | [13.1 cm inside](stonegap360.log) | [26.5 cm outside](stonegap362.log) |

In the [frame-rate check](fps362.log), all twelve contacts per rate landed within the shield bounds. Maximum tip-to-center distance was 4.83 cm at 30 Hz, 1.81 cm at 60 Hz and 2.90 cm at 120 Hz. The test uses the shield mesh’s local bounding box, which approximates the surface. It covers two frontal strikes at fixed spacing. It does not prove every blade angle, approach speed or pose.

The mount test measures from a segment reaching from the tail towards the muzzle to the obstacle radius. The rider’s visual offset stays within the previous movement allowance. The minimum measured distance to the hero stayed above 82 cm. The closest two unit axes still came within 42 cm of one another. A visible overlap can remain in projection.

## Independent comparisons

Both reviewers received identical isolated PNG sets. Each shield and summit alternative is preserved in the comparison controls. The summit reviews use the crest and march frames. The bank frame is included for inspection. The shield reviews use the contact frames following an approach and from a stationary guard. In each comparison the labels A and B were assigned before review. The original references are 350 for the summit and 355 for the duel.

| Trial | Summit | Shield | Eight scenes |
|---|---|---|---|
| 352 | [Gemini](shadeAB352a.md) · [Claude](shadeAB352b.md) | — | [Gemini](p352a.md) · [Claude](p352b.md) |
| 353 | [Gemini](shadeAB353a.md) · [Claude](shadeAB353b.md) | — | [Gemini](p353a.md) · [Claude](p353b.md) |
| 355 | [Gemini](shadeAB355a.md) · [Claude](shadeAB355b.md) | — | [Gemini](p355a.md) · [Claude](p355b.md) |
| 358 | [Gemini](shadeAB358a.md) · [Claude](shadeAB358b.md) | [Gemini](wardAB358a.md) · [Claude](wardAB358b.md) | [Gemini](p358a.md) · [Claude](p358b.md) |
| 359 | — | [Gemini](wardAB359a.md) · [Claude](wardAB359b.md) | [Gemini](p359a.md) · [Claude](p359b.md) |
| 360 | — | [Gemini](wardAB360a.md) · [Claude](wardAB360b.md) | [Gemini](p360a.md) · [Claude](p360b.md) |
| 362 | [Gemini](shadeAB362a.md) · [Claude](shadeAB362b.md) | [Gemini](wardAB362a.md) · [Claude](wardAB362b.md) | [Gemini](p362a.md) · [Claude](p362b.md) |

## Timing and sound

[Motion suite](final362/motion.log) · [Stereo recording](march362.wav) · [Channel levels](audio362.log) · [Footfall events](hillstride362.log) · [Sole gaps](ridgegap362.log)

All 3,691 checks passed across 25 headless Godot suites. Near steps, hooves and water favored the intended side by about 5.1 dB. Hooves lost 14.87 dB from three to twelve metres. The three camera roles each registered alternating contacts during the march and zero during rise, idle and collapse. These are mechanical checks. The visual reviewers could not judge sound quality from stills.

All images were captured in headless Chrome using software WebGL. The native checks ran headlessly. The browser reports dummy audio and an allocator warning during shutdown. Native logs include the macOS certificate lookup warning. The discarded 351 capture had a shader compilation error. Tests of earlier revisions also caught a repeated variable declaration in the motion test and two missed blade-contact assertions. The final verification excludes the failed capture and checks all included renders for shader and script errors.

## Independent comparisons

B is the latest build in both comparisons. On the summit [Claude](shadeAB362b.md) slightly preferred the darker tabard hems in first person. [Gemini](shadeAB362a.md) saw no clear improvement. In the duel [Gemini](wardAB362a.md) preferred the earlier approach and the newer guard, with both overhead views tied. [Claude](wardAB362b.md) preferred the earlier version overall. Both saw the shield turn towards the camera and the flash appear disconnected from the blade on approach. The better tip measurements have yet to produce a convincing block.
