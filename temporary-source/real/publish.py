from pathlib import Path
from html import escape
p=Path("index.html")
s=p.read_text().replace("'pass42/'","'pass45/'").replace('<option value="pass39">','<option value="pass42">Before the smaller impact debris</option><option value="pass39">')
s=s.replace('Inspect the impact across nine frames →</a></p>','Inspect the impact across nine frames →</a> · <a href="rider.html">Compare mounted falls →</a> · <a href="#scores">See ratings ↓</a></p>')
s=s.replace('</style>','''select{max-width:100%}table{width:100%;border-collapse:collapse;font-size:15px}th,td{text-align:left;padding:9px 7px;border-bottom:1px solid #33443e}th{color:#e0b97f}td:nth-child(2),td:nth-child(3){font-variant-numeric:tabular-nums;white-space:nowrap}h2{font:30px Georgia}section{margin:28px 0}#scores p{max-width:70ch}@media(max-width:640px){td:last-child,th:last-child{display:none}table{font-size:13px}}
</style>''')
r=Path("results.md").read_text()
rows=r[r.index('| Objective |'):r.index('## Endings under')].strip().splitlines()[2:]
assert len(rows)==10
html='''<section id="scores"><h2>Independent ratings</h2><p>The goal is 8/10 from both reviewers on every objective. Each reviewed the same eight images independently. The sound checks cover stereo direction and headroom. Stills cannot establish how the mix sounds.</p>
<table><thead><tr><th>Objective</th><th><a href="p45a.md">Gemini</a></th><th><a href="p45b.md">Claude</a></th><th>Remaining issue</th></tr></thead><tbody>'''
for row in rows:
 cells=row.strip('|').split('|')
 val=cells[-2].strip()
 scores=val.split(' / ') if val!='Unrated' else ['—','—']
 html+='<tr>'+''.join('<td>'+escape(x.strip())+'</td>' for x in [cells[0],*scores,cells[-1]])+'</tr>'
html+='</tbody></table><p><a href="results.md">Full history and test evidence</a> · <a href="#">Back to the comparison ↑</a></p></section>'
assert '</main>' in s
p.write_text(s.replace('</main>',html+'</main>'))
