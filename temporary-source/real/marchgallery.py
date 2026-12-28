from pathlib import Path
g=Path('ridge.html').read_text().replace('Rock and footing','March across the summit')
g=g[:g.index('<p>')]+'''<p>Nine troops received the same march order on both runs. Drag across the scene to compare dust around the feet. The reviewers saw the first two moments. A was the revised version on the right, B the earlier version on the left.</p>'''+g[g.index('<div class="controls">'):]
g=g[:g.index('<select')]+'''<nav id="times"><button value="19">1 second</button><button value="49">2.5 seconds</button><button value="79">4 seconds</button></nav>'''+g[g.index('</div>\n<div class="readout">'):]
g=g.replace("phase='crest'","phase='19'")
g=g[:g.index("if([...el('version')")]+'''function render(){
 const left=218,right=219,n=219;
 el('left').textContent='Earlier · 218';
 el('right').textContent='Revised · 219';
'''+g[g.index(' times.forEach(btn=>btn.setAttribute'):]
Path('march219.html').write_text(g.replace("'gcheck'","'marchAB'").replace("'grade'","'gradeMarch'"))
t=Path('testridge.cjs').read_text()
t=t[:t.index(' for(let n of')]+''' {
'''+t[t.index(' for(let im of'):]
Path('testmarch.cjs').write_text(t.replace('ridge.html','march219.html').replace('!==24','!==18'))
