from pathlib import Path as P
s=P('paving.html').read_text().replace('<option value="276">','<option value="277">Trial 277 · Clear view</option><option value="276">').replace('const left=274','const left=n==="277"?"Old277":274').replace("'Earlier · '+left","n==='277'?'Earlier stone · raised camera':'Earlier · '+left").replace(' times.forEach(btn=>btn.setAttribute',""" if(view==='hero'&&phase==='wood') el('note').textContent+=n==='277'?' Both use the corrected camera. Choose trial 276 for the original obstruction.':' Neither reviewer could see the paving behind the wall.';
 times.forEach(btn=>btn.setAttribute""")
P('paving.html').write_text(s)
P('testpaving.cjs').write_text(P('testpaving.cjs').read_text().replace('[276]','[276,277]').replace('!==12','!==24'))
s=P('verifytiles.py').read_text()
a=s[s.index("assert events('slabs'"):s.index("for n in [274,275,276]")]
P('verifycourt.py').write_text(s.replace('for n in [274,275,276]:',a.replace('276','277').replace('274',"'Old277'").replace("('A','Old277'),('B',277)","('A',277),('B','Old277')")+'for n in [274,275,276,277]:'))
P('reportcourt.py').write_text(P('reporttiles.py').read_text().replace('Alternate tree shapes</option>','Alternate tree shapes</option><option value="pass276">Paving trial</option>'))
P('scorecourt.py').write_text(P('scoretiles.py').read_text().replace('276','277'))
s=P('notes276.md').read_text().replace('276','277').replace('## Motion and audio verification','''Both reviewers preferred the first paving revision in all five visible pairs. The sixth pair revealed a blocked hero camera. [Gemini](slabAB276a.md) and [Claude](slabAB276b.md) flagged the obstruction independently. The [earlier camera](slabs276/herowood.png) looked at the wall. The [new camera](slabs277/herowood.png) looks over it. Both sides of trial 277 use this change. [Overall Gemini review of 276](p276a.md) · [Overall Claude review of 276](p276b.md).

The hero camera checks the two permanent cross walls near each castle and eases higher to clear their inner edges. The [map tests](final277/map.log) exercise both teams and the return to level terrain. Temporary walls and other buildings remain separate cases.

## Motion and audio verification''')
P('notes277.md').write_text(s)
