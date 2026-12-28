exec(open('gallery125.py').read())
p=Path("summit.html")
p.write_text(p.read_text().replace('<option selected value="125">','<option selected value="127">127 · Ridge and rider</option><option value="126">126 · Broken paving</option><option value="125">').replace('const notes={','const notes={127:"Compare the rock faces, riders and contact at the road against round 111.",126:"Both reviewers flagged grass and paving. This variant was discarded.",').replace("base=n==='125'?","base=n==='127'?'111':n==='126'?'125':n==='125'?"))
p=Path('index.html')
p.write_text(p.read_text().replace('selected value="pass109"','value="pass109"').replace('<select id="baseline">','<select id="baseline"><option selected value="pass125">Earlier grass treatment</option>').replace("src='pass125/'","src='pass127/'").replace('round=118','round=127').replace('Round 109','Round 127').replace('p109','p127').replace('shows the next revision','covers an earlier revision'))
Path('check127.cjs').write_text(Path('check125.cjs').read_text().replace('["pass109"','["pass125","pass109"').replace('n!==880','n!==896').replace('seen.size!==33||','seen.size!==39||'))
s=Path('verify125.py').read_text().replace("('pass125','p125',8)","('pass127','p127',8),('grades126','gradecheck126',6),('grades127','gradecheck127',6),('pass125','p125',8)").replace('final126','final127').replace("('grade111','grade112'","('grade126','grade127','pass127','grade111','grade112'").replace('(125,125,118)]','(125,125,118),(126,125,126),(127,111,127)]')
s+="""
poses=[[x for x in Path(k+'127.log').read_text().splitlines() if x.startswith('POSE ')] for k in ['cold','warm']]
assert poses[0]==poses[1] and len(poses[0])==36
assert 'over 1 mm 0' in Path('height125.log').read_text()
for k in ['hoof','additional']:
 assert 'Outliers buried 0 floating 0' in Path(k+'127.log').read_text()
print('All 36 pose records match. Both hoof surveys and shader height check passed.')
"""
Path('verify127.py').write_text(s)
