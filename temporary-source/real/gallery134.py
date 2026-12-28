from pathlib import Path
s=Path('fall.html').read_text().replace('Before · B','Before · Round 129').replace('After · A','Revised').replace('id="time"', 'id="time"').replace('</select></div>', '''</select><select aria-label="Revision" id="trial"><option selected value="134">134 · Boot contact</option><option value="131">131 · Faster fall</option><option value="130">130 · First reach</option></select></div>''').replace('href="fallcheck130a.md"','id="gemini"').replace('href="fallcheck130b.md"','id="claude"').replace("'crossview130/'","'crossview'+el('trial').value+'/'").replace('function render(){', '''function render(){
 let n=el('trial').value
 el('gemini').href='fallcheck'+n+'a.md'
 el('claude').href='fallcheck'+n+'b.md'
 el('right').textContent='Round '+n+' · '+(n==='131'?'B':'A')
 el('left').textContent='Original · '+(n==='131'?'A':'B')
''').replace("el('time').onchange=render;", "el('time').onchange=render;el('trial').onchange=render;")
Path('falls.html').write_text(s)
s=Path('falltest.cjs').read_text().replace('fall.html','falls.html').replace(' for(let opt of choice.options){',''' let trial=document.getElementById("trial")
 for(let option of trial.options){
 trial.value=option.value;trial.dispatchEvent(new Event('change'))
 for(let opt of choice.options){''').replace("?'129':'130'", "?'129':trial.value").replace(' let slider=', ' }\n let slider=').replace('seen.size!==24','seen.size!==48')
Path("test134.cjs").write_text(s)
