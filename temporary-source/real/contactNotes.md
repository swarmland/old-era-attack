## Sword and shield

[Step through the duel](sparContact.html) · [First-person contact](spar306/firstcontact.png) · [Hero follow](spar306/herocontact.png) · [Command](spar306/armycontact.png)

Two soldiers approach each other using the normal walk routine. At a separation of 1.62 m the test calls the game’s basic attack. Damage is applied immediately. The attacker loads, reaches the shield and withdraws. The physical reaction, first sparks and flash now wait for the weapon. The test verifies that an archer at close range still fires a projectile.

Through 304 each reviewer saw the same nine pairs of stills, sampled 33, 83 and 183 ms after the attack in three views. The gallery includes four more poses per view for context. The slow replay steps through those poses. It cannot establish continuous animation quality. Paired scores address this particular duel. The ten-objective table uses the wider eight-scene review.

| Change | A / B | Gemini | Claude |
|---|---|---|---|
| 302 · Strike timing and blade reach | 301 / 302 | [All three improved](sparAB302a.md) | [Both close views improved, overhead tied](sparAB302b.md) |
| 303 · Forward shoulder and shield flash | 303 / 302 | [Preferred 303 in all views](sparAB303a.md) | [Clearer impact, flare too bright](sparAB303b.md) |
| 304 · Shorter stationary thrust and camera-dependent spark size | 303 / 304 | [Tied all three](sparAB304a.md) | [Narrow first-person gain](sparAB304b.md) |
| 305 · Separate spark trails in command view | 305 / 304 | [Oversized sparks](sparAB305a.md) | [Clearer but less realistic](sparAB305b.md) |
| 306 · Narrower streaks and smaller flash | 305 / 306 | [Command only](sparAB306a.md) | [Command only](sparAB306b.md) |

The last broad review was 304. The 305 and 306 follow-ups target the overhead sparks. Both reviewers saw the three command-view pairs in each trial.

[Compare 304 directly with 306](sparContact.html?trial=size&view=army) · [Gemini](sparkSize306a.md) · [Claude](sparkSize306b.md)

Gemini preferred the smaller glint in 304 overall. At contact it rated 306 higher for hit feedback (8 versus 7.5) and lower for realism (6.5 versus 8). Claude preferred the new overhead hit, rating contact feedback 7 versus 4 and realism 6 versus 6.5. Both reviewers preferred 306 for realism over the large flares in 305. The [warm pixel count](pixels306.log) in a fixed 64 × 65 region at contact went from 14 to 116 to 46 across the three builds. This [colour threshold](pixels306.py) measures visibility only. It includes bright pixels from the scene.

At 83 ms, the tip was [1.16 m from the shield centre before the change](bladegap301a.log), [12.8 cm after the first correction](bladegap302c.log), then [8.6 cm on approach and 6.2 cm on the second strike](alternate304b.log). The previous [second strike](alternate303d.log) went through the shield. Both revised tips are inside the shield’s local bounding box. This tests two poses at a fixed range. It does not prove collision accuracy against every shield angle, unit size or slope.

Earlier eight-scene reviews are available for 302 ([Gemini](p302a.md), [Claude](p302b.md)) and 303 ([Gemini](p303a.md), [Claude](p303b.md)). Lighting, vegetation and rating variations can change an individual score between runs. The controlled pairs make it easier to judge the combat changes.

## Movement and sound

[Summit march](inclineContact.html) · [Single rider](saddlesContact.html) · [Stereo recording](march304.wav) · [Channel measurements](audio304.log) · [Verification log](verified304.log)

- A flank horse no longer slows a rider with a clear route ahead. Infantry bend their shield arms on the march. Contact shadows are tighter on steep slopes. [Gemini](gradeAB301a.md) and [Claude](gradeAB301b.md) both preferred 301 in the first-person march. Claude slightly preferred the earlier alignment overhead. All rest pairs tied. For the isolated rider, [Gemini](hoofAB301a.md) and [Claude](hoofAB301b.md) saw no convincing change across six angles.
- The three camera roles register footsteps and hoofbeats during movement. Rise, rest and collapse remain silent in the contact logs. The 8.08-second native recording shows about 5.1 dB of left/right separation and 14.87 dB attenuation between 3 and 12 metres. Listener preference remains unscored.
- [Spacing benchmark](rankPerf304.log) with two summits and 1,024 trees measured 0.192 ms median for 16 moving units and 1.184 ms for 256. It measures nearby unit lookup and spacing only. It excludes rendering and does not measure frame rate.
- All captures and tests were headless. The 25 suites in 304 passed 3,566 checks. Graphics and motion passed another 1,145 checks on the 306 shader. The gallery decoded 126 duel frames, 30 movement frames and 16 broad comparison images in headless Chrome. Playback and page widths of 390 and 1,280 pixels passed. The software WebGL build logged unsupported sample playback and allocator cleanup warnings. Native runs logged the macOS certificate warning. The motion, replication and sound assertions use native Godot.
