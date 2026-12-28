from pathlib import Path
from update_score import score
from data66 import *
s=score(Path('through63.md').read_text(),64,'Projected sparks and order path','5.5 / 6.5 / 6.5','5 / 6 / 5',['7 / 7','5 / 5','4 / 4','7 / 6','Unrated','6 / 7','6.5 / 4','7.5 / 7','8 / 7','7.5 / 8'])
s=score(s,65,'Open loading bay and sawdust','5 / 6 / 6','6 / 6 / 5.5',['7 / 7','5 / 5','5 / 5','7 / 6','Unrated','8 / 7','6 / 5','7 / 7','8 / 7','7 / 8'])
s=score(s,66,'Health loss and directional tracks',gem,cla,vals)
s=s[:s.index('Round 63 ')]+intro+'''

[Compare command views](index.html) · [Inspect a simulated encounter](command.html) · [Gemini](fieldcheck66a.md) · [Claude](fieldcheck66b.md)

## What changed in rounds 64–66

The [first pass](pass64/orders.png) widened short spark trails at distance and gave the route a dark backing. The [renderer](pass64.log) emitted three mounted and three infantry contacts. Both reviewers scored the hit 4 despite those events. The [worksite](pass65/site.png) then gained a loading bay and brighter airborne sawdust. The [measured position](bay64.log) of the builder put the original rail through the working space. A [mesh test](final66/graphics.log) now checks horizontal clearance at that point.

[Recent damage](pass66/orders.png) appears briefly on troop health bars, then recedes to the current value. [Turf](pass66/after.png) uses elongated marks rotated into eight directions. The [integration test](contacts66.log) checked two impacts per role at 35 and 105 ms, cleanup by 630 ms, and footsteps through interruption and recovery. The earlier stereo tests cover direction and volume. Neither reviewer listened to the audio.

## A command encounter at 20 simulation ticks per second

The [setup](commandfight.gd) stages a squad, other troops and a wizard with a single cast order. The [running simulation](commandfight66.log) handles movement and damage. The nine stills cannot measure the continuity of motion. These scores are separate from the overall eight-scene review.

| Subject | Gemini | Claude |
| --- | --- | --- |
'''+field+'''

'''+s[s.index('[First person](pass63/'):]
s=s.replace('through62.md','through63.md')
i=s.index('Tactical UI readability scored')
j=s.index('The gameplay scores',i)
s=s[:i]+'Tactical UI readability scored '+ui+' in round 66. '+s[j:]
s=s.replace('2,086 checks','2,093 checks').replace('Graphics had 585','Graphics had 587').replace('motion 197','motion 202').replace('480 comparison','528 comparison').replace('The latest [gameplay run](pass63.log)','The latest [gameplay run](pass66.log)').replace('The [latest CPU run]','The [round 63 CPU run]').replace('contacts63.','contacts66.').replace('Limited visible activity','Tool contact and material handling').replace('Some overlap near the melee','Path and badges overlap in dense groups')
Path('results.md').write_text(s)
