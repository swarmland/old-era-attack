from pathlib import Path
s=Path('through32.md').read_text().replace('through28.md','through32.md').replace('uses round 31','uses round 35').replace('(p31b.md) |','(p31b.md) |\n| Physical impacts and prints | [5 / 6 / 5](p35a.md) | [5 / 5 / 4.5](p35b.md) |')
a=s.index('| Objective |');b=s.index('## Endings under');rows=s[a:b].strip().splitlines()
def extend(rows,values):
 out=[]
 for row,v in zip(rows,values,strict=True):
  parts=row.split('|');parts.insert(-2,' '+v+' ');out.append('|'.join(parts))
 return '\n'.join(out)+'\n\n'
s=s[:a]+extend(rows,['Round 35','---','7 / 6','5 / 5','5 / 6','6 / 5','Unrated','6 / 7','6 / 6','7 / 6','8 / 7','7 / 7'])+s[b:]
a=s.index('Both reviewers recognized')
s=s[:a].rstrip()+'''
| Initial broken turf · [Gemini](walkcheck33a.md) / [Claude](walkcheck33b.md) | 5 / 6 | 3 / 4 | 4 / 3 | 3 / 4 |
| Paired hoofprints · [Gemini](walkcheck34a.md) / [Claude](walkcheck34b.md) | 5 / 5 | 4 / 6 | 3 / 4 | 5 / 5 |
| Connected earth rim · [Gemini](walkcheck35a.md) / [Claude](walkcheck35b.md) | 6 / 5 | 4 / 5 | 5 / 3 | 7 / 6 |
| GPU timing · [Gemini](walkcheck38a.md) / [Claude](walkcheck38b.md) | 5 / 4 | 4 / 5 | 4 / 1 | 6 / 6 |

The reviewers disagreed about the prints. Gemini saw large ovals, while Claude saw none. The [capture log](walk38.log) confirms 103 active tracks at 8.04 seconds. Counting them does not tell us if players can see them. The [pixel comparison](pixels.log) found identical starting frames followed by widespread differences, so these runs cannot isolate the effect of the timing change.

## Mounted fall

[Compare three versions](rider.html). The [fixture](rider.gd) applies lethal damage directly, with a fixed camera and stationary bystanders. There is no attack animation in this test. The scores reflect that missing cause, the short fall and the stiff final poses. For a separate nonlethal case the [pose probe](probe-37.log) measured a strong mounted reaction that was hard to spot in the crowded formation.

| Version | Weight | Impact readability | World realism |
| --- | --- | --- | --- |
| Initial separation · [Gemini](ridecheck36a.md) / [Claude](ridecheck36b.md) | 4 / 3 | 2 / 4 | 5 / 4 |
| Separate shadows and longer rest · [Gemini](ridecheck37a.md) / [Claude](ridecheck37b.md) | 4 / 4 | 2 / 3 | 5 / 5 |
| Earlier separation and flash · [Gemini](ridecheck38a.md) / [Claude](ridecheck38b.md) | 5 / 4 | 2 / 3 | 5 / 5 |

'''+s[a:].replace('Both reviewers recognized the cast shadows and scuffs.','In the earlier movement study both reviewers recognized the cast shadows and scuffs.')
s=s.replace('shows six runs','shows ten runs').replace('walk23.log','walk38.log').replace('52 simultaneous','156 simultaneous').replace('pass23.log','pass35.log').replace('## What changed in the game','''## What changed in the game

- [Impacts](../../ejecta.gd) throw 54 clods and leave an irregular bank of earth made of 80 joined sections. The [mount](../../steed.gd) uses animated hoof positions for the paired tracks. Heavy hits briefly slow turning and displace the recovery step.
- The [fall](../../collapse.gd) preserves the interrupted pose, folds the legs and separates rider and horse. Each has a contact shadow. Visible fallen troops can remain for 5.5 seconds within the existing display budget.
- [Footprints](../../impacts.gd) now age in a shader. Eviction moves the last active slot into the gap. At 156 prints, median CPU time per update fell from [90.71 µs](print-before.log) to [1.53 µs](print-after38.log) in the [isolated test](printbench.gd).''')
s=s.replace('1,978','2,001').replace('had 542','had 550').replace('motion 164','motion 175').replace('champion 270','champion 274').replace('272 comparison','288 comparison').replace('54 distinct movement frames','90 movement and 27 mounted fall frames')
s=s[:s.index('The [latest CPU')]+'''The [round 38 CPU benchmark](bench38.log) averaged 2.27, 1.61 and 3.34 ms per update for first person, hero and command. The [prior run](benchmark-37.log) averaged 3.97, 2.87 and 6.34 ms. Machine load varied. The footprint savings explain only a small fraction of the difference. Both runs produced the same simulation hashes. '''+s[s.index('Native headless mode'):]
Path('results.md').write_text(s)
