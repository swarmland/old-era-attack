from pathlib import Path
from update_score import score
s=Path('through45.md').read_text()
s=score(s,47,'Rock support and canopy trial','5 / 6 / 6','6 / 6 / 6.5',['6 / 6','5 / 5','4 / 6','6 / 6','Unrated','7 / 7','7 / 6','6 / 7','7 / 7','7 / 7'])
s=score(s,48,'Anchored ivy, hoof angles and debris','5 / 5 / 6.5','6 / 6 / 5',['7 / 7','5 / 5','5 / 5','6 / 5','Unrated','7 / 8','6 / 5','7 / 7','8 / 7','8 / 7'])
s=s[:s.index('Both reviewers gave commands')]+'''Round 48 has no objective with two confirmed 8s. Commands and match ending both reached 8 / 8 in round 45, then scored 8 / 7 in round 48. The latter scenes changed little between reviews. The dedicated ending sequence scored 6 / 6 for match feel. Grounding and hit feedback both scored 5 / 5. Some numerical tests show substantial progress on foot placement, but the reviewers still see stiff postures. The listening checks below establish direction and level only.

[Hear the new march](march54.wav) · [Hear a faster cadence](march53.wav) · [Inspect the slope](pass48/battle.png)

'''+s[s.index('## Photographic'):]
s=s.replace('uses round 45','uses round 48').replace('readability scored 8 / 7.5 in round 39 and 8 / 8 in round 45.', 'readability scored 8.5 / 7 in round 48.').replace('through32.md','through45.md').replace('336 comparison','368 comparison')
s=s.replace('## What the physical tests establish','''## Visible rock contact

A [native sweep](contact47.gd) samples the four hoof joints at 720 stationary placements. Each joint uses its own flat-ground clearance. A downward ray samples the top visible rock triangle, using a shared summit-local mesh. With the same lowered rocks, [397 of 2,880 samples](contact47.log) were more than 5 cm below the support surface with the new solver disabled. None exceeded that threshold with the solver enabled. The [earlier test](contact46.log) with taller rocks produced 423 and 4 respectively. These are joint positions, so the shape of the shoe, the swing phase and the perceived weight still require visual judgment. The [automated regression](../../test_motion.gd) samples a further 960 positions. No simulation heights changed.

The first canopy trial stretched [ivy across the wall](pass47/army.png). The wall mesh now marks its own fixed anchors so the crown deformation skips it. [Corrected view](pass48/army.png). The latest spell uses smaller flame lobes and closed soil fragments, and the airborne chips flatten into short radial scuffs as they settle.

## Movement audio across all three views

[Game integration check](audible.log) · [Scene setup](audible.gd) · [Stereo recording setup](march54.gd)

A soldier and a mounted unit each generated four stride events in first person, hero follow and command view. The command run used distant batches. Troop contacts use the closest visible source in each group, subject to timing and available playback channels. Battle sounds can reclaim the channels. The [initial recording](march48.wav) exposed a misdirected onset after wading. Shortening the splash alone failed at the [faster cadence](march52.wav). Selecting an idle channel for each new contact resolved that issue in both recorded runs.

| Headless stereo test | Peak | Right minus left, grass hoof | Right minus left, road hoof | Attenuation from 3 to 12 m |
| --- | --- | --- | --- | --- |
| [Normal](march54.wav) · [measurements](march54.txt) | −26.26 dBFS | +5.07 dB | −5.07 dB | 14.87 dB |
| [Faster](march53.wav) · [measurements](march53.txt) | −25.22 dBFS | +5.07 dB | −5.07 dB | 14.74 dB |

The [normal check](check54.py) and [fast check](check53.py) measure the game audio bus with isolated cues. The captures omit other game sounds to allow separate level measurements. Neither visual reviewer heard the audio.

## What the physical tests establish''')
s=s.replace('2,005 checks','2,032 checks').replace('Graphics had 551','Graphics had 561').replace('motion 177','motion 178').replace('sound 57','sound 73').replace('pass45.log','pass48.log')
Path('results.md').write_text(s)
