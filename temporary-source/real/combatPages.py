from pathlib import Path as P
import sys
exec(P('shadePages.py').read_text().split("page('shade'")[0])
last=int(sys.argv[1])
choices=[(370,'Floating losses and ember bed')]
page('contact'+str(last),'A fire strike in three views','The simulation runs the same spell against a mounted unit. Drag to compare the smoke and cooling earth. The independent reviews used the smoke and scorch frames.',choices,[('smoke','Smoke'),('scar','Scorch'),('hit','Strike'),('fall','Reaction'),('before','Before')],'In the command view, smoke spreads downwind and the hottest cracks occupy less of the impact. The first-person and follow cameras check how the same effect holds up close. <a href="losses'+str(last)+'.html">Follow a second strike for 25 seconds</a>.','spellAB','strike','left=369,a=left')
p=P(f'contact{last}.html')
s=p.read_text().replace(":'hero';",":'army';").replace("el('note').textContent='The reviewers saw", "el('note').textContent=!['smoke','scar'].includes(phase)?'Extra frame outside the independent comparison.':'The reviewers saw")
p.write_text(s)
page('losses'+str(last),'Damage and recovery','Compare one staged command-view strike from the first hit to the return of the grass. The units move away to reveal the surface.',choices,[('orders','Impact'),('after','2 seconds'),('elapsed5','5 seconds'),('elapsed12','12 seconds'),('elapsed25','25 seconds')],'The number after × counts the troops receiving the same loss. Each caption rises above the struck group. <a href="contact'+str(last)+'.html">Compare three camera views</a>.','rankAB','residue','left=369,a=right')
p=P(f'losses{last}.html')
s=p.read_text().replace(":'hero';",":'';")
s=re.sub('<nav id="views">.*?</nav>','<nav id="views"></nav>',s)
s=s.replace('value="50" aria-label="Original image coverage"','value="43" aria-label="Original image coverage"')
p.write_text(s)
