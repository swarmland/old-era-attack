from pathlib import Path as P
import re
s=P('inclineRidge.html').read_text().replace('Riders on the summit','Match endings').replace('</style>','#times{display:flex;flex-wrap:wrap}</style>')
s=re.sub('<p>The same formation.*?</p>','<p>Command victory by regicide, first-person siege defeat and hero-follow siege victory. Each switches to the same results camera system. Drag to compare. The reviewers saw five moments marked with a star.</p>',s)
s=re.sub('<select .*?</select>', '<select id="version" aria-label="Build"><option value="337">Firelight and framing · 337</option><option value="336">Portraits · 336</option></select>',s)
s=re.sub('<nav id="views">.*?</nav>','<nav id="views"></nav>',s)
names='t0.0 t0.45 t1.85 t2.5 t4.8 loss0.62 loss1.65 loss5.0 ending'.split()
s=re.sub('<nav id="times">.*?</nav>','<nav id="times">'+''.join(f'<button value="{k}">{v}</button>' for k,v in zip(names,['Start','0.45 s','1.85 s ★','2.5 s','Victory ★','Breach','Collapse ★','Defeat ★','Siege win ★']))+'</nav>',s)
s=re.sub('<section .*?</section>','''<section><h2>Who takes the stage?</h2><p>The player with the most combined kills and assists appears with their record. A tie gives the spotlight to the winning king. <a href="honorees.html">See all 14 portraits</a>.</p></section>''',s,flags=re.S)
s=re.sub(' const right=Number.*?;',""" const right=Number(n),left=334,a=right===337?337:334;""",s)
s=s.replace("'gradeAB'+n","'courtAB'+n").replace("'incline'+","'outcomes'+").replace("phase='crest'","phase='t4.8'").replace('view+phase','phase')
P('honors.html').write_text(s)
s=P('testWave.cjs').read_text().replace("'wave',54","'honors',27").replace("'index',48","'index',24").replace('[328, 330, 331, 332, 333]','[334,336]')
P('testEnd.cjs').write_text(s)
s=P('verifyWave.py').read_text().replace('334','337').replace('328','334').replace('[330,331,332,333,337]','[336,337]').replace('[334,330,331,332,333,337]','[334,336,337]')
s=s[:s.index('base=None')]+'''base=None
for n in (334,336,337):
 names='t0.0 t0.45 t1.85 t2.5 t4.8 loss0.62 loss1.65 loss5.0 ending'.split()
 inspect('outcomes',n,names)
 results=[l for l in Path(f'outcomes{n}.log').read_text().splitlines() if l.startswith('RESULT ')]
 assert len(results)==3 and (base==None or results==base)
 base=results
for n,a,b in [(336,334,336),(337,337,334)]:
 compare('outcomes','courtAB',n,a,b,['t1.85','t4.8','loss1.65','loss5.0','ending'])
 names=[l.split()[-1] for l in Path(f'inclineWinners{n}.log').read_text().splitlines() if l.startswith('MODEL ')]
 assert len(set(names))==14
 inspect('inclineWinners',n,names)
'''+s[s.index('exec(s[s.index(\'log=Path'):]
P('verifyEnd.py').write_text(re.sub('^compare\\("brook".*','',s,flags=re.M))
s=P('reportWave.py').read_text().replace('334','337').replace('328','334').replace('324','328').replace('wave.html','honors.html').replace('River and spring','Match endings').replace('waveNotes','endNotes').replace('waveIssues','endIssues').replace('Before water changes','Before portraits')
s=s.replace("key==='hero'","key==='ending'").replace("key==='battle'","key==='hero'")
s=re.sub("^a=a.replace\\('Before portraits.*",'''a=a.replace('Before portraits</option>', 'Before portraits</option><option value="pass336">First portrait pass</option>')''',s,flags=re.M)
P('reportEnd.py').write_text(s)
