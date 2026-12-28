from pathlib import Path
import re
s=Path('stance.html').read_text().replace('selected value="177">','selected value="179">Latest stance</option><option value="178">Before hoof correction</option><option value="177">').replace('177:[169,177,177]','177:[169,177,177],178:[169,178,169],179:[169,179,179]').replace('in trial 177','from trial 177')
Path('rider.html').write_text(s)
s=Path('teststance.cjs').read_text().replace('stance.html','rider.html').replace('175,176,177]','175,176,177,178,179]').replace('size!==20','size!==28')
Path('testrider.cjs').write_text(s)
s=Path('slopes.html').read_text().replace('stance.html','rider.html')
Path('slopes.html').write_text(s)
s=Path('report169.py').read_text()
s=s[:s.index("old=read")]+'''old=read('through169.md')
header=old[:old.index('## All ten objectives')].replace('through157.md','through169.md').replace('[Summit comparison](ground.html)','[Horse stance](rider.html) · [Summit comparison](slopes.html)')
scores=read('scores179.md')
Path('results.md').write_text(header+scores+'\\n'+read('notes179.md')+'\\n## Previous broad comparison\\n\\n'+old[old.index('[Gemini](p169a.md)'):])
g=read('through169.html').replace('href="ground.html">Summit comparison','href="rider.html">Horse stance</a> · <a href="slopes.html">Summit comparison').replace('pass169/','pass179/').replace('p169a.md','p179a.md').replace('p169b.md','p179b.md').replace('Round 169','Round 179').replace('selected value="pass157"','selected value="pass169">Before joint and canopy changes</option><option value="pass175">First loaded stance</option><option value="pass177">Reduced bend</option><option value="pass157"').replace('Compare the framing, the grade beneath the horses and the edge where the rock meets the road.', 'Look at the legs of the grey horse on the left, the shadows under the riders and the stone surface. Open Horse stance above to compare individual joints.')
''' + s[s.index('rows='):]
Path('report179.py').write_text(s)
s=Path('verify169.py').read_text().replace('final169','final179').replace('[166,168,169]','[175,177,179]')
s=s[:s.index('for n,a,b')]+'''for n,a,b in [(175,175,169),(176,169,176),(177,177,169),(178,169,178),(179,179,169)]:
 prefix='side' if n<177 else 'profile'
 for tag,r in [('A',a),('B',b)]:
  assert len(events(prefix,r))==4
  for key in ['climb','descent','level','cross']:
   src=Path(prefix+str(r),key+'.png')
   for dest in ['spair'+str(n),'sidecheck'+str(n)+'a','sidecheck'+str(n)+'b']:
    assert src.read_bytes()==Path(dest,tag+src.name).read_bytes()
 for label in ['a','b']:assert Path(f'sidecheck{n}{label}.md').stat().st_size>300
 print('Side',n,'verified A',a,'B',b)
for n,a,b in [(170,167,170),(171,171,167),(172,171,172),(173,173,167),(174,173,174)]:
''' + s[s.index(" assert len(events('grade'"):]
Path('verify179.py').write_text(s)
