from pathlib import Path
old=Path("through135.md").read_text()
intro=old[:old.index("## Hit reactions")].replace('through110.md','through135.md')
prior=old[old.index("## All ten objectives"):old.index('The largest shared gaps')].replace('p127','p140').replace('round 127','round 140')
scores=['5','6','7','7','5','6','6','Unknown','7','6','7','8','8']
other=['5','6','5','6','5','5.5','5.5','Unknown','6.5','3.5','7','7','7']
issues=['Foreground proportions','Slope contact and stiff poses','Impact hidden by units','Rock stretching and flat foam','See separate stride and audio checks','Undisturbed ground below the build','Scorch and footprints hard to see','Flat shadows and haze','Numbers crowd the front line','Dim background and statistics']
rows=[]
lines=prior.splitlines()
i=0
for j,line in enumerate(lines):
 if line.startswith('| ') and not line.startswith(('| Photographic','| Objective')):
  row=[line.split('|')[1].strip(),scores[i],other[i]]
  if i>=3:
   row.append(issues[i-3])
   rows.append('<tr>'+''.join('<td>'+x+'</td>' for x in row)+'</tr>')
  i+=1
  lines[j]='| '+' | '.join(row)+' |'
assert i==13
s=Path("index142.html").read_text()
Path('index.html').write_text(s[:s.index('<tbody>')+7]+''.join(rows)+s[s.index('</tbody>'):])
extra=Path("notes142.md").read_text()
earlier=old[old.index('## Hit reactions'):old.index('## All ten objectives')].replace('## Hit reactions and march orders','## Earlier hit reactions and march orders')
end=old[old.index("## Summit and rider changes"):].replace('contacts135.','contacts142.')
Path("results.md").write_text(intro+'\n'.join(lines)+'\n\n'+extra+'\n'+earlier+end)
