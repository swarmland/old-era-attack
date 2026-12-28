from pathlib import Path
import sys
g=sys.argv[1:]
assert len(g)==14
c='6 5.5 5 8 7 5 5 6 Unknown 7.5 5 7 8 7.5'.split()
s=Path('scores236.md').read_text().replace('p236','p243').replace('Mounted troops on slopes](incline.html)','Water comparison](brook.html)').replace('round 236.', 'round 243.').replace('8 from Gemini',g[3]+' from Gemini')
s=s.replace('No objective has two confirmed scores of 8.',sys.argv[0] if False else 'The target requires at least 8 from each reviewer on every objective.')
keys=['Camera and perspective','Weight and grounding','Hit feedback','Terrain and water','Spatial audio and footfalls','Construction','Impact marks','Atmosphere and lighting','Commands','Match ending']
issues=['The hero appears small in follow view','Weak contact cues for troops at the summit','Damage tags read better than physical reactions','Slope texture stretches and the water still looks flat at a distance','Separate motion, stereo and timing checks','Scaffolding and materials show the build stage','A flat scorch with a conspicuous ring','Warm sun and long shadows, even mist band','March path, waypoint and selection rings are clear','Clear outcome with limited celebration']
s=s[:s.index('| First person')]
for i,key in enumerate(['First person','Hero follow','Command']):
 s+=f'| {key} | {g[i]} | {c[i]} |\n'
s+='\n| Objective | Gemini | Claude | Evidence or remaining issue |\n|---|---|---|---|\n'
for i,key in enumerate(keys,4):
 s+=f'| {key} | {g[i]} | {c[i]} | {issues[i-4]} |\n'
Path('scores243.md').write_text(s)
