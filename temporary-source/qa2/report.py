from pathlib import Path
import html, re
def table(cols, rows):
 return '<table><tr>'+''.join('<th>'+str(c)+'</th>' for c in cols)+'</tr>'+''.join('<tr>'+''.join('<td>'+html.escape(str(c))+'</td>' for c in row)+'</tr>' for row in rows)+'</table>'
def gallery(files):
 return '<div class="grid">'+''.join(f'<a href="{f}.png"><img loading="lazy" src="{f}.png">{f}</a>' for f in files)+'</div>'
v=Path('verify.log').read_text()
o="""<!doctype html><meta charset=utf-8><meta name=viewport content="width=device-width,initial-scale=1"><title>Crownfall • QA</title>
<style>body{font:16px/1.55 system-ui;background:#0b1820;color:#deebef;max-width:1040px;margin:auto;padding:4vw}h1,h2{font-family:Georgia;color:#f9ce80}h1{font-size:42px;margin:0}h2{margin-top:36px}a,b{color:#7ee3d6}section,table{width:100%;background:#112630;border-collapse:collapse}section{box-sizing:border-box;padding:18px;border-left:3px solid #fec572}th,td{text-align:left;padding:8px;border-bottom:1px solid #274351}th{color:#f8cd80}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(230px,1fr));gap:12px}img{width:100%;display:block}details{margin:14px 0}summary{cursor:pointer;color:#7ee3d6}</style>
<small>14 DEC 2026 &nbsp; / &nbsp; GODOT 4.7.2 &nbsp; / &nbsp; MACOS · APPLE M5 PRO</small><h1>Crownfall &nbsp;·&nbsp; QA report</h1>"""
o+='<p><b>'+html.escape(v.strip().splitlines()[-1])+'</b> &nbsp; <a href="verify.log">Verification log</a></p>'
o+="""
<section><b>Performance</b> &nbsp; Crowded battles exceeded the 16.7 ms frame budget on both presets at the 95th percentile. Ultra also missed it on average. Recheck after profiling with an isolated GPU workload.<br><br>
<b>Test reliability</b> &nbsp; The combat harness holds fire after its selected weapon is empty. Both late Windrunner vs Runekeeper tests timed out with unused secondary ammunition. In a separate probe, calling the existing bot supply logic when empty resolved both sides in 59.95 and 58.90 seconds. <a href="trace.log">Trace</a> · <a href="repro.log">Recheck</a><br><br>
<b>Balance watch</b> &nbsp; Tide won both side-swapped games. Warriors won 40/48 close duels against Shooters and 48/64 against Wizards. The test starts 2.8 m apart and omits retreat, so it favors melee. Use more side swaps and varied starting ranges before changing balance.</section>
<h2>Full matches</h2>"""
o+=table(['Run','Duration','Outcome'],[['Standard simulation','43:10','Reached victory'],['2222 vs 3030','42:08','Tide · Regicide'],['3030 vs 2222','43:01','Tide · Siege']])
o+='<p>Mean 42:46 across three bot games. The two mirrored games each saw one dragon capture and a hero reach level 30. The four digits select Warrior, Shooter, Wizard and King lineages in order. <a href="pace0.log">First game</a> · <a href="pace1.log">Rematch</a></p>'
o+='<h2>Combat timing</h2><p>210 of 220 scripted duels ended within 30–90 seconds. Of the ten exceptions, two ended early, six ran long and two timed out. The timeout cases are included in the original counts. Five of eight 3v3 fights met the target, with the remaining three ending at 90.05, 92.65 and 95.90 seconds. <a href="duels.log">Duels</a> · <a href="fights.log">Team fights</a></p>'
o+=table(['Matchup','Within target','Range (s)'],[['Warrior vs Warrior','22/24','67.60–98.00'],['Warrior vs Shooter','48/48','38.05–89.05'],['Warrior vs Wizard','64/64','36.45–85.55'],['Shooter vs Shooter','10/12','37.80–120 cutoff'],['Shooter vs Wizard','44/48','28.45–95.90'],['Wizard vs Wizard','22/24','30.35–91.30']])
o+='<h2>Multiplayer and economy</h2><p>A dedicated server accepted eight headless clients on localhost. All 26 checks passed for slot assignment, roster visibility, opposing team privacy, continuing state updates, team chat and disconnect cleanup. The separate multiplayer suite passed 63 checks including reconnect and synthetic voice. <a href="eight.log">Full lobby</a></p>'
o+='<p>Four additional scripted battles rotated all eight seats and attempted 1,200 hero orders. All 185,844 repeated assertions passed across resource and ammo totals, King position, finite coordinates and opposing inventory and command privacy. A settlement damaged to 110/210 finished at 377.14/720. An enemy villager attacking a farm foundation gained no harvest job. <a href="mixed.log">Mixed battles</a> · <a href="probes.log">Construction</a></p>'
o+='<h2>Rendering and simulation</h2><p>Minimized 1280×800 forced draws while other tests ran. Each scenario used 30 warm-up and 120 measured frames. Army adds 64 units with repeated effects and camera motion. <a href="ultra.log">Ultra</a> · <a href="potato.log">Potato</a></p>'
o+=table(['Scene','Mean ms','95th percentile ms'],[[preset+' · '+label,a,b] for preset in ['Ultra','Potato'] for label,a,b in re.findall(r'(\w+) frame mean ([.\d]+) ms, p95 ([.\d]+)',Path(preset.lower()+'.log').read_text())])
o+='<p>With 260 additional units the simulation tick took 17.77 ms at the 95th percentile against a 50 ms budget. Team updates averaged 5,386 bytes compared with 14,596 for a full snapshot, excluding transport overhead. <a href="ticks.log">Ticks</a> · <a href="stream.log">Streams</a></p>'
o+=gallery(['Ultra-3','Potato-3'])
o+='<h2>Visual checks</h2><p>All 14 choices loaded with a solo player and seven bots. At 1280×720, 160 sampled Warrior and Wizard camera frames on the lowest and highest presets produced no large central white flashes. This brightness check cannot exclude intermittent or edge-only flicker. <a href="sweep.log">Sweep</a> · <a href="visual.log">Seat checks</a></p>'
o+=gallery(['menu','role0-0','role1-0','role2-0','role3-0'])
o+='<details><summary>Other lineages and panels</summary>'+gallery(sorted(f.stem for f in Path('.').glob('role*.png') if not f.stem.endswith('-0'))+[s+str(i) for s in ['orders','map','stats'] for i in range(4)])+'</details>'
o+='<h2>Suite results</h2>'+table(['Suite','Passed'],re.findall(r'^(test\w*\.gd) — (\d+) passed',v,re.M))
o+='<p>Local automated QA only. No production access, public network, physical microphone, eight human players or other GPU models tested. Sandboxed macOS probes logged a system certificate lookup warning. No external TLS behavior was tested.</p>'
Path('Crownfall-QA.html').write_text(o)
