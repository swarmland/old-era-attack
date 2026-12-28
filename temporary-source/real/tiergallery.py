from pathlib import Path
s=Path('leaves.html').read_text().replace('Broadleaf trees','Quality presets').replace('march219.html">March','leaves.html">Trees')
s=s[:s.index('<p>')]+'''<p>Compare any lower setting on the left against Ultra on the right. Each camera started on Potato and switched through the four presets. Grass, shadows and render scale also change.</p>'''+s[s.index('<div class="controls">'):]
s=s[:s.index('<option')]+'''<option value="0">Potato</option><option value="1">Balanced</option><option value="2">High</option></select>'''+s[s.index('</div>\n<div class="readout">'):]
s=s.replace('<a id="a">Gemini</a><a id="b">Claude</a>','<a href="gradeTiers222.log">Run log</a>')
s=s[:s.index('let phase=')]+'''el('version').onchange=render;
function render(){
 const n=el('version').value;
 el('left').textContent=el('version').selectedOptions[0].textContent;
 el('right').textContent='Ultra';
 buttons.forEach(btn=>btn.setAttribute('aria-pressed',btn.value===view));
 el('before').src=el('left').href='gradeTiers222/'+view+'wood'+n+'.png';
 el('after').src=el('right').href='gradeTiers222/'+view+'wood3.png';
 slide()
}
'''+s[s.index('buttons.forEach(btn=>btn.onclick'):]
Path('tiers222.html').write_text(s)
g=Path('leaves.html').read_text().replace('march219.html">March','tiers222.html">Presets')
Path('leaves.html').write_text(g)
t=Path('testleaves.cjs').read_text().replace('leaves.html','tiers222.html').replace('[220, 221, 222]','[0,1,2]').replace('!==30','!==12')
t=t[:t.index(' for(let t of')]+ ' {\n'+t[t.index(' for(let n of'):]
Path('testtiers.cjs').write_text(t)
