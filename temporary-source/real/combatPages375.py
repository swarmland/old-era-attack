from pathlib import Path as P
import sys
exec(P('shadePages.py').read_text().split("page('shade'")[0])
last=int(sys.argv[1])
choices=[(375,'Ember light and broken bank'),(370,'Dark soil')]
page('contact'+str(last),'A fire strike in three views','The simulation runs the same spell against a mounted unit. Drag to compare the smoke and cooling earth. The independent reviews used the smoke and scorch frames.',choices,[('smoke','Smoke'),('scar','Scorch'),('hit','Strike'),('fall','Reaction'),('before','Before')],'In the command view, smoke spreads downwind and the hottest cracks occupy less of the impact. 375 also uses a spare light for the hot soil in close views. <a href="losses'+str(last)+'.html">Follow a second strike for 25 seconds</a>.','spellAB','strike','left=369,a=right===375?right:left')
p=P(f'contact{last}.html')
s=p.read_text().replace(":'hero';",":'army';").replace("el('note').textContent='The reviewers saw", "el('note').textContent=!['smoke','scar'].includes(phase)?'Extra frame outside the independent comparison.':'The reviewers saw")
p.write_text(s)
choices=[(375,'Separated labels and pointers'),(372,'Count restored'),(370,'Floating text')]
page('losses'+str(last),'Damage and recovery','Compare one staged command-view strike from the first hit to the return of the grass. The units move away to reveal the surface.',choices,[('orders','Impact'),('after','2 seconds'),('elapsed5','5 seconds'),('elapsed12','12 seconds'),('elapsed25','25 seconds')],'370 used a multiplier on bare text. 372 restored explicit counts after both reviewers found the multiplier ambiguous. 375 spaces adjacent reports apart and points to the leading health bar. <a href="contact'+str(last)+'.html">Compare three camera views</a>.','rankAB','residue','left=369,a=right===372?left:right')
p=P(f'losses{last}.html')
s=p.read_text().replace(":'hero';",":'';")
s=re.sub('<nav id="views">.*?</nav>','<nav id="views"></nav>',s)
s=s.replace('value="50" aria-label="Original image coverage"','value="43" aria-label="Original image coverage"')
p.write_text(s)

page('guard375','Blocking a sword strike','Both soldiers use the same attack timing. Drag to compare the contact frame after an approach and again from rest.',[(375,'Short glints and shield recoil'),(371,'Narrow guard')],[('approach','Approach'),('guard','From rest')],'The shield yields after the contact frame and the sparks follow the incoming blade. The overhead view preserves the larger flash so it can be seen from a distance. <a href="blade375.log">Contact measurements at three simulation rates</a>.','wardAB','parry','left=362,a=right===371?right:left')
