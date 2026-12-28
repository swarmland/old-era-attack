from pathlib import Path as P
import re
for fire in [0,1]:
 page,base,tag,job=('flare',340,'strike','flameAB') if fire else ('brace',339,'incline','braceAB')
 s=P('inclineRidge.html').read_text().replace('Riders on the summit','Firelight and smoke' if fire else 'Cavalry on a slope')
 intro='See how light reaches the surrounding troops and how ash lifts from the damaged ground. Reviewers saw impact and scar.' if fire else 'Look at shoulder clearance, shadows and the tilt of the saddle. Reviewers saw the crest and the march.'
 s=re.sub('<p>The same formation.*?</p>',f'<p>{intro} Drag to compare each revision with its original.</p>',s)
 opts={344:'Camera-specific flash',341:'Strong flash'} if fire else {344:'Diagonal spacing',341:'Softer shadows',340:'Steeper camera'}
 s=re.sub('<select .*?</select>', '<select id="version" aria-label="Build">'+''.join(f'<option value="{k}">{v} · {k}</option>' for k,v in opts.items())+'</select>',s)
 if fire:
  s=re.sub('<nav id="times">.*?</nav>','<nav id="times"><button value="hit">Impact · 0.70 s</button><button value="smoke">Smoke · 1.85 s</button><button value="scar">Scar · 3.80 s</button></nav>',s)
  s=s.replace("phase='crest'","phase='hit'")
 s=re.sub('<section .*?</section>','<section><h2>How to read these shots</h2><p>Each test runs the same game actions and simulation steps. Camera angle and poses may change between builds. The review links above follow the selected trial.</p><p><a href="brace.html">Cavalry</a> · <a href="flare.html">Firelight</a> · <a href="index.html">Eight scenes</a> · <a href="distances.log">Clearance measurements</a></p></section>',s,flags=re.S)
 s=re.sub(' const right=Number.*?;',f" const right=Number(n),left={base},a=right===341?341:left;",s)
 s=s.replace("'gradeAB'+n",f"'{job}'+n").replace("'incline'+",f"'{tag}'+")
 P(page+'.html').write_text(s)
s=P('testEnd.cjs').read_text().replace("['honors',36],['index',32]","['brace',36],['flare',27],['index',24]").replace('[334,336,337]','[338,341]')
P('testField.cjs').write_text(s)
s=P('reportEnd338.py').read_text().replace('338','344').replace('334','338').replace('328','334').replace('march339.wav','march344.wav').replace('honors.html','brace.html').replace('Match endings','Cavalry spacing').replace('endNotes344','fieldNotes').replace('endIssues','fieldIssues').replace("key==='ending'","key==='battle'").replace("key==='hero'","key==='ending'")
i=s.index("a=a.replace('Before portraits")
j=s.index("g=re.sub",i)
s=s[:i]+"""a=a.replace('Before portraits</option><option value="pass334">','Before spacing</option><option value="pass341">Flash trial</option><option value="pass334">')
a=a.replace('<nav></nav><p>', '<nav></nav><p><a href="flare.html">Firelight</a> · ')
a=a.replace('Compare the winning blow and keep behind the hero. Open Cavalry spacing for siege victory and defeat.', 'Open Match endings to inspect the king and keep.')
"""+s[j:]
s=s.replace("title.replace('[Cavalry]', '[Cavalry spacing]", "title.replace('[Cavalry]', '[Firelight](flare.html) · [Cavalry spacing]")
P('reportField.py').write_text(s)
s=P('verifyEnd338.py').read_text().replace('end=338','end=344').replace('final338','final344')
s=s[:s.index('base=None')]+"""for prefix,job,base,phases,rounds in [('incline','braceAB',339,['crest','bank','march'],[340,341,344]),('strike','flameAB',340,['hit','smoke','scar'],[341,344])]:
 names=[view+p for view in ['first','hero','army'] for p in phases]
 def events(n):
  return [l for l in Path(f'{prefix}{n}.log').read_text().splitlines() if l.startswith(('TIME ','MARCH ','FX ','caster '))]
 inspect(prefix,base,names)
 assert len(events(base))>=3
 for trial in rounds:
  inspect(prefix,trial,names)
  assert events(base)==events(trial)
  a,b=(trial,base) if trial==341 else (base,trial)
  compare(prefix,job,trial,a,b,[k for k in names if not k.endswith(phases[1])])
"""+s[s.index("exec(s[s.index('log=Path"):]
s=s[:s.index("for f in Path('final339")].replace('[336,337,338]','[341,344]').replace('[334,336,337,338]','[338,341,344]').replace('contacts(334)','contacts(338)').replace('[334,end]','[338,end]')
P('verifyField.py').write_text(s)
