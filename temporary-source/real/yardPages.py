import re,sys,html
from pathlib import Path as P
n=int(sys.argv[1])
s=P('stances.html').read_text().replace('Hillside stance','Hall construction')
s=re.sub('<p>The same 16.*?</p>',"<p>Compare the same half-built armory and finished stable from three cameras. Look at the joints above the builder, the loft boards, the scaffold feet and the finished walls. Drag the divider or open a full frame.</p>",s)
s=re.sub('<option .*?</select>',f'<option value="{n}">Trial {n}</option><option value="289">Trial 289</option><option value="287">Trial 287</option></select>',s)
s=re.sub('<nav id="times">.*?</nav>', '<nav id="times" hidden><button hidden value="">Site</button></nav>',s)
s=s.replace("phase='crest'","phase=''").replace('const left=269','const left=284').replace('a=right%2?right:left','a=right===287?right:left')
s=s.replace('slopeAB','yardAB').replace("'incline'","'yard'").replace(' They compared all three crest views, hero on the bank and first person and hero during the march.',' Both reviewed all three views independently.')
P('yardReview.html').write_text(s)
t=P('teststances.cjs').read_text().replace('stances.html','yardReview.html').replace('[270]',str([287,289,n])).replace('!==18','!==12')
P('testyardReview.cjs').write_text(t)
