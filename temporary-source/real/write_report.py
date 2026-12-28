from pathlib import Path
import re
def read(name):
 return Path(name).read_text()
reports=read('through9.md').split("## Latest")[0].rstrip()+"\n"+read("round10.md")+read("overview11.md").splitlines()[0]+"""
| Road lighting and torn soil | [5 / 6 / 6.5](p12a.md) | [5 / 5.5 / 5](p12b.md) |
| Cold ash, tread shapes and stone dust | [5 / 6 / 6](p13a.md) | [5 / 6 / 4–5](p13b.md) |
| Grass compression and scuffs | [5 / 6 / 5](p14a.md) | [5 / 6 / 5](p14b.md) |
"""
reports=reports.replace('[Interactive comparison](index.html)', '[Compare the eight scenes](index.html) · [Inspect nine impact frames](sequence.html)')
reports+=read("scores15.md")
reports+="""
## How to interpret the movement checks

The [nine-frame viewer](sequence.html) shows three runs at matching simulation times. The camera is closer than the standard command camera and the HUD is hidden. The two scripted runs move troops directly through coordinates. Only those two isolate the grass change. The [latest run](walk.gd) uses the game’s movement, pathfinding and collision handling toward staged destinations. It also includes a mounted reaction to heavy damage. Different paths make its scores unsuitable for measuring the isolated effect of a single change.

The [original sequence](sequence10.log) had an active mark at eight seconds. Both reviewers thought the ground looked clean then. A later build separates ember light from the ash and retains cold char for up to 24 seconds. In the [latest capture](walk15.log), the camera samples through 10.08 seconds. Automated checks cover recovery beyond that. The 256 × 256 pressure field covers 48 metres around the camera, with no more than 52 visible tracks on Ultra. Both grass distances and the ground use the same texture.

The first-person log confirms all three foreground assets loaded. The appearance of the models is still a concern. A single-scene summit preview logged a worker allocation error at shutdown. The full [gameplay run](pass15.log) and [movement run](walk15.log) completed without that error.

"""
v=read("verification.md").replace("1,085","1,090").replace("493, motion 148","496, motion 150")
reports+=v
for url in re.findall(r'\]\(([^)]+)\)',reports): assert Path(url).is_file(), url
Path('results.md').write_text(reports)
