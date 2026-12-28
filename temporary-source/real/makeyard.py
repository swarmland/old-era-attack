from pathlib import Path
s=Path('earth.html').read_text().replace('Scorched ground','Building a hall').replace("phase='hot'","phase='early'").replace(":'first';",":'hero';")
s=s[:s.index('<p>Drag')]+'''<p>Drag to compare the same worksite at two stages. Select a trial to see exactly what the reviewers compared. The left side is the earlier version and the right side is the experiment.</p>
'''+s[s.index('<div class="controls">'):]
s=s[:s.index('<select')]+'''<select id="version" aria-label="Trial"><option value="155" selected>Original vs current</option><option value="150">Orange soil · Rejected</option><option value="151">Muted ground and clear grass</option><option value="152">Supports and mixing box vs original</option><option value="153">Delayed banners and deliveries</option><option value="154">Wheel marks and finer dust</option></select>
<nav id="times"><button value="early">18% · First lift</button><button value="mid">51% · Rafters</button></nav>
'''+s[s.index('</div>\n<div class="readout"'):]
s=s[:s.index(' const live')]+''' const n=el('version').value;
 const [left,right,a]=({150:[149,150,150],151:[150,151,150],152:[149,152,152],153:[152,153,152],154:[153,154,154],155:[149,154,149]})[n];
 const b=a===left?right:left;
 el('left').textContent='Earlier · '+left;
 el('right').textContent='Trial · '+right;
 el('note').textContent='The reviewers saw A ('+a+') and B ('+b+'). Both saw the same six views per version.';
 times.forEach(btn=>btn.setAttribute('aria-pressed',btn.value===phase));
 for(let id of ['a','b'])el(id).href='yardreview'+n+id+'.md';
 buttons.forEach(btn=>btn.setAttribute('aria-pressed',btn.value===view));
 el('before').src=el('left').href='yard'+left+'/'+view+phase+'.png';
 el('after').src=el('right').href='yard'+right+'/'+view+phase+'.png';
'''+s[s.index(' slide()\n}'):]
Path('yard.html').write_text(s)
p=Path('testearth.cjs').read_text().replace('earth.html','yard.html').replace('[144,145,146,147,148]','[150,151,152,153,154,155]').replace("return [set.size,'images verified']","if(set.size!==36)throw Error('images '+set.size);return [set.size,'images verified']")
Path('testyard.cjs').write_text(p)
