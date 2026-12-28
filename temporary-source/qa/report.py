from pathlib import Path
from html import escape
from base64 import b64encode
import re
root=Path(__file__).resolve().parent
logs=root.parent/'tests'
summary=(root.parent/'qa-verify.log').read_text()
suites=re.findall(r'^(test\w*)\.gd — (\d+) passed',summary,re.M)
def photo(key,caption):
 data=b64encode((root/(key+'.jpg')).read_bytes()).decode()
 return f'<figure><img alt="{escape(caption)}" loading="lazy" src="data:image/jpeg;base64,{data}"><figcaption>{escape(caption)}</figcaption></figure>'
def table(header, rows):
 return '<table><thead><tr>'+''.join('<th>'+v+'</th>' for v in header)+'</tr></thead><tbody>'+''.join('<tr>'+''.join('<td>'+str(v)+'</td>' for v in row)+'</tr>' for row in rows)+'</tbody></table>'
out="""<!doctype html><html lang=en><meta charset=utf-8><meta name=viewport content="width=device-width,initial-scale=1"><title>Crownfall · QA report</title>
<style>
body{background:#0a161e;color:#deebed;font:16px/1.55 system-ui;margin:auto;max-width:1050px;padding:4vw}h1,h2{font-family:Georgia,serif;font-weight:400;color:#fff1d1;line-height:1.1}h1{font-size:48px;margin:16px 0}h2{font-size:32px;margin:42px 0 20px;border-top:1px solid #395461;padding-top:26px}
b,strong,summary,a{color:#6ce1d6}small,figcaption{color:#aac0cc}article{padding:18px 22px;background:#142731;border-left:3px solid #5fcfc4;margin:10px 0}article.warn{border-color:#efb859}article.warn b{color:#ffcf70}
details{padding:12px 0;border-bottom:1px solid #233a45}summary{cursor:pointer}img{width:100%;height:auto}figure{margin:1rem 0}nav{display:flex;gap:24px;flex-wrap:wrap}table{width:100%;border-collapse:collapse}th,td{padding:9px;text-align:left;border-bottom:1px solid #304652}th{color:#ffd789}pre{white-space:pre-wrap;overflow-wrap:anywhere;font-size:13px}.nums{display:grid;grid-template-columns:repeat(auto-fit,minmax(165px,1fr));gap:12px}.nums div{background:#162d39;padding:18px}.nums strong{display:block;font-size:28px}</style>
<small>CROWNFALL &nbsp; / &nbsp; 14 DEC 2026 &nbsp; / &nbsp; LOCAL WORKING TREE · 6bf37bb + UNCOMMITTED CHANGES</small>
<h1>Gameplay QA report</h1>
<p>Godot 4.7.2 · Apple M5 Pro · macOS · Compatibility renderer · 1280 × 800</p>
<nav><a href=#findings>Findings</a><a href=#game>Match and combat</a><a href=#perf>Performance</a><a href=#visual>Visual review</a><a href=#results>Test results</a></nav><br>
"""
out+='<div class=nums>'+''.join(f'<div><strong>{a}</strong>{b}</div>' for a,b in [(f"{sum(int(n) for _,n in suites):,}","checks passed"),(len(suites),"suites passed"),("43m 13s","one bot match"),(14,"character choices")])+'</div>'
out+="""
<h2 id=findings>Findings</h2>
<article><b>Fixed · Enemy workers inherited farm jobs</b><br>Order a villager to attack an opposing farm under construction. Previously, if construction finished, the attacker joined the farm and could harvest all 20 grain. Only living allied villagers with an active build order now inherit the farm job. Reproduced and retested for both sides in test_rts.gd.</article>
<article><b>Fixed · Selection box stuck after an overlay</b><br>Start dragging over a soldier, open Tab, F1 or the call wheel, release the mouse and close the overlay. Previously the next mouse movement continued drawing the box. Opening the overlay now cancels the drag and preserves the clicked unit. All three cases passed in test_map.gd.</article>
<article class=warn><b>Open · Construction erases damage</b><br>In a controlled simulation, a settlement foundation damaged to 110 of 210 HP finished at 720 of 720 HP. An attack just before completion can lose its entire effect. Decide whether to carry the remaining health percentage into the completed building. No balance change applied.</article>
<article class=warn><b>Open · Army frame pacing</b><br>The Ultra army scene exceeded the 16.7 ms budget for 60 FPS even on average. The lowest preset reduced render load but still missed that budget at the 95th percentile. Profile crowded scenes on target hardware before promising 60 FPS.</article>
<p>The test harness now creates a fresh mouse event for the fleet preview, removing a Godot warning about reusing input in one frame.</p>
<h2 id=game>Match and combat</h2>
<p>One complete bot simulation ended after 2,593 seconds, 1 minute 47 seconds short of the 45-minute target. One result cannot establish a typical duration or faction balance. The controlled sustained fights below all finished within the 30–90 second target.</p>
"""
out+=table(['Encounter','Early','Late'],[['Warrior','73.50 s','86.35 s'],['Shooter','38.55 s','37.80 s'],['Wizard','74.85 s','60.85 s'],['Three heroes per team','64.50 s','66.05 s']])
out+="""
<p>Four extra scripted 30-second scenarios exercised all eight slots, rotating lineages and attempting 1,200 hero orders. Both team streams installed successfully. The probes found no negative ammunition or bank balances, invalid positions, King displacement or opposing inventory and order leaks. These probes are separate from the suite count.</p>
<h2 id=perf>Performance</h2>
<p>Rendered benchmarks used the same moving camera and burst workload with a 30-frame warm-up and 120 measured frames. The army scene adds 64 units. These are local minimized-window timings with forced draws while other QA ran. The 95th percentile shows a slower frame or tick that 95% of samples finished within.</p>
"""
out+=table(['Scene','Mean','95th percentile'],[['Ultra · Wizard','12.44 ms','16.86 ms'],['Ultra · Army','20.07 ms','28.81 ms'],['Potato · Wizard','10.23 ms','15.66 ms'],['Potato · Army','16.16 ms','23.44 ms'],['Simulation · opening','5.43 ms','4.84 ms'],['Simulation · 64 extra','7.92 ms','9.35 ms'],['Simulation · 260 extra','21.87 ms','28.44 ms']])
out+=photo('stress','Ultra benchmark captures · Wizard and army')
out+='<p>At 20 simulation ticks per second the server has 50 ms per tick. The 260-extra-unit sample stayed within budget at p95. Mean per-team snapshot size fell from 14,596 to 5,386 bytes with incremental encoding in that sample. This excludes transport overhead and is not a bandwidth guarantee.</p>'
out+='<h2 id=visual>Visual review</h2><p>27 views across the menu, solo starts with seven bots, class panels, tactical maps and rosters. Across 160 additional camera samples, no large bright wedge like the reported flicker appeared. The sweep sampled castle approaches and open terrain for the Warrior and Wizard at both graphics extremes. It cannot rule out intermittent artifacts elsewhere.</p>'
out+=photo('sweep','Selected samples from the camera sweep')
out+='<details><summary>Menu</summary>'+photo('menu','Main menu')+'</details>'
for role,name in enumerate(['Warrior','Shooter','Wizard','King']):
 out+=f'<details><summary>{name}</summary>'
 for i in range([4,3,4,3][role]):
  out+=photo(f'role{role}-{i}',name+' · '+['Human','Elf','Dwarf','Orc'][i]+' · '+['Potato','Balanced','High','Ultra'][(role+i)%4])
 for view,title in [('orders','Orders or equipment'),('map','Tactical map'),('stats','Roster')]:out+=photo(view+str(role),title)
 out+='</details>'
out+='<h2 id=results>Test results</h2><p>Local make verify run including lint, the full bot simulation and localhost ENet. The bot match started before the fixes. The affected map and RTS suites ran against the updated code. Results below list the individual passing assertions. The local tests did not cover internet latency, eight simultaneous human players, production servers, exported builds or other operating systems.</p>'
for suite,n in suites:
 lines=[s[5:] for s in (logs/(suite+'.log')).read_text(errors='replace').splitlines() if s.startswith('PASS ')]
 assert len(lines)==int(n)
 out+=f'<details><summary>{suite}.gd · {n} passed</summary><pre>'+escape('\n'.join(lines))+'</pre></details>'
out+='</html>'
(root/'Crownfall-QA.html').write_text(out)
print(len(suites),len(out))
