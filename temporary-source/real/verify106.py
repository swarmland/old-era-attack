from pathlib import Path
import re
for src,ref,n in [('pass105','p105',8),('crossview105','crosscheck105',9),('pass35','p35',8),('pass39','p39',8),('pass42','p42',8),('pass45','p45',8),('pass47','p47',8),('pass48','p48',8),('pass49','p49',8),('pass50','p50',8),('pass52','p52',8),('livefight52','fightcheck52',9),('livefight53','fightcheck53',9),('livefight54','fightcheck54',9),('livefight55','fightcheck55',9),('pass55','p55',8),('livefight56','fightcheck56',9),('livefight58','fightcheck58',9),('livefight60','fightcheck60',9),('livefight61','fightcheck61',9),('rider59','flatcheck59',9),('rider60','ridecheck60',9),('pass61','p61',8),('pass62','p62',8),('pass63','p63',8),('pass64','p64',8),('pass65','p65',8),('pass66','p66',8),('commandfight66','fieldcheck66',9),('commandfight67','fieldcheck67',9),('pass67','p67',8),('commandfight68','fieldcheck68',9),('pass68','p68',8),('pass69','p69',8),('pass70','p70',8),('pass71','p71',8),('pass72','p72',8),('pass73','p73',8),('pass74','p74',8),('pass75','p75',8),('commandfight75','fieldcheck75',9),('pass76','p76',8),('commandfight76','fieldcheck76',9),('pass77','p77',8),('pass78','p78',8),('pass79','p79',8),('pass82','p82',8),('pass83','p83',8),('pass93','p93',8),('pass95','p95',8),('pass98','p98',8),('pass100','p100',8),('crossview97','crosscheck97',9),('contactpair97','contactcheck97',6),('crossview99','crosscheck99',9),('contactpair99','contactcheck99',6),('crossview100','crosscheck100',9),('grades94','gradecheck94',6),('framing95','framecheck95',6),('grades84','gradecheck84',6),('grades85','gradecheck85',6),('grades87','gradecheck87',6),('grades92','gradecheck92',6),('grades93','gradecheck93',6),('crossview83','crosscheck83',9),('crossview80','crosscheck80',9),('crossview81','crosscheck81',9),('crossview82','crosscheck82',9),('commandfight77','fieldcheck77',9),('commandfight78','fieldcheck78',9),('crossview79','crosscheck79',9)]+[('walk'+str(i),'walkcheck'+str(i),9) for i in (33,34,35,38,50,51,52)]+[('rider'+str(i),'ridecheck'+str(i),9) for i in (36,37,38,41,43,44)]:
 images=list(Path(src).glob('*.png'))
 assert len(images)==n
 for p in images: assert p.read_bytes()==(Path(ref+'a')/p.name).read_bytes()==(Path(ref+'b')/p.name).read_bytes()
 print(src,n)
urls=re.findall(r'\]\(([^)]+)\)',Path('results.md').read_text())
anchors=['#'+h.lower().replace(' ','-') for h in re.findall(r'^## (.+)$',Path('results.md').read_text(),re.M)]
for url in urls:
 if url.startswith('#'):
  assert url in anchors,url
  continue
 assert Path(url.split("?")[0]).is_file() and Path(url.split("?")[0]).stat().st_size,url
print(len(urls),'links verified')

for n,a,b in [(84,84,83),(85,84,85),(87,83,87),(92,92,83),(93,83,93),(94,94,93)]:
 for prefix,number in [('A',a),('B',b)]:
  for key in ['first','hero','army']:
   assert Path(f'grade{number}/{key}.png').read_bytes()==Path(f'grades{n}/{prefix}{key}.png').read_bytes()
 print("Blind pair verified",n)

for prefix,number in [('A',93),('B',95)]:
 for key in ['hero','site','battle']:
  assert Path(f'pass{number}/{key}.png').read_bytes()==Path(f'framing95/{prefix}{key}.png').read_bytes()
print('Blind follow comparison verified')

for prefix,number in [('A',97),('B',96)]:
 for key in ['hero','first','army']:
  assert Path(f'crossview{number}/{key}reaction.png').read_bytes()==Path(f'contactpair97/{prefix}{key}.png').read_bytes()
a,b=[Path('crossview'+str(i)+'.log').read_text().splitlines() for i in (96,97)]
assert [x for x in a if x.startswith(('TIME ','MARCH ','GOAL '))]==[x for x in b if x.startswith(('TIME ','MARCH ','GOAL '))]
print('Verified contact comparisons and matching encounter times, march goals and sample health')

for prefix,number in [('A',96),('B',99)]:
 for key in ['hero','first','army']:
  assert Path(f'crossview{number}/{key}reaction.png').read_bytes()==Path(f'contactpair99/{prefix}{key}.png').read_bytes()
for n in [99,100,101]:
 c=Path('crossview'+str(n)+'.log').read_text().splitlines()
 assert len([x for x in c if x.startswith('SHOT ')])==9
 assert [x for x in b if x.startswith(('TIME ','MARCH ','GOAL ','FX '))]==[x for x in c if x.startswith(('TIME ','MARCH ','GOAL ','FX '))]
print('Second pair and simulation samples verified')

for key in ['TIME ','MARCH ']:
 logs=[[l for l in Path(f'crossview{n}.log').read_text().splitlines() if l.startswith(key)] for n in [101,105]]
 assert logs[0]==logs[1] and len(logs[0])>0
exec(Path('validate_ranks.py').read_text())
