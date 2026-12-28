from pathlib import Path
import re
s=Path('through18.md').read_text()
s=s[:s.index('## All ten objectives')].rstrip()+"""
| Slope mapping and hoof shadows | [5 / 6 / 6](p19a.md) | [5 / 5.5 / 4.5](p19b.md) |
| Rock shelves and mist | [5 / 6 / 5](p20a.md) | [5 / 5.5 / 5](p20b.md) |
| Beveled bridge and cooling debris | [POV](p21a.md) | [5 / 5 / 4](p21b.md) |

## All ten objectives

Each pair lists Gemini first and Claude second. Tactical UI readability scored UI_SCORE / 7.5 in round 21. Scores can change even between similar scenes. Commands scored 8 from both in round 18 and fell below the threshold in subsequent reviews. [Round 18 details](through18.md)

| Objective | Round 19 | Round 20 | Round 21 | Remaining issue |
| --- | --- | --- | --- | --- |
| Camera and perspective | 7 / 6 | 7 / 6 | A1 / 6 | Foreground scale, small hero |
| Weight and grounding | 5.5 / 5 | 5 / 5 | A2 / 5 | Rigid ranks, weak footing on inclines |
| Hit feedback | 5 / 4 | 5 / 4 | A3 / 5 | Reaction hard to see behind the flash |
| Terrain and water | 6.5 / 6 | 6 / 5.5 | A4 / 5.5 | Slope transitions and stretched surfaces |
| Spatial audio and footfalls | Unrated | Unrated | Unrated | See sequence scores and stereo measurements below |
| Construction | 7.5 / 7 | 7 / 6 | A6 / 7 | Limited visible activity around the builder |
| Impact marks | 5 / 4 | 6 / 5.5 | A7 / 4.5 | Scorch appears flat at a distance |
| Atmosphere and lighting | 7 / 6.5 | 7 / 6.5 | A8 / 6 | Overhead light lacks depth |
| Commands | 7.5 / 7 | 8 / 7 | A9 / 7 | March and Attack move label the same order |
| Match ending | 7.5 / 8 | 6 / 7 | A10 / 7.5 | Little change on the battlefield |

## Independent sequence checks

"""+s[s.index('The numbers in each cell are Gemini'):]
s=s.replace('Both reviewers saw the mark at ten seconds.', '''| Game movement with glowing debris · [Gemini](walkcheck21a.md) / [Claude](walkcheck21b.md) | 5 / 4 | 3 / 5 | 4 / 3 | 6 / 6 |

Both reviewers saw the mark at ten seconds.''').replace('6 / 5 |\n\n| Game movement','6 / 5 |\n| Game movement')
s=s.replace('shows three runs','shows four runs').replace('walk15.log','walk21.log').replace('pass15.log','pass21.log')
s=s.replace('## Verification','''- The [round 19 scene](pass19.log) adds animated hoof shadows and measures distance over the slope for paving coordinates. The [round 20 scene](pass20.log) adds shelves and a layer of low mist between near geometry and the skyline.
- Bridge stones have recessed joints and individually beveled edges. Impact marks gain a dark core with brighter fissures, glowing fragments and longer smoke. The nine-frame run preceded the bridge edit. The eight-scene run includes both changes.

## Verification''')
s=s.replace('1,096','1,103').replace('499, motion 153','502, motion 157').replace('bench17.log','bench21.log').replace('3.51, 2.85 and 4.89','2.42, 2.12 and 4.64')
s=s.replace('The [stereo capture]', 'One intermediate graphics run reported 12 leaked objects at exit. The [verbose rerun](gfx19.log) and the two subsequent graphics runs did not reproduce it. The gallery test decoded 208 images and checked 36 distinct sequence frames. All submitted review frames matched the originals byte for byte.\n\nThe [stereo capture]')
for url in re.findall(r'\]\(([^)]+)\)',s): assert Path(url).is_file(),url
Path('draft21.md').write_text(s)
