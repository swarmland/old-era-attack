from pathlib import Path
s=Path('through110summit.html').read_text().replace('<option selected value="93">','<option value="93">').replace('<option value="94">','<option selected value="125">125 · Rider balance</option><option value="118">118 · Exposed ridges</option><option value="112">112 · Rock projection</option><option value="94">')
s=s.replace('const notes={','''const notes={125:"Compare the riders’ shoulders, grass growing through the stone, and the dark spots beneath hooves.",118:"The new profile adds a long ridge and channels. Look for cracks and the shoulder at the road.",112:"The new projection recovers detail but the bright rock is washed out in full sun. This experiment was replaced.",''')
s=s.replace("base=n==='94'?", "base=n==='125'?'118':n==='118'||n==='112'?'111':n==='94'?").replace("a=['84','92','94']", "a=['84','92','94','112','125']")
Path('summit.html').write_text(s)
s=Path('through110.html').read_text().replace('selected value="pass105"', 'value="pass105"').replace('<select id="baseline">','<select id="baseline"><option selected value="pass109">Before the new summit and roof framing</option>').replace("src='pass109/'","src='pass125/'").replace('<nav></nav><p>', '<nav></nav><p><a href="summit.html?round=118">Compare the new summit →</a> · ')
Path('index.html').write_text(s)
s=Path('check110.cjs').read_text().replace('["pass105"','["pass109","pass105"').replace('n!==864','n!==880').replace('seen.size!==21||','seen.size!==33||')
Path('check125.cjs').write_text(s)
s=Path('verify110.py').read_text().replace("('sitepair110','sitecheck110',6)","('pass125','p125',8),('grades112','gradecheck112',6),('grades118','gradecheck118',6),('grades125','gradecheck125',6),('sitepair110','sitecheck110',6)").replace("Path('final110')","Path('final126')").replace('len(logs)==15','len(logs)==17').replace("('homes108','crossview107'", "('grade111','grade112','grade118','grade125','pass125','homes108','crossview107'")
s+="""
for rev,a,b in [(112,112,111),(118,111,118),(125,125,118)]:
 for key in ['first','hero','army']:
  for tag,src in [('A',a),('B',b)]:
   assert Path(f'grades{rev}/{tag}{key}.png').read_bytes()==Path(f'grade{src}/{key}.png').read_bytes()
print('Summit pairs match the three original views in each round')
"""
Path('verify125.py').write_text(s)
