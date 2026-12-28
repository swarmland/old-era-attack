from pathlib import Path
exec(Path('gallery98.py').read_text())
s=Path('cross.html').read_text().replace('Cast and fall</button>','Cast and fall</button><button value="99">Embers</button><button value="100">Taking cover</button>').replace("state={trials:'97'","state={trials:'100'").replace("'96','97']","'96','97','99','100']").replace("let notes={","let notes={'99':'The white streaks now have shorter trails with a hot tip. The camera keeps the spell in frame.','100':'Look at nearby infantry lowering their shoulders and bending their knees. The caster, the mounted unit and the shock are at the same positions as in Embers.',")
Path('cross.html').write_text(s)
p=Path('impact.html')
s=p.read_text().replace('Before · B','Before · A').replace('After · A','After · B').replace('crossview97','crossview99').replace('contactcheck97','contactcheck99')
Path('spark.html').write_text(s)
p=Path('index.html')
p.write_text(p.read_text().replace('the <a href="impact.html">paired comparison</a>','the <a href="impact.html">initial comparison</a> and <a href="spark.html">updated sparks</a>'))
s=Path('verify98.py').read_text().replace("('contactpair97','contactcheck97',6)","('contactpair97','contactcheck97',6),('crossview99','crosscheck99',9),('contactpair99','contactcheck99',6),('crossview100','crosscheck100',9)")
s+="""
for prefix,number in [('A',96),('B',99)]:
 for key in ['hero','first','army']:
  assert Path(f'crossview{number}/{key}reaction.png').read_bytes()==Path(f'contactpair99/{prefix}{key}.png').read_bytes()
for n in [99,100]:
 c=Path('crossview'+str(n)+'.log').read_text().splitlines()
 assert len([x for x in c if x.startswith('SHOT ')])==9
 assert [x for x in b if x.startswith(('TIME ','MARCH ','GOAL ','FX '))]==[x for x in c if x.startswith(('TIME ','MARCH ','GOAL ','FX '))]
print('Second pair and simulation samples verified')
"""
Path('verify100.py').write_text(s)
s=Path('check98.cjs').read_text().replace("'96','97']","'96','97','99','100']")
block=s[s.index("await p.goto('file://'+__dirname+'/impact.html')"):s.index('}finally{await b.close()')]
Path('check100.cjs').write_text(s.replace('}finally{await b.close()',block.replace('impact.html','spark.html').replace("'Impact'","'Sparks'")+'}finally{await b.close()'))
