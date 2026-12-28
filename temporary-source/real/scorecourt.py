from pathlib import Path
import sys
g=sys.argv[1:15]
c=sys.argv[15:]
assert len(g)==len(c)==14
s=Path('scores258.md').read_text().replace('p258','p277').replace('Slope comparison](footing.html)','Woodland](wood.html)').replace('#summit-and-movement','#woodland-checks').replace('round 258.', 'round 277.').replace('8 from Gemini and 7.5 from Claude',g[3]+' from Gemini and '+c[3]+' from Claude')
keys=['Camera and perspective','Weight and grounding','Hit feedback','Terrain and water','Spatial audio and footfalls','Construction','Impact marks','Atmosphere and lighting','Commands','Match ending']
issues=['Improved courtyard sight line, crowded summit','Crowding on the summit still obscures contact','Flash and damage labels are clear, recoil is hard to see','Road reads clearly, pond lacks depth and the summit edge is abrupt','Stereo direction, attenuation and footfall timing tested separately','Scaffold, timber and stone show the build stage','Scorch persists but the rim and debris blend into the ground','Long shadows, bright fog flattens the horizon','Clear path and formation, clustered tags','Clear hierarchy, staged ending lacks a strong victory moment']
s=s[:s.index('| First person')]
for i,key in enumerate(['First person','Hero follow','Command']):
 s+=f'| {key} | {g[i]} | {c[i]} |\n'
s+='\n| Objective | Gemini | Claude | Evidence or remaining issue |\n|---|---|---|---|\n'
for i,key in enumerate(keys,4):
 s+=f'| {key} | {g[i]} | {c[i]} | {issues[i-4]} |\n'
Path('scores277.md').write_text(s)
