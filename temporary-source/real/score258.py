from pathlib import Path
import sys
g=sys.argv[1:]
assert len(g)==14
c='6 6.5 5.5 7.5 7 6 4 7 Unknown 8 5 7 7.5 7'.split()
s=Path('scores243.md').read_text().replace('p243','p258').replace('Water comparison](brook.html)','Slope comparison](footing.html)').replace('Motion and stereo](#motion-and-sound-in-round-236)','Motion and stereo](#summit-and-movement)').replace('round 243.', 'round 258.').replace('8 from Gemini and 8 from Claude',g[3]+' from Gemini and 7.5 from Claude')
keys=['Camera and perspective','Weight and grounding','Hit feedback','Terrain and water','Spatial audio and footfalls','Construction','Impact marks','Atmosphere and lighting','Commands','Match ending']
issues=['Clear close framing, compressed scale overhead','Crowding on the summit still obscures contact','Damage preview reads, reaction and timing need motion evidence','Water and paths are stronger than the summit edge','Stereo direction, attenuation and footfall timing tested separately','Scaffold, timber and stone show the build stage','Little depth or visible debris around the scorch','Long shadows and haze, distant peaks lose detail','Clear path and formation, clustered tags','Clear hierarchy, staged ending lacks a strong victory moment']
s=s[:s.index('| First person')]
for i,key in enumerate(['First person','Hero follow','Command']):
 s+=f'| {key} | {g[i]} | {c[i]} |\n'
s+='\n| Objective | Gemini | Claude | Evidence or remaining issue |\n|---|---|---|---|\n'
for i,key in enumerate(keys,4):
 s+=f'| {key} | {g[i]} | {c[i]} | {issues[i-4]} |\n'
Path('scores258.md').write_text(s)
