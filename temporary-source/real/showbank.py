from pathlib import Path
import sys,re
n=int(sys.argv[1])
trials=[i for i in range(263,n+1) if i!=265]
g=Path('footing.html').read_text().replace('Summit footing','Hillside formations').replace('Earlier ·','Original ·')
g=re.sub('<option selected.*?</select>',''.join(f'<option value="{i}">Trial {i}</option>' for i in reversed(trials))+'</select>',g)
g=re.sub(r'const \[left,right,a\].*','const left=262,right=Number(n),a=right%2?left:right;',g)
g=g.replace('The march uses','Troop positions in the simulation stay the same. The march uses')
Path('bank.html').write_text(g)
Path('testbank.cjs').write_text(Path('testfooting.cjs').read_text().replace('footing.html','bank.html').replace('[244,250,254,256,257,258]',str(trials)).replace('!==63','!=='+str(9*(1+len(trials)))))
s=Path('verifyfooting.py').read_text()
s=s[:s.index('for tag,rev in [(\'A\',256)')]+s[s.index('logs='):]
s=s.replace('[243,244,250,254,256,257,258]', 'range(262,end+1)').replace('[244,250,254,256,257,258]','range(263,end+1)').replace('trial in [254,257]','trial%2==0').replace('243','262')
s+="""
for f in Path(f'final{end}').glob('*.gd*'):
 assert f.read_bytes()==(Path('../..')/f.name).read_bytes(),f
for role in [1,0,3]:
 r=Path(f'hillstride{end}.log').read_text()
 for phase in ['rise','stand','expire']:
  assert f'ROLE {role} {phase} contacts [0, 0]' in r
 assert re.search(rf'ROLE {role} march contacts \\[[1-9]\\d*, [1-9]\\d*\\]',r)
print('Three camera roles verified for rise, rest, march and collapse')
"""
Path('verifybank.py').write_text(s.replace("range(262,end+1)",str([262]+trials)).replace("range(263,end+1)",str(trials)))
s=Path('reportstrike.py').read_text().replace('through258','through262').replace("replace('through243.md','through262.md')","replace('through258.md','through262.md')").replace("replace('[Water]', '[Spell impact](strike.html) · [Water]')","replace('[Spell impact]', '[Hillside formations](bank.html) · [Spell impact]')").replace('pass258','pass262').replace('pass243','pass258').replace('Round 258','Round 262').replace('p258','p262').replace('Impact trial','Slope trial').replace('range(259','range(263').replace('Before impact changes','Before formation changes')
s=s[:s.index(".replace('href=")]+""".replace('href="strike.html">Spell impact','href="bank.html">Hillside formations</a> · <a href="strike.html">Spell impact')"""+s[s.index(".replace('pass262/"):]
s=s[:s.index('.replace("if(key')]+""".replace("if(key==='orders')btn.click()","if(key==='battle')btn.click()").replace('Open Fire damage for three viewpoints and a simulated attack.', 'Open Hillside formations for the bank and march from all three cameras.')
"""+s[s.index('rows=['):]
Path('reportbank.py').write_text(s.replace("range(263,n)",str(trials[:-1])))
