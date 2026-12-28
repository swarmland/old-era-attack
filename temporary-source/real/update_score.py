from pathlib import Path
def score(s,number,label,gemini,claude,vals):
 a=s.index('| Objective |');b=s.index('## Endings under')
 out=[]
 for row,v in zip(s[a:b].strip().splitlines(),['Round '+str(number),'---']+vals,strict=True):
  parts=row.split('|');parts.insert(-2,' '+v+' ');out.append('|'.join(parts))
 s=s[:a]+'\n'.join(out)+'\n\n'+s[b:]
 a=s.index('## All ten objectives')
 return s[:a].rstrip()+f'\n| {label} | [{gemini}](p{number}a.md) | [{claude}](p{number}b.md) |\n\n'+s[a:]
if __name__=='__main__':
 p=Path('results.md')
 s=score(p.read_text(),42,'Follow framing and summit rock','5 / 6 / 7','5 / 5.5 / 4.5–5',['7 / 6','5 / 4','5 / 5','6 / 5','Unrated','7 / 7','4 / 5','7 / 6.5','8 / 7','7 / 7.5'])
 s=s.replace('(ridecheck41b.md) | 4 / 4 | 6 / 5 | 5 / 5 |','''(ridecheck41b.md) | 4 / 4 | 6 / 5 | 5 / 5 |
| Fire burst · [Gemini](ridecheck43a.md) / [Claude](ridecheck43b.md) | 4 / 3 | 6 / 5 | 5 / 3 |''')
 p.write_text(s)
