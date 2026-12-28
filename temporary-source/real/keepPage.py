from pathlib import Path as P
import re
s=P('inclineRidge.html').read_text().replace('Riders on the summit','Castle courtyard')
s=re.sub('<p>The same formation.*?</p>','<p>Compare the stonework, the watch and the tiled compass at identical camera positions. Drag across a picture to inspect it. Each review covers both scenes in all three camera modes.</p>',s)
s=re.sub('<select .*?</select>', '<select id="version" aria-label="Build"><option value="350">Full comparison · 350</option><option value="349">Wear and watch · 349</option><option value="348">Mosaic and windows · 348</option></select>',s)
s=re.sub('<nav id="times">.*?</nav>','<nav id="times"><button value="yard">Courtyard</button><button value="wall">Wall</button></nav>',s)
s=re.sub('<section .*?</section>','<section><h2>Three passes</h2><p>348 introduces the shutters, leaded glazing, tiled compass and weathered parapets. In 349 the grout fades at distance, weathering follows sheltered stone, and sentries stand closer to player height. 350 extends the tilework to the gate and adjusts staining at ledges. Use <a href="index.html">all scenes</a> to compare the full change in command view.</p></section>',s,flags=re.S)
s=re.sub(' const right=Number.*?;',""" const right=Number(n),left=right===349?348:347,a=right===348?347:right;""",s)
s=s.replace("'gradeAB'+n","'keepAB'+n").replace("'incline'+","'bastion'+").replace("phase='crest'","phase='yard'")
P('keep.html').write_text(s)
