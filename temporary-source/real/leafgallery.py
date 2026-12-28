from pathlib import Path
import re,sys
n=int(sys.argv[1])
versions={220:('First revision',219,220,219),221:('Aligned leaves',219,221,221),222:('Varied shoots',219,222,219),223:('Clean leaf edges',219,223,223)}
versions={k:v for k,v in versions.items() if k<=n}
opts=''.join(f'<option value="{k}">{v[0]}</option>' for k,v in reversed(versions.items()))
g=Path('ridge.html').read_text().replace('Rock and footing','Broadleaf trees').replace('hit218.html">Combat','march219.html">March')
g=g[:g.index('<p>')]+'''<p>Drag the divider across the crown to compare branch shape, gaps between leaves and shade. Click either frame label to see it at full size.</p>'''+g[g.index('<div class="controls">'):]
g=re.sub('<option .*?</select>',opts+'</select>',g)
g=g.replace('crest','wood').replace('Crest','Woods').replace('bank','lane').replace('Bank','Lane').replace('gcheck','leafAB')
g=re.sub(r'\(\{216:.*?\}\)', '('+str({k:list(v[1:]) for k,v in versions.items()})+')',g)
g=g.replace(" const b="," const prefix=n==='220'?'gradeLeaf':'gradeGrove';\n const b=").replace("'grade'+","prefix+")
g=g.replace(" times.forEach(btn", """ if(n==='220'&&view==='hero'&&phase==='wood')el('note').textContent+=' This staged camera placed the hero inside a boulder. Use the later trials to judge visibility.';
 times.forEach(btn""")
Path('leaves.html').write_text(g)
t=Path('testridge.cjs').read_text().replace('ridge.html','leaves.html').replace('[216,217,218]',str(list(versions))).replace('!==24','!=='+str(12+6*len(versions)))
Path('testleaves.cjs').write_text(t[:t.index(" await p.goto('file://'+__dirname+'/hit218")]+t[t.index(" await p.goto('file://'+__dirname+'/index"):])
