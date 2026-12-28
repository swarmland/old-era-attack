from pathlib import Path
import sys
old=Path('through110.md').read_text()
intro=old[:old.index('## Building foundations')].replace('through108.md','through110.md').replace('p109','p127').replace('round 109','round 127').replace('The final roof change was tested separately in round 110.', 'The separate summit comparison shows the same 16 troops at each camera distance.')
issues=['Foreground scale and depth','Weak contact on slopes','Unit response hard to see','Bare rock and repetitive grass','See separate audio and stride tests','Worker and footing contact','Debris and persistence unclear','Uniform haze','Formation overlaps targets','Static backdrop']
scores=sys.argv[1].split()
other='6 6 5.5 7 4 5 6 Unknown 7 5 6 6 7'.split()
assert len(scores)==len(other)
lines=intro.splitlines()
rows=[]
i=0
for j,line in enumerate(lines):
 if line.startswith('| ') and not line.startswith(('| Photographic','| Objective')):
  key=line.split('|')[1].strip()
  row=[key,scores[i],other[i]]
  if i>=3:
   row.append(issues[i-3])
   rows.append('<tr>'+''.join('<td>'+x+'</td>' for x in row)+'</tr>')
  i+=1
  lines[j]='| '+' | '.join(row)+' |'
assert i==13
p=Path('index.html')
s=p.read_text()
p.write_text(s[:s.index('<tbody>')+7]+''.join(rows)+s[s.index('</tbody>'):])
notes=Path('notes127.md').read_text().replace('Native Godot ran 17 suites','[Verification](verified127.log) covered 2,780 checks in 17 native Godot suites').replace('Still images cannot','The summit run logged worker pages still allocated at shutdown after saving the images. Still images cannot')
Path('results.md').write_text('\n'.join(lines)+'\n\n'+notes+'\n'+old[old.index('## Building foundations'):old.index('## Verification for this build')]+old[old.index('## Movement orders'):])
