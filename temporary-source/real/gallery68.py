from pathlib import Path
from html import escape
s=Path('through63.html').read_text().replace('p63a.md','p68a.md').replace('p63b.md','p68b.md').replace("'pass63/'","'pass68/'").replace('selected value="pass61"','value="pass61"').replace('<option value="pass62">','<option selected value="pass63">Before contact sparks, work bay and directional tracks</option><option value="pass64">Before the scaffold changes</option><option value="pass65">Before the health trail and turf changes</option><option value="pass67">Before the heel dust change</option><option value="pass66">Before HUD layering</option><option value="pass62">').replace("if(key==='battle')btn.click()", "if(key==='orders')btn.click()")
s=s.replace('Round 63 tests the roadside gravel and brighter shadows. Choose round 61 to compare the roof and horse coats. Compare the falling mount on flat ground with the full impact in the simulation.', 'Round 68 adds directional dust to the health and order changes. The worksite has an open bay. The separate command encounter tests these changes in a running match.').replace('<nav></nav><p>','<nav></nav><p><a href="command.html">Watch the command encounter →</a> · ')
s=s.replace('Compare the roof on the right and the gravel in the foreground. The worker on the left is mid-build.', 'The lower rail used to cross the worker at chest height. Look for the open bay and airborne sawdust.').replace('Compare the light on the riders and the stagger on the right side of the group.', 'Look for the light segment showing recent damage and the glints around the six troops on the right.').replace('Compare the crater edge and hoofprints. The impact sequence shows the same event closer, using the game’s movement routine.', 'Compare the broken soil and the direction of the tracks. This sequence moves troops by script. The command encounter uses the simulation.')
p=Path('index.html')
rows=Path('results.md').read_text().split('| Objective |')[1].split('## Endings under')[0].strip().splitlines()[2:]
table=''
for row in rows:
 cells=row.strip('|').split('|')
 ratings=cells[-2].strip().split(' / ') if cells[-2].strip()!='Unrated' else ['—','—']
 table+='<tr>'+''.join('<td>'+escape(x.strip())+'</td>' for x in [cells[0],*ratings,cells[-1]])+'</tr>'
s=s[:s.index('<tbody>')+7]+table+s[s.index('</tbody>'):]
p.write_text(s)
s=Path('livefight.html').read_text().replace('Hero view','Command view').replace('One spell and four nearby troops.', 'A selected squad advances while a nearby wizard casts.').replace('The follow camera uses its default distance and the HUD is hidden.', 'The command camera shows the HUD throughout.')
s=s[:s.index('<label>Capture')]+s[s.index('<nav>'):]
s=s[:s.index('<img id="prior"')]+'''</section>
<p>Independent reviews · <a href="fieldcheck66a.md">Gemini</a> · <a href="fieldcheck66b.md">Claude</a></p>
'''+s[s.index('<input aria-label="Frame"'):]
s=s[:s.index('let prior=')]+s[s.index('function step'):]
s=s.replace("prior.src='livefight56/'+frames[i]+'.png';",'').replace("document.getElementById('version').value+'/'","'commandfight66/'").replace("document.getElementById('version').onchange=()=>step(+slider.value)",'').replace('step(8)','step(3)')

s=s.replace('<nav></nav>','''<label>Encounter <select id="trial" style="padding:9px;background:#1b2c2a;color:#f8e6bc">
<option value="68">Squad order with directional dust</option>
<option value="67">Squad order with original dust</option>
<option value="66">Direct orders to one shared point</option>
</select></label>
<nav></nav>''')
s=s.replace('let slider=', '''let trial=document.querySelector('#trial')
let requested=new URLSearchParams(location.search).get('trial')
if(['66','67','68'].includes(requested))trial.value=requested
trial.onchange=()=>step(+slider.value)
let slider=''').replace("function step(i){slider.value=i;", """function step(i){
document.querySelectorAll('a[href^=fieldcheck]').forEach((link,k)=>link.href='fieldcheck'+trial.value+(k?'b':'a')+'.md')
slider.value=i;""").replace("'commandfight66/'","'commandfight'+trial.value+'/'")
Path('command.html').write_text(s)
