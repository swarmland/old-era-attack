from pathlib import Path
import sys
g=sys.argv[1:15]
c=sys.argv[15:]
assert len(g)==len(c)==14
s=Path('scores258.md').read_text().replace('p258','p268').replace('Slope comparison](footing.html)','Hillside formations](bank.html)').replace('#summit-and-movement','#formation-motion-and-sound').replace('round 258.', 'round 268.').replace('8 from Gemini and 7.5 from Claude',g[3]+' from Gemini and '+c[3]+' from Claude')
keys=['Camera and perspective','Weight and grounding','Hit feedback','Terrain and water','Spatial audio and footfalls','Construction','Impact marks','Atmosphere and lighting','Commands','Match ending']
issues=['Natural close framing, compressed scale overhead','Crowding on the summit still obscures contact','Fire and damage labels visible, hit timing needs motion evidence','Path detail stronger than the pond edge','Stereo direction, attenuation and footfall timing tested separately','Scaffold, timber and stone show the build stage','Scattered heat is easier to see than the displaced soil','Long shadows and haze, distant peaks lose detail','Clear path and formation, clustered tags','Clear hierarchy, staged ending lacks a strong victory moment']
s=s[:s.index('| First person')]
for i,key in enumerate(['First person','Hero follow','Command']):
 s+=f'| {key} | {g[i]} | {c[i]} |\n'
s+='\n| Objective | Gemini | Claude | Evidence or remaining issue |\n|---|---|---|---|\n'
for i,key in enumerate(keys,4):
 s+=f'| {key} | {g[i]} | {c[i]} | {issues[i-4]} |\n'
Path('scores268.md').write_text(s)
