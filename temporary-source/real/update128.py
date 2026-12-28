from pathlib import Path
p=Path('summit.html')
p.write_text(p.read_text().replace('selected value="128"','value="128"').replace('option value="127"','option selected value="127"').replace('128 · Soil and grass','128 · Soil and grass trial'))
p=Path('results.md')
s=p.read_text().replace('contacts101.', 'contacts128.').replace('verified127.log','verified128.log')
s=s.replace('## Summit and rider changes','''The largest shared gaps are slope contact and the visibility of a hit. The staged battle shows units standing close together. It cannot establish whether their movement and reactions work in play. The separate movement tests below check their timing.

## Summit and rider changes''')
s=s.replace('[Earlier eight-scene review','''| 128 | 128 / 127 | Tested extra soil in recesses and a softer road edge | [Gemini](gradecheck128a.md) · [Claude](gradecheck128b.md) |

Both reviewers raised the first-person summit scene from 5 to 6 and terrain material from 4 to 6 in the direct 111 versus 127 comparison. Gemini preferred 127 from all three cameras. Claude preferred the old summit in follow and command views. The weaker shadow beneath individual boots remains visible even when the feet pass the height checks.

[Earlier eight-scene review''').replace('gradecheck127b.md) |\n\n| 128','gradecheck127b.md) |\n| 128')
s=s.replace('Still images cannot','Headless Chrome checked 896 image loads in the broad gallery, 42 summit images and three audio durations. Still images cannot')
p.write_text(s)
