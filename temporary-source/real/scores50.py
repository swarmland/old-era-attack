WALK='6 / 6 | 5 / 5 | 4 / 3 | 6 / 6'
GEM='5 / 6 / 7'
CLA='5.5 / 6 / 6'
SCORES=['7 / 7','5 / 4','5 / 5','6 / 6','Unrated','7 / 7','6 / 6','7 / 7','8 / 7','8 / 8']
UI='8 / 7'
INTRO="""Round 50 reached 8 / 8 for the single match ending frame. The longer ending sequence previously scored 6 / 6 for match feel. No perspective has reached 8 for photographic realism. Both reviewers found the stream credible and both still saw problems with the summit and hit reactions. The staged infantry and cavalry are packed in a grid. The summit scene is a standing pose, and only the command scene and movement sequence include an actual hit. The audio checks below establish timing, direction and level."""
from pathlib import Path
from update_score import score
s=score(Path('through48.md').read_text(),49,'Projected contact and directional particles','5 / 5 / 6','5 / 5.5 / 4.5',['7 / 7','4 / 4','5 / 5','6 / 5','Unrated','6 / 6.5','7 / 5.5','7 / 6','8 / 7','8 / 7.5'])
s=score(s,50,'Softer contacts, closer camera and wet ford',GEM,CLA,SCORES)
s=s[:s.index('Round 48 has')]+INTRO+'\n\n'+s[s.index('[Hear the new march]'):]
s=s.replace('pass48/battle.png','pass50/battle.png').replace('8.5 / 7 in round 48',UI+' in round 50').replace('through45.md','through48.md').replace('shows ten runs','shows eleven runs').replace('walk38.log','walk50.log').replace('pass48.log','pass50.log')
s=s.replace('## Visible rock contact','''## Hoof shadows and visible reactions

[First trial](pass49/battle.png) · [Revised summit](pass50/battle.png) · [Stream before](pass48/hero.png) · [Stream now](pass50/hero.png)

In the first trial both reviewers scored grounding 4/10. Dark patches overlapped around the hooves. In the revision the shadow keeps a soft edge at the hoof and fades across the body. A depth sample projects the contact onto grass and stone. On slopes the hero patch follows the gradient, and each boot uses its final pose and the stone height. The patch still approximates occlusion and can darken low geometry.

The follow camera moved from 11.5 to 10.35 metres and from 33° to 30.5°. The ford now has a wider wet band on low stones and short waves downstream. The exposed edges of the summit stones share the hillside normal at their base. The placement of the troops on the hill is scripted.

A loss of health now triggers a short fan of particles at the affected unit, with dust at its feet. The pool allows 0, 6, 12 or 16 active reactions by detail setting. The [movement log](walk50.log) records six active reactions at 0.08 seconds. The [closer sequence](sequence.html) separates this effect from the command UI. These captures cannot measure input response, frame pacing or real gameplay difficulty.

## Visible rock contact''')
s=s.replace('audible.log','contacts50.log').replace('audible.gd','contacts50.gd').replace('2,032 checks','2,041 checks').replace('Graphics had 561','Graphics had 563').replace('motion 178','motion 185').replace('368 comparison','400 comparison').replace('90 movement','99 movement')
s=s.replace('(walkcheck38b.md) | 5 / 4 | 4 / 5 | 4 / 1 | 6 / 6 |','(walkcheck38b.md) | 5 / 4 | 4 / 5 | 4 / 1 | 6 / 6 |\n| Projected contacts · [Gemini](walkcheck50a.md) / [Claude](walkcheck50b.md) | '+WALK+' |')
Path('results.md').write_text(s)
