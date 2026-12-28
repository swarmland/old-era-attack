from pathlib import Path
import re,html
exec(Path('makeearth.py').read_text())
s=Path('through142.md').read_text()
s=s.replace('[Compare squad movement]', '[Compare scorched ground](earth.html) · [Compare squad movement]',1).replace('contacts142.log','contacts147.log').replace('through135.md','through142.md',1)
new=Path('scores148.md').read_text()
s=s[:s.index('## All ten')] + new + '''

## Scorched ground

[Drag to compare in all three views](earth.html). The single-impact trial uses the same position, orientation and radius at 1.75 and 6 seconds, without troops crossing the mark. The combat trial uses the same starting positions and recorded simulation events at 0.95 and 2.45 seconds. Comparisons across versions use the same view. The simulation can differ between roles.

The effect reuses the terrain’s soil textures and the existing 54 clumps. Eleven now fall into the central hollow below ground level. The scorch extends into singed grass. A low wisp stays near the cooling coals. The ember glow uses shader emission and does not illuminate units. The depression is visual and does not change navigation.

Each row gives the new version’s mark score in first person, hero follow and command order. A and B were anonymous to the reviewers. See the raw reviews for the other version and overall scene ratings.

| Versions A / B | Change | Gemini | Claude |
|---|---|---|---|
| 144 / 143 | Shared soil maps, darker scorch | [7, 7, 6.5](earthreview144a.md) | [6.5, 6, 5.5](earthreview144b.md) |
| 144 / 145 | Interior clumps and brighter embers | [7.5, 7.5, 7.5](earthreview145a.md) | [6, 6, 5.5](earthreview145b.md) |
| 146 / 145 | Wider scorch and less mottled ash | [6.5, 6.5, 6.5](earthreview146a.md) | [6, 6, 5.5](earthreview146b.md) |
| 146 / 147 | Broken rim and cooling wisp | [7.5, 7.5, 7](earthreview147a.md) | [7, 6.5, 6](earthreview147b.md) |
''' + Path('marks148.md').read_text() + '''

The headless Godot run passed 2,837 checks in 17 suites, including 73 sound checks. New assertions cover shared soil textures across graphics tiers and clumps inside the cut. The WebGL captures use dummy audio. The engine logged a certificate warning in native tests and a worker cleanup error after the final captures. Neither establishes frame rate on a player’s machine. [Verification log](verified147.log)

## Earlier broad review

''' +s[s.index('[Gemini](p140a.md)'):]
Path('results.md').write_text(s)
p=Path('index.html')
g=p.read_text().replace('pass140/','pass147/').replace('p140','p147').replace('Round 140','Round 147').replace('selected value="pass127"','selected value="pass140">Before ground changes</option><option value="pass127"').replace("if(key==='orders')btn.click()","if(key==='after')btn.click()")
rows=[r for r in new.splitlines() if r.startswith('| ') and r.count('|')==5][1:]
assert len(rows)==10
body=''.join('<tr>'+''.join('<td>'+html.escape(t.strip())+'</td>' for t in r.split('|')[1:-1])+'</tr>' for r in rows)
p.write_text(re.sub('<tbody>.*?</tbody>','<tbody>'+body+'</tbody>',g))
