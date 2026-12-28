from pathlib import Path
s=Path('spark.html').read_text().replace(":'hero';",":'army';")
s=s[:s.index('<p>Compare')]+'''<p>At 0.75 seconds the command camera gets a longer, brighter flash at the point of contact. Drag to check the original on the left. The other views are controls. Foliage, dust and smoke can change between runs.</p>
'''+s[s.index('<div class="controls"'):]
s=s.replace('crossview96','crossview105').replace('crossview99','crossview107').replace('contactcheck99','flashcheck107').replace('cross.html','cross.html?trial=107')
Path('flash.html').write_text(s)
s=s.replace('Spell impact','Building foundations').replace(":'army';",":'hero';").replace('Before · A','Before · B').replace('After · B','After · A').replace('flashcheck107','homecheck108').replace('cross.html?trial=107','index.html').replace('Full encounter','All scenes')
s=s[:s.index('<p>At')]+'''<p>Drag to compare the old soil on the left with the revised surface on the right. Look along the wall of the stable, around the posts, and beneath the stack of timber. The construction pose is held in place for both captures.</p>
'''+s[s.index('<div class="controls"'):]
s=s.replace("crossview105/'+view+'reaction","homes108/B'+view+'").replace("crossview107/'+view+'reaction","homes108/A'+view+'")
Path('homes.html').write_text(s)
s=Path('through100cross.html').read_text().replace('Taking cover</button>', 'Taking cover</button><button value="105">New ranks</button><button value="107">Bright contact</button>').replace("'99','100']","'99','100','105','107']").replace("'100':'Look", "'107':'Compare the two glints beside the plume in command view. The linked reviews cover the impact only.','105':'Watch the three allies approaching in separate lanes.','100':'Look").replace("trial==='96'?'contactcheck97':'crosscheck'", "trial==='96'?'contactcheck97':trial==='107'?'flashcheck107':'crosscheck'")
Path('cross.html').write_text(s)
s=Path('through106.html').read_text().replace('<nav></nav><p>', '<nav></nav><p><a href="homes.html">Building foundations →</a> · <a href="flash.html">Overhead impact →</a> · ')
Path('index.html').write_text(s)
s=Path('check106.cjs').read_text().replace("'99','100','105']","'99','100','105','107']")
k=s.index("await p.goto('file://'+__dirname+'/ranks.html')")
part=s[s.index("await p.goto('file://'+__dirname+'/spark.html')"):k]
s=s[:k]+part.replace('spark.html','flash.html').replace('Sparks','Flash')+part.replace('spark.html','homes.html').replace('Sparks','Homes').replace("includes('/'+btn.value)","endsWith(btn.value+'.png')")+s[k:]
Path('check108.cjs').write_text(s)
