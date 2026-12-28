from pathlib import Path
import re,sys
n=int(sys.argv[1])
trials=list(range(259,n+1))
g=Path('footing.html').read_text().replace('Summit footing','Spell impact').replace('slopeAB','strikeAB').replace('incline','strike').replace("phase='crest'","phase='hit'")
g=re.sub('<p>The same .*?</p>','<p>One cast in a simulated fight. Choose a camera and time, then drag the divider. Earlier build on the left. Combat, poses and foliage can vary between runs.</p>',g)
g=re.sub('<option selected.*?</select>',''.join(f'<option value="{i}">Trial {i}</option>' for i in reversed(trials))+'</select>',g)
g=re.sub('<nav id="times">.*?</nav>','<nav id="times">'+''.join(f'<button value="{key}">{val}</button>' for key,val in zip(['before','hit','fall','smoke','scar'],['0.45 s','0.70 s','0.95 s','1.85 s','3.80 s']))+'</nav>',g)
g=re.sub(r'const \[left,right,a\].*','const left=258,right=Number(n),a=right%2?left:right;',g)
g=re.sub('They compared .*?march.', 'They compared 0.70 s and 3.80 s across all three cameras.',g)
Path('strike.html').write_text(g)
Path('teststrike.cjs').write_text(Path('testfooting.cjs').read_text().replace('footing.html','strike.html').replace('[244,250,254,256,257,258]',str(trials)).replace('!==63','!=='+str(15*(1+len(trials)))))
s=Path('verifyfooting.py').read_text()
s=s[:s.index('for tag,rev in [(\'A\',256)')]+s[s.index('logs='):]
s=s.replace("('SHOT ','MARCH ')","('SHOT ','TIME ','FX ')").replace('[243,244,250,254,256,257,258]', 'range(258,end+1)').replace('[244,250,254,256,257,258]','range(259,end+1)').replace("assert len(events('incline',n))==12 and events('incline',n)==events('incline',243)", """events_now=events('strike',n)
 assert len(events_now)==45
 for i in range(15):
  t,fx,shot=events_now[i*3:i*3+3]
  assert abs(float(t.split()[1])-[.45,.7,.95,1.85,3.8][i%5])<.001
  assert fx.endswith('marks '+str(int(i%5>0)))
  if i%5: assert 'horse 0.0 soldier 0.0' in t
  assert shot==events('strike',258)[i*3+2]""").replace('incline','strike').replace('==9','==15').replace('nine shots and three march endpoints matched','15 shots, damage, time and burn counts matched').replace('slope','strike').replace('trial in [254,257]','trial%2==0').replace('243','258').replace("'firstcrest','herocrest','armycrest','herobank','firstmarch','heromarch'","'firsthit','herohit','armyhit','firstscar','heroscar','armyscar'")
Path('verifystrike.py').write_text(s)
