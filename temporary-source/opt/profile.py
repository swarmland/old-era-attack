import re
from pathlib import Path
d=Path('.tmp/opt/')
fns={'match':'tick tick_unit update_economy index_unit plan_turn select_target walk direct_step opponents_of resolve_contact separate_hero blocked blockers_in overlaps_solid','navigation':'plan make_grid waypoint terrain_grid','bots':'plan','vale':'work','guardians':'tick'}
for name in list(fns)+['benchmark']:
 s=Path(name+'.gd').read_text()
 if name=='benchmark':
  s=s.replace('for step in 300:', 'for step in 130:').replace('   stats(scenario','   print(Match.perf)\n   Match.perf.clear()\n   stats(scenario')
 else:
  s+='\nstatic var perf={}\n'
  for fn in fns[name].split():
   m=re.search(r'^(?:static )?func '+fn+r'\((.*?)\)(.*?):\n',s,re.M)
   if not m:continue
   args=','.join(x.split(':')[0].split('=')[0].strip() for x in m[1].split(','))
   k='"'+fn+'"'
   wrap=m[0]+f' var start_us=Time.get_ticks_usec()\n var _result=prof_{fn}({args})\n perf[{k}]=perf.get({k},0)+(Time.get_ticks_usec()-start_us)\n return _result\n\n'
   s=s[:m.start()]+wrap+s[m.start():].replace('func '+fn+'(', 'func prof_'+fn+'(',1)
  if name=='match':
   s=s.replace(' reset_index()\n if winner',' for group in [navigation.perf,Bots.perf,Vale.perf,Guardians.perf]:\n  for key in group: perf["sub"+key]=perf.get("sub"+key,0)+group[key]\n  group.clear()\n reset_index()\n if winner')
 for key in fns: s=s.replace('res://'+key+'.gd','res://.tmp/opt/'+key+'.gd')
 (d/(name+'.gd')).write_text(s)
