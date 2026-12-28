from pathlib import Path
import re
files='hud hud_canvas hud_art hud_icons ui_finish welcome field_hud king_tools city_report rts_hud shooter_hud tactical_map'.split()
d=Path('.tmp/keep')
for name in files:
 s=Path(name+'.gd').read_text()
 for target in files:s=s.replace('res://'+target+'.gd','res://.tmp/keep/'+target+'.gd')
 s=re.sub(r'\bdraw_(rect|circle|arc|line|polyline|texture_rect|texture_rect_region|colored_polygon|polygon|string|set_transform)\(',r'log_\1(',s)
 if name=='hud_canvas':s+='\n'+(d/'logdraw').read_text()
 (d/(name+'.gd')).write_text(s)
