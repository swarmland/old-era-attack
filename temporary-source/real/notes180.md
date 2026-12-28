## Comparing the stance

[Horse stance](rider.html) · [Six summit views per build](slopes.html) · [Movement replay](transitions.gd)

The regular gameplay review still uses the same eight scenes. The summit test keeps the sixteen troops on a fixed grid to compare the same two inclines. It makes the ranks look unnaturally regular. The side camera is an additional diagnostic. It shows a single rider on level ground, climbing, descending and on a cross slope. Both sides of each pair use the same art and framing. The left side runs the round 169 horse and formation scripts with the newer surroundings. The first two trials cropped some feet, so the last three pull the camera back for both versions.

- **Rounds 170–172** tested leg bending, lowering the saddle, and narrowing contact shadows. The reviewers called these ties in the six gameplay views. The visible joint problems became clearer in profile.
- **Rounds 173–174** redistributed stones over the crown within the existing mesh budget and tried four shared clothing finishes. Gemini preferred the scattered gravel in first person and command. Claude saw some chips as pasted on. Gemini also preferred the original blue uniforms over the more varied teal. The latest version darkens the chips and brings the dyes and metals closer together.
- **Round 175** changed leaf shapes and lighting. The [Gemini](p175a.md) and [Claude](p175b.md) reviews still mention artificial materials. In the side test both reviewers preferred the previous uphill stance. The front knees bent too far under load.
- **Rounds 176–177** shifted footholds downhill, then reduced the loaded knee bend. The [Gemini](p177a.md) and [Claude](p177b.md) gameplay scores still show weak grounding. The reviewers disagreed about which pose looked more natural in profile.
- **Round 178** reduced the step and flexion further. A [fixed ledge test](trace178a.log) found one 6.7 cm penetration even though the seeded random sweep passed. The right rear hoof needed another sample on its outside edge.
- **Round 179** includes the corrected shoe outline. The [Gemini](p179a.md) and [Claude](p179b.md) gameplay reviews precede the turning change. The [Gemini](sidecheck179a.md) and [Claude](sidecheck179b.md) side reviews compare this pose with the original. Gemini preferred the new climb and descent. Claude slightly preferred the original climb and saw a near tie on descent. Both called the level and cross slope pairs ties. The reviewers saw lettered builds in separate sessions. A and B are identified in the gallery.
- **Round 180** limits the angular speed of a mounted turn in the renderer. The stationary stance is unchanged. Simulation movement and orders are unchanged.

## Motion and contact checks

The [before](transitions179.log) and [after](transitions180.log) replays use two starts and stops on a slope at 60 Hz. Each view measured 1,200 intervals across four hooves. Maximum displacement per frame dropped from 33.25 cm to 15.97 cm. Maximum knee or hock rotation per frame fell from 18.06° to 9.74°. The same five stride events occurred in each view. There was no drift in the two rest windows. This is one scripted path, not a bound on all gameplay.

The [6,000-hoof sweep](hoof127179.log) measured signed shoe gaps from −4.43 cm to +3.03 cm. The [motion suite](final180/motion.log) checks another 2,880 fixed hoof placements and 1,920 boot placements, joint direction, shoe angle, pose reuse, and turns at 30, 60 and 120 Hz. Small visual gaps and penetrations remain. The checks use skinned mesh samples and do not establish perceived realism.

The [stride test](contacts142180.log) registered four contacts each for infantry and cavalry in all three views, none at peak stagger and three each after recovery. The [sound suite](final180/sound.log) covers 73 audio checks. The earlier [normal](march169.wav) and [fast](fast169.wav) headless stereo recordings are available for comparison. Neither reviewer received audio.

[Verification](verified180.log) compares review files with the original PNGs and counts the native assertions. All tests and captures ran headlessly. The web export logged unsupported sample playback and pointer lock warnings, and worker pool cleanup errors after some captures. Native logs include a macOS certificate warning. No hardware frame rate is implied.

All 2,879 assertions passed across 17 native suites. The [Ultra CPU benchmark](benchmark180.log) measured 95th percentile update costs of 3.68 ms in first person, 3.07 ms in hero follow and 20.88 ms with full armies in command. These are 300 samples per view, with rendering disabled. The scenes contain different numbers of units.
