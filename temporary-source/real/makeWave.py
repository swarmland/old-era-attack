from pathlib import Path as P
import re,sys
n=int(sys.argv[1])
trials=[330,331,332,333,334]
labels={330:'Reflections',331:'Wetland plants',332:'Current and spring rim',333:'Wet gravel',334:'Reed lighting and wet stone'}
s=P('inclineRidge.html').read_text().replace('Riders on the summit','River and spring')
s=re.sub('<p>The same formation.*?</p>','<p>Three camera modes at the river bend, the stone ford and a spring. Drag to compare the water, reflected figures and wet margins. Plants and waves move between captures.</p>',s)
opts=''.join(f'<option value="{k}">{labels[k]} · {k}</option>' for k in reversed(trials)).replace(f'value="{n}"',f'selected value="{n}"')
s=re.sub('<select .*?</select>', '<select id="version" aria-label="Build">'+opts+'<option value="shore">332 vs 333</option></select>',s)
s=re.sub('<nav id="times">.*?</nav>', '<nav id="times"><button value="bend">Bend</button><button value="ford">Ford</button><button value="pool">Spring</button></nav>',s)
s=re.sub('<section .*?</section>','''<section><h2>Where to look</h2><p>At the bend, compare the reeds and the reflection of the far shore. Look under the staff at the ford and below the blue figure at the spring. From overhead compare the water colours and the foam downstream of the rocks. The <a href="index.html">eight staged scenes</a> include the bridge approach with the HUD enabled where appropriate.</p></section>''',s,flags=re.S)
s=re.sub(' const right=Number.*?;',""" const direct=n==='shore',right=direct?333:Number(n),left=direct?332:328,a=direct?332:[331,333].includes(right)?right:328;""",s)
s=s.replace("'gradeAB'+n","'waveAB'+n").replace("'incline'+","'brook'+").replace("phase='crest'","phase='bend'").replace(":'hero';",":'first';")
s=s.replace("'waveAB'+n+id","(direct?'shoreAB333':'waveAB'+n)+id")
P('wave.html').write_text(s)
s=P('reportRock.py').read_text().replace('328',str(n)).replace('324','328').replace('321','324').replace('rock.html','wave.html').replace('Summit geology','River and spring').replace('rockIssues','waveIssues').replace('rockNotes','waveNotes')
s=s.replace("key==='orders'","key==='battle'").replace("key==='battle')btn.click()\")","key==='hero')btn.click()\")").replace('Before summit changes','Before water changes')
a=s.index("a=a.replace('Open ")
b=s.index('g=re.sub(',a)
s=s[:a]+"""a=a.replace('Before water changes</option>', 'Before water changes</option>OPTIONS')
""".replace('OPTIONS',''.join(f'<option value="pass{k}">{labels[k]}</option>' for k in trials if k!=n))+s[b:]
P('reportWave.py').write_text(s)
s=P('verify328.py').read_text().replace('end=328',f'end={n}').replace('324,325,326,328','328,330,331,332,333,334').replace('incline','brook').replace("'crest','bank','march'","'bend','ford','pool'").replace("'MARCH '","'VIEW '").replace('==3\n','==9\n').replace('same march positions and clock','same camera transforms').replace('325,324,325),(326,326,324),(328,324,328','330,328,330),(331,331,328),(332,328,332),(333,333,328),(334,328,334').replace('rockAB','waveAB').replace("'crest','bank'","'bend','ford','pool'").replace('[325,326,end]','[330,331,332,333,334]').replace('final328',f'final{n}').replace('contacts(324)','contacts(328)').replace('[324,end]','[328,end]')
s=s.replace("for name in ['archer'",'''compare("brook","shoreAB",333,332,333,names)
for name in ['archer' ''').replace("'archer' ,","'archer',")
P('verifyWave.py').write_text(s)
s=P('testRock.cjs').read_text().replace("'rock',36","'wave',54").replace("'index',32","'index',48").replace('[324,325,326]',str([328]+[k for k in trials if k!=n]))
P('testWave.cjs').write_text(s)
