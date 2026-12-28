from pathlib import Path
from update_score import score
from data72 import *
s=score(Path('through68.md').read_text(),69,'Canopy, contact and rock detail','4.5 / 6 / 6.5','5 / 6 / 6 (battle 5)',['7 / 7','4.5 / 4','5.5 / 4','6 / 7','Unrated','7.5 / 7','6.5 / 4','7 / 7','8 / 7','8 / 8'])
s=score(s,70,'Paving relief and softer body shadows','5 / 6 / 7','5 / 5.5 / 5',['7 / 7','5 / 5','5 / 4','7 / 6','Unrated','7 / 6','7 / 5','7 / 7','8 / 7','7 / 7'])
s=score(s,71,'Steep ledges · rejected',g71,c71,v71)
s=score(s,72,'Wider ledges and broken valley mist',gem,cla,vals)
s=s[:s.index('Round 68 has')]+intro+'''

## Slope and contact tests

[Round 69](pass69/battle.png) made the shadows too dark under the riders. [Round 70](pass70/battle.png) reduced broad shadows and kept the separate hoof contacts. The [close road](pass70/first.png) now uses up to four samples to estimate shallow mortar depth from the scan. This approximation can treat dark stone as a recess. The extra samples fade out by 13 metres and are disabled on reduced textures.

The [first asymmetric summit](pass71/battle.png) failed the [hoof](final71/motion.log) and [ankle](final71/champion.log) checks. The worst errors were 20.9 cm and 13.0 cm. The [revised profile](pass72/battle.png) spreads the same elevation change over wider slopes. [Motion](final72/motion.log) and [champion](final72/champion.log) now pass their original limits. The stationary mount test samples four animated hoof bones at 240 placements. The [graphics suite](final72/graphics.log) also checks for at least 1.2 m of elevation variation around the shoulders, and verifies the summit height and rim. Passing these tests cannot establish that the poses look convincing.

The [first-person view](pass72/first.png) uses more variation in low mist density and colour. The [hero view](pass72/hero.png) and [command view](pass72/army.png) use the same world. Overhead cameras skip the valley mist.

'''+s[s.index('[Compare across three views]'):]
s=s.replace('through67.md','through68.md').replace('8.5 / 7 in round 68.',ui+' in round 72.').replace('pass68.log','pass72.log').replace('contacts66.','contacts72.').replace('Eleven native Godot headless suites passed 2,094 checks. Graphics had 588,','Twelve native Godot headless suites passed 2,135 checks. Graphics had 589, forest 40,').replace('560 comparison','624 comparison')

s=s.replace('## Slope and contact tests','''## Footfalls and performance

[Previous audio](march54.wav) · [New audio](march72.wav) · [Fast sequence](fast72.wav)

The new footsteps use shorter splash sounds and more grit on hard ground. The old rising chirp is gone. At speed the repeated pattern is still audible. The separate stereo measurements below test direction and attenuation. These clips do not establish how footsteps will sound under music and crowd noise.

The [Ultra benchmark](bench72.log) averaged 2.41 ms per CPU update in first person, 1.67 ms in hero follow and 3.62 ms in command view. All three state hashes match round 63. This test excludes GPU rendering and cannot measure the cost of the extra paving samples. The native runs logged a system certificate warning. The headless browser logged unsupported audio sample playback, so sound was recorded separately from the native audio bus.

## Slope and contact tests''')
i=s.index('[Game integration check]')
s=s[:i]+s[i:].replace('march54.','march72.').replace('march53.','fast72.').replace('check54.py','check72.py').replace('check53.py','fast72.py').replace('−26.26','−24.66').replace('−25.22','−24.72').replace('14.74 dB','14.84 dB')
Path('results.md').write_text(s)
