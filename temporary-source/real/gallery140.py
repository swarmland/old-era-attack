from pathlib import Path
s=Path('orders135.html').read_text()
s=s[:s.index('<p>')]+'''<p>Drag the divider to compare the previous build on the left with the new version on the right. Follow the selected soldiers from their march through the fall. Select a review to see the same two versions each reviewer saw.</p>
''' + s[s.index('<div class="controls">'):]
s=s.replace('</select></div>', '''</select><select aria-label="Review" id="trial"><option selected value="141">All changes · 135 to 140</option><option value="140">Loss labels and fall markers</option><option value="139">Surviving units and waypoint</option><option value="138">Shared orders and losses</option><option value="137">Health bar placement</option><option value="136">Selection tray</option></select></div>''')
s=s.replace('href="ordersreview135a.md"','id="gemini"').replace('href="ordersreview135b.md"','id="claude"')
s=s.replace("function render(){", """const trials={141:[135,140,'A'],140:[139,140,'B'],139:[138,139,'A'],138:[137,138,'B'],137:[135,137,'A'],136:[135,136,'B']};
function render(){
 let n=el('trial').value,[a,b,label]=trials[n]
 el('gemini').href='ordersreview'+n+'a.md'
 el('claude').href='ordersreview'+n+'b.md'
 el('left').textContent='Round '+a+' · '+label
 el('right').textContent='Round '+b+' · '+(label==='A'?'B':'A')
""").replace("'crossview134/'","'crossview'+a+'/'").replace("'crossview135/'","'crossview'+b+'/'").replace("el('time').onchange=render;","el('time').onchange=render;el('trial').onchange=render;")
Path('orders140.html').write_text(s)
s=Path('test135.cjs').read_text().replace('orders135.html','orders140.html').replace(' for(let opt of choice.options){',''' let trial=document.getElementById("trial")
 for(let option of trial.options){
 trial.value=option.value;trial.dispatchEvent(new Event('change'))
 let n=Number(option.value)
 let old=n===141||n===137?135:n-1
 for(let opt of choice.options){''').replace("?'134':'135'","?old:Math.min(n,140)").replace(' let slider=', ' }\n let slider=').replace('seen.size!==8','seen.size!==24')
Path('test140.cjs').write_text(s)
s=Path('before136/index.html').read_text().replace('selected value="pass125"', 'value="pass125"').replace('<select id="baseline">','<select id="baseline"><option selected value="pass127">Before command changes</option>').replace("src='pass127/'","src='pass140/'").replace('Round 127','Round 140').replace('p127','p140').replace('orders135.html','orders140.html')
Path('index140.html').write_text(s)
s=Path('check128.cjs').read_text().replace('["pass125"', '["pass127","pass125"').replace('n!==896','n!==912')
Path('check140.cjs').write_text(s)
