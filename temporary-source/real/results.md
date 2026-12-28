# Old Era Attack · Three camera views

[River bends](bend367.html) · [Cavalry and stride](balance369.html) · [Summit footing](shade.html) · [Shield reach](ward.html) · [Castle courtyard](keep.html) · [Fire strike](fire.html) · [Summit geology](rock.html) · [River and spring](wave.html) · [Match endings](honors.html) · [Firelight](flare.html) · [Cavalry spacing](brace.html) · [Cavalry](column.html) · [Ridge camera](inclineRidge.html) · [Melee impact](sparContact.html) · [Summit spacing](inclineContact.html) · [Formation spacing](inclineSpacing.html) · [Hoof contact](saddlesSpacing.html) · [Road impacts](pavingHitReview.html) · [Field impacts](strikeReview.html) · [Hall construction](yardReview.html) · [Spell transitions](returningReview.html) · [Cavalry in formation](inclineReview.html) · [Mounted balance](saddlesReview.html) · [Mounted sword drill](bladeReview.html) · [Paving](paving.html) · [Woodland](wood.html) · [Hillside stance](stances.html) · [Hillside formations](bank.html) · [Spell impact](strike.html) · [Water](brook.html) · [Footing](footing.html) · [Mounted troops](incline.html) · [Displaced soil](soil.html) · [Regrowth](lifesoil.html) · [Broadleaf trees](leaves.html) · [March](march219.html) · [Combat](hit218.html) · [Rock and footing](ridge.html) · [Swift pistol](swift.html) · [Command view burn detail](coals.html) · [Flame and soil](embers.html) · [Fire damage](cinder.html) · [Infantry stance](boots.html) · [Infantry across three views](bootviews.html) · [Summit and camera trials](hill195.html) · [Fire comparison](plume.html) · [Damage and orders](clashes.html) · [Simulated encounter](spell186.html) · [Horse stance](rider.html) · [Summit comparison](slopes.html) · [Construction](yard.html) · [Roof comparison](roof157.html) · [Compare scorched ground](earth.html) · [Compare squad movement](ranks.html) · [Eight gameplay scenes](index.html) · [Follow the encounter](cross.html?trial=105) · [Earlier framing](frame.html) · [Previous report](through362.md)

The goal remains open. Each objective needs at least 8 from both reviewers. Gemini used Antigravity and Claude used the read-only Claude Code CLI. Both reviewed the same screenshots independently, without seeing the target or the other review.

## All ten objectives

[Gemini](p369a.md) · [Claude](p369b.md) · [Eight staged scenes](through369.html) · [Summit footing](balance369.html) · [Motion and stereo](#timing-and-sound)

The ten topics are reconstructed from earlier work. Each model independently reviewed eight staged scenes from round 369. Tactical UI readability scored 8 from Gemini and 7.5 from Claude. The target requires at least 8 from each reviewer on every objective. Small changes in repeated ratings of similar scenes reflect judging variation.

| Photographic realism | Gemini | Claude |
|---|---|---|
| First person | 5.5 | 6.5 |
| Hero follow | 6 | 6 |
| Command | 6.5 | 6 |

| Objective | Gemini | Claude | Evidence or remaining issue |
|---|---|---|---|
| Camera and perspective | 6.5 | 7 | The summit looks flatter from above |
| Weight and grounding | 5 | 4.5 | Horses still seem perched on slopes |
| Hit feedback | 5.5 | 6 | Large damage labels mask the hit and recoil is hard to see |
| Terrain and water | 5.5 | 5.5 | The wet edge is weak at bridge distance and the summit rim is abrupt |
| Spatial audio and footfalls | Unknown | Unknown | Footfall timing, stereo direction and attenuation tested separately |
| Construction | 6.5 | 7 | Clear trusses and stone supplies, little ground disturbance |
| Impact marks | 6.5 | 4 | The scorch is mistaken for debris at two seconds. See the longer test below |
| Atmosphere and lighting | 6.5 | 7 | Golden shadows, abrupt distant fog |
| Commands | 7.5 | 7 | March path reads well but selection rings overlap |
| Match ending | 7.5 | 8 | Readable outcome and statistics, portrait looks detached from castle |

## Standing and marching

[Compare cavalry and marching](balance369.html) · [Final crest review by Gemini](shadeAB369a.md) · [Final crest review by Claude](shadeAB369b.md)

Horses choose their idle bearing from the height change between the left and right sides. The first trial always turned uphill, which crowded a horse behind another in first person. The second also takes the forward slope into account. A moving horse or a fully committed attacker releases the turn. The simulation keeps the commanded heading.

Both [Gemini](shadeAB366a.md) and [Claude](shadeAB366b.md) preferred the earlier hero view over the unrestricted turn. In 369, a visible rider within two metres prevents the additional turn. It returns progressively out to 2.9 metres. In a [headless spacing test](turn369.log) the second rider moved from 3.5 metres to 1.87 metres and back again. The resting mount returned to its starting bearing in all three roles with zero forward pace.

Against the unrestricted turn, Gemini preferred the spacing limit in five pairs with one tie. Claude slightly preferred it overall. Both still saw issues with believable weight. This comparison measures the effect of limiting the turn. It cannot establish an improvement over the original formation in every scene.

Soldiers and archers carry their hips forward over a flexed knee during a march. Lowering both feet further into the ground increased average absolute error so I removed that part. Each sample below measures the lowest skinned boot vertex against the terrain, including the rocky ledges. The test repeats the same march from three cameras. The samples include multiple observations of the same unit.

| March over the bank | Mean absolute boot error | Highest gap | Deepest penetration |
|---|---|---|---|
| [Before stride change](incline364.log) | 4.23 mm | 22.33 mm | 20.67 mm |
| [Extra compression, discarded](incline365.log) | 9.13 mm | 9.04 mm | 34.13 mm |
| [Revised transfer with spacing limit](incline369.log) | 4.00 mm | 16.04 mm | 27.13 mm |

The revised motion reduced the largest gap but increased the deepest penetration by 6.46 mm. In the two standing formations, 192 hoof samples averaged 5.39 mm absolute error with a maximum gap of 41.89 mm. A thin gap is still visible under a soldier in the first-person march. Stills cannot establish the quality of movement across a full stride.

## River bends and crossings

[Compare the water](bend367.html) · [Gemini](bendAB368a.md) · [Claude](bendAB368b.md)

Both models independently reviewed the same six pairs. In 367 the crossing ripples broke up repeated horizontal bands. [Gemini](bendAB367a.md) preferred it in four pairs, with two ties. [Claude](bendAB367b.md) found that foam was harder to see from overhead. In 368 the command view keeps brighter shallows and foam. A narrower wet band leaves the tops of the ford stones dry. Build 369 has the same water shaders as 368.

| Water scene | Gemini water, before → after | Claude water and terrain, before → after |
|---|---|---|
| First person, bend | 5.5 → 7 | 6.5 → 7.5 |
| First person, ford | 5 → 7 | 6.5 → 7 |
| Hero follow, bend | 5 → 7 | 6 → 7.5 |
| Hero follow, ford | 5.5 → 7 | 6.5 → 7 |
| Command, bend | 6.5 → 6 | 6.5 → 7 |
| Command, ford | 6.5 → 6.5 | 6 → 7 |

Gemini preferred five revised scenes and tied the command bend overall. Claude preferred all six. The pale strip along the bank still looks too continuous and some stones have hard outlines. The crossing ripples add one sample of the existing wave texture per river slope evaluation, including reflected rays. The headless captures do not establish a hardware frame rate.

## Timing and sound

[Motion checks](final369/motion.log) · [Stereo recording](march369.wav) · [Measured levels](audio369.log) · [March events](hillstride369.log)

All 3,696 checks across 25 headless Godot suites passed on the final build. [Review verification](verified369.log) checks the source snapshots, test logs and both copies of the blind review images. The stereo recording measured a near-side advantage of 5.07–5.08 dB. Hooves attenuated by 14.47 dB between three and twelve metres. The march produced both infantry and hoof contacts in all three camera roles. Standing, raising and expiring the summit produced no extra steps. Those checks cover timing and direction. The sound has no subjective score from the two image reviews.

All gameplay images used headless software WebGL. Native tests used headless Godot. Logs include the existing certificate lookup message on macOS, unsupported sample playback with dummy audio and a browser allocator warning at shutdown.

## Impact persistence

[Hit](residue369/orders.png) · [2 seconds](residue369/after.png) · [5 seconds](residue369/elapsed5.png) · [12 seconds](residue369/elapsed12.png) · [25 seconds](residue369/elapsed25.png) · [Renderer log](residue369.log)

Claude saw debris and Gemini saw a scorch in the two-second shot. I ran a separate headless test with the units moving clear of the strike. The terrain shader received full burn strength at five seconds, 0.897 at twelve seconds and zero at twenty-five seconds. The mark persists, but the reviewers did not reliably distinguish it while the units were moving across it. The added frames were outside the independent scoring set.
