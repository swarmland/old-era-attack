from pathlib import Path as P
import re
s=P('inclineRidge.html').read_text().replace('Riders on the summit','Fire strike and aftermath')
s=re.sub('<p>The same formation.*?</p>','<p>One spell and three camera modes. Drag to compare sparks and displaced soil. Each run uses the same simulation ticks. Reviewers compared the hit and the scar. Smoke is included for context.</p>',s)
s=re.sub('<select .*?</select>', '<select id="version" aria-label="Build"><option value="324">Latest · 324</option><option value="323">Second pass · 323</option><option value="322">First pass · 322</option></select>',s)
s=re.sub('<nav id="times">.*?</nav>','<nav id="times"><button value="hit">Impact · 0.70 s</button><button value="smoke">Smoke · 1.85 s</button><button value="scar">Scorch · 3.80 s</button></nav>',s)
s=re.sub('<section .*?</section>','''<section><h2>Inside a crowded formation</h2><p>The <a href="index.html">eight-scene comparison</a> shows a separate staged strike with grouped health labels and the ground after the troops move. The sequence above uses a real spell command, with the defeated fighters left at the point of impact.</p></section>''',s,flags=re.S)
s=re.sub(' const right=Number.*?;',""" const right=Number(n),left=321,a=right===323?323:321;""",s)
s=s.replace("'gradeAB'+n","'burnAB'+n").replace("'incline'+left","'strike'+left").replace("'incline'+right","'strike'+right").replace("phase='crest'","phase='hit'")
P('fire.html').write_text(s)
