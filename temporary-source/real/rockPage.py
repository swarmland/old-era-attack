from pathlib import Path as P
import re
s=P('inclineRidge.html').read_text().replace('Riders on the summit','Stone and turf on the summit')
s=re.sub('<p>The same formation.*?</p>','<p>Drag the divider to compare the same formation on two slopes. Both reviewers saw the crest and bank. March shows what happens after 0.72 seconds of movement.</p>',s)
s=re.sub('<select .*?</select>', '<select id="version" aria-label="Build"><option value="328">Roots and shadows · 328</option><option value="326">Verge trial · 326</option><option value="325">Deep fractures · 325</option></select>',s)
s=re.sub('<section .*?</section>','''<section><h2>Reading the comparison</h2><p>Watch the lit face of the stone below the boots in first person and the join between the grey rock and green field in command view. Trial 326 lacked the turf normal map. Round 328 corrects that binding and adds height-aware grass and contact shadows. The <a href="index.html">eight-scene comparison</a> includes the broader assessment.</p></section>''',s,flags=re.S)
s=re.sub(' const right=Number.*?;',""" const right=Number(n),left=324,a=right===326?326:324;""",s)
s=s.replace("'gradeAB'+n","'rockAB'+n")
P('rock.html').write_text(s)
