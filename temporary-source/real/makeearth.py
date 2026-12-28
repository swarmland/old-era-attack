from pathlib import Path
s=Path('ranks.html').read_text().replace('Squad movement','Scorched ground').replace('Selected formation','Updated').replace("'hero';","'first';")
s=s[:s.index('<p>Eight')] + '''<p>Drag to compare the original on the left with the selected version on the right. The first two frames show a single impact in isolation. The last two follow troops in combat.</p>
''' + s[s.index('<div class="controls">'):]
s=s[:s.index('<select')] + '''<select id="version" aria-label="Ground treatment"><option value="144">Soil and embers</option><option value="145">Fallen clumps</option><option value="146">Wider scorch</option><option value="147" selected>Lower rim and smoke · Current</option><option value="148">Larger rubble · Rejected</option></select>
<nav id="times"><button value="hot">1.75 s · Hot</button><button value="cold">6 s · Cold</button><button value="fall">Combat · 0.95 s</button><button value="clash">Combat · 2.45 s</button></nav>
</div>
''' + s[s.index('<div class="readout">'):]
s=s.replace("phase='rest'","phase='hot'")
s=s[:s.index(" const number=")]+''' const live=['fall','clash'].includes(phase);
 for(let opt of el('version').options)opt.disabled=live&&!['146','147','148'].includes(opt.value);
 if(live && el('version').selectedOptions[0].disabled)el('version').value='147';
 const number=el('version').value;
 const dir=live?'crossview':'earth';
 el('note').textContent=live?(number==='146'?'Combat compares A (original) with B (wider scorch).':number==='147'?'Combat compares A (lower rim and smoke) with B (original).':'Combat compares A (inner light and rubble) with B (original).'):({144:'A is soil and embers. B is the original.',145:'A is soil and embers. B adds fallen clumps.',146:'A adds wider scorch. B is fallen clumps.',147:'A is wider scorch. B lowers the rim and adds smoke.',148:'A is inner light and rubble. B is lower rim and smoke.'}[number])+' Reviewers saw consecutive versions. The left side here always shows the original.';
''' +s[s.index(' times.forEach(btn=>btn.setAttribute'):]
s=s.replace("'rankcheck'+number","(live?'aftermath':'earthreview')+number").replace("'ranks101/'","dir+'143/'").replace("'ranks'+number","dir+number")
Path('earth.html').write_text(s)
Path('index.html').write_text(Path('through142.html').read_text().replace('<nav></nav><p>','<nav></nav><p><a href="earth.html">Scorched ground</a> · '))
