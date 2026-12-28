import re
from pathlib import Path as P
def page(name,title,description,choices,phases,notes,job,prefix,order):
 s=P('inclineRidge.html').read_text().replace('Riders on the summit',title)
 s=re.sub('<p>The same formation.*?</p>','<p>'+description+'</p>',s)
 options=''.join(f'<option value="{n}">{desc} · {n}</option>' for n,desc in choices)
 s=re.sub('<select .*?</select>', '<select id="version" aria-label="Build">'+options+'</select>',s)
 times=''.join(f'<button value="{phase}">{desc}</button>' for phase,desc in phases)
 s=re.sub('<nav id="times">.*?</nav>','<nav id="times">'+times+'</nav>',s)
 s=re.sub('<section .*?</section>','<section><h2>What changed</h2><p>'+notes+'</p></section>',s,flags=re.S)
 s=re.sub(' const right=Number.*?;',f' const right=Number(n),{order};',s)
 s=s.replace("'gradeAB'+n",f"'{job}'+n").replace("'incline'+",f"'{prefix}'+").replace("phase='crest'",f"phase='{phases[0][0]}'")
 P(name+'.html').write_text(s)
page('shade','Footing on the summit','Drag the divider across the same encounter. Both reviewers saw the crest and march. The bank is an extra view of the same formation.',[(362,'Muzzle clearance'),(358,'Adjusted cloth and shadows'),(355,'Unit contact'),(353,'Resting pose'),(352,'Lighting trial')],[('crest','Crest'),('bank','Bank'),('march','March')],'The first two trials traced short shadows across the screen. The later ones keep shading near the boots and hooves. 362 reduces the crouch and adjusts the lead horse near the boulder. Compare the white heraldry, the bend of the knees, and the shadow under the hero. <a href="ward.html">See the shield test</a>.','shadeAB','incline','left=350,a=[353,358].includes(right)?right:left')
page('ward','Sword and shield','Two strikes from the same duel. The first follows a short approach. The second starts from rest. Drag to check the blade tip, shield and sparks.',[(362,'Closer guard'),(360,'Angled guard'),(359,'Wrist reset'),(358,'Shield reach')],[('approach','First strike'),('guard','Second strike')],'The defender brings the shield up to meet an incoming frontal thrust. 359 resets the wrist before each new pose. 360 angles the shield, braces the knees and anchors sparks to the shield. 362 extends the sword thrust to meet the shield closer to the chest. The same pair is shown in each image. The <a href="aim362.log">36-pair test</a> samples different resting poses.','wardAB','parry','left=355,a=[359,362].includes(right)?left:right')
