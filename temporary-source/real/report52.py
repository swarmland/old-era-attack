from pathlib import Path
from update_score import score
from data52 import walk,match,shutdown
s=score(Path('through50.md').read_text(),52,'Stagger, charred soil and sky fill','6 / 6 / 6','5 / 5 / 6',['7 / 7','5 / 5','5 / 4','7 / 6','Unrated','7 / 7','7 / 5','7 / 7','8 / 7','8 / 7'])
s=s[:s.index('Round 50 reached')]+'''Round 52 has no confirmed pair of 8s. The HUD and ending remain the closest. The static ending scored 8 / 8 in round 50. Both reviewers still find the summit unconvincing and the hit response hard to see. A scripted crowd is a useful stress test, but it cannot show how troops choose to fight. A [separate encounter](livefight.html) uses the full match simulation in the default follow camera. It is shown alongside the earlier staged checks.

'''+s[s.index('[Hear the new march]'):]
s=s.replace('pass50/battle.png)','pass52/battle.png)',1).replace('8 / 7 in round 50','8 / 7 in round 52').replace('through48.md','through50.md').replace('shows eleven runs','shows thirteen runs').replace('[latest capture](walk50.log)','[latest capture](walk52.log)').replace('[gameplay run](pass50.log) and [movement run](walk50.log)','[gameplay run](pass52.log) and [movement run](walk52.log)')
s=s.replace('## Independent sequence checks','''## A spell during a simulated fight

[Inspect nine frames](livefight.html) · [Game log](livefight52.log) · [Setup](livefight52.gd) · [Gemini](fightcheck52a.md) · [Claude](fightcheck52b.md)

The initial positions of four nearby units were staged. The wizard issued one spell command. The game then ran its normal 20 Hz match loop through 3.95 seconds. The HUD was hidden. At 0.65 seconds cavalry health reached zero, the nearby infantry unit had 25 health left and the allied soldier had 81. At 1.15 seconds the infantry unit was still alive. By 1.60 seconds it had fallen. The reviewers saw the images separately, without these health values.

'''+match+'\n\n'+shutdown+'''

## Independent sequence checks''')
s=s.replace('(walkcheck50b.md) | 6 / 6 | 5 / 5 | 4 / 3 | 6 / 6 |','''(walkcheck50b.md) | 6 / 6 | 5 / 5 | 4 / 3 | 6 / 6 |
| Deeper catch · [Gemini](walkcheck51a.md) / [Claude](walkcheck51b.md) | 6 / 4 | 5 / 5 | 4 / 3 | 6 / 5 |
| Less ash, sky fill · [Gemini](walkcheck52a.md) / [Claude](walkcheck52b.md) | '''+walk+' |')
s=s.replace('The reviewers disagreed about the prints.', 'In an earlier round the reviewers disagreed about the prints.')
s=s.replace('## Hoof shadows and visible reactions','''## Heavy impacts and recovery

Infantry now drop the pelvis and fold the trailing knee on a major hit. A short delay based on each unit’s ID spreads the landings out. A rearing mount holds direction through the rear hoof plant. The visual response temporarily slows tracking of the next movement order. The simulation position and damage are unchanged. Very close ranks can still obscure the pose. The [first trial](walk51/char.png) removed residual green from the crater, but both reviewers saw a pale halo. The [revision](walk52/char.png) softens the ash, lifts deep shadows in command view and retains the broken rim.

The [summit](pass52/battle.png) replaces paving with gravel and exposed bedrock on steep slopes. The [first-person view](pass52/first.png) uses transmitted light through thin outer foliage. The geometry of the crowns remains a visible limitation.

## Hoof shadows and visible reactions''')
s=s.replace('contacts50.log','contacts52.log').replace('contacts50.gd','contacts52.gd').replace('The command run used distant batches.', 'The command run used distant batches. A second trial inflicted a heavy hit during the march. Both units stopped emitting steps at peak compression and each produced three new contacts during recovery in all three views.').replace('2,041 checks','2,048 checks').replace('motion 185','motion 192').replace('400 comparison','416 comparison').replace('99 movement','117 movement').replace('54 mounted fall frames.', '54 mounted fall frames, plus eighteen frames of the simulated fight.')
Path('results.md').write_text(s)
