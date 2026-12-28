from pathlib import Path
from update_score import score
import data82 as earlier
from data83 import *
s=score(Path('through79.md').read_text(),82,'Reactions and weathered outcrops',earlier.gem,earlier.cla,earlier.vals)
s=score(s,83,'Boot pressure and stride',gem,cla,vals)
s=s[:s.index('Round 79 still falls short')]+intro+'\n\n'+Path('review83.md').read_text()+rows+"""

The [wide native replay](native82.log) and [browser replay](crossview82.log) agreed on time, health, effects, marks and whether each subject was rendered individually. At 0.55 s the rider and guard were both drawn as part of a group. At 0.95 s the rider was falling independently. At 1.55 s both were individual falling models. This fixes the disappearance but reviewers still found individual reactions hard to follow at that distance.

In [round 80](crossview80.log) the horse continued its rise with a pivot under the hind feet. The rider moved too far towards the frame edge. [Round 81](crossview81.log) reduced the angle and added a response to nearby visible blasts. The king raises his free arm and nearby troops duck. The movement was subtle enough that Claude still described the king as stationary. Round 82 broke up the rounded stone profile and projected rock texture from three axes.

The [current native replay](native83.log) and [current WebGL capture](crossview83.log) agreed on all nine samples of time, health, effects and marks at the original camera distances. WebGL still logged a worker allocation error at shutdown after saving the last image. Native runs finished without the worker error. The headless Mac build logged a system certificate warning. The WebGL dummy audio driver cannot play samples, so the audio evidence comes from separate native captures.

## Running foot contact

[Before](boot82.log) · [After](boot83.log) · [Regression checks](final83/motion.log) · [Test setup](boot83.gd)

A reviewer flagged a possible floating soldier in [hero follow](crossview81/heroclash.png). I sampled the lowest skinned boot vertex at 64 phases of the running clip on level ground. The maximum height is the peak clearance of the lower boot, so both feet can be in the air. Round 83 keeps the short airborne interval and anchors contact shadows to the moving boots in the existing shadow batch. Counts use the logs rounded to millimetres.

| Model | Max clearance before → after | Phases within 3.5 cm before → after | Deepest penetration after |
|---|---|---|---|
| Soldier | 19.6 → 11.3 cm | 25 → 54 | 1.5 cm |
| Archer | 18.3 → 10.0 cm | 24 → 56 | 1.3 cm |

## Cost and repeatability

[First run](bench83.log) · [Repeat](bench83b.log) · [Previous](bench79.log)

The two Ultra headless runs gave first person, hero follow and overhead CPU update p95 times of 6.858 / 5.265 / 8.406 ms and 4.032 / 3.369 / 7.817 ms. The previous run recorded 3.754 / 3.160 / 7.423 ms. Both new runs were slower. Load varied between runs and GPU cost was not measured. All three simulation hashes remained 1632432078, 1156767452 and 410289714.

"""+s[s.index('## The visible hoof against the surface'):]
s=s.replace('8 / 7 in round 79.',ui+' in round 83.').replace('2,153 checks. Graphics had 605','2,181 checks. Graphics had 615').replace('motion 204','motion 222').replace('736 comparison','768 comparison').replace('pass79.log','pass83.log')
for prefix in ['contacts','march','fast','check']:
 for ext in ['gd','wav','log','txt','py']:
  s=s.replace(prefix+'72.'+ext,prefix+'83.'+ext)
s=s.replace('14.84 dB','15.38 dB')
Path('results.md').write_text(s)
