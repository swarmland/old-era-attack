from pathlib import Path
p=Path('match.gd')
s=p.read_text()
main='extends RefCounted\n'
for token in ['const Roster=', 'const SITES =','const BASES =','var u =']:
 line=next(line for line in s.splitlines(True) if line.startswith(token))
 s=s.replace(line,'')
 main+=line
i=s.index('var indexing=false')
j=s.index('var banks =')
main+=s[i:j]
s=s[:i]+s[j:]
i=s.index('func blockers_in(')
j=s.index('func overlaps_solid(')
main+=s[i:j]
s=s[:i]+s[j:]
main=main.replace('var indexing=false','''# The turn index is private to the simulation. Keep spawn order throughout:
# each contact moves the point used for the next test and target ties go to
# the first candidate. Health always comes from the live dictionaries.
var indexing=false
var retained=false
var teams:Array[int]=[]
var kinds:Array[String]=[]
var ids:Array[int]=[]''')
main=main.replace('func index_unit(b):\n if b.k','''# Most turns only change positions. Reconcile external moves (recalls,
# commands, etc.) and rebuild only after a structural change. Opening an
# index manually still starts from an empty set, as used by route tests.
func begin_index(turns):
 if retained and _sync_positions(turns):
  retained=false
  indexing=true
  return
 reset_index()
 indexing=true
 for unit in turns: index_unit(unit)

func _sync_positions(turns):
 var i=0
 for unit in turns:
  if unit.k=="water": continue
  if i>=bodies.size() or not is_same(bodies[i],unit): return false
  if ids[i]!=unit.id or teams[i]!=unit.t or kinds[i]!=unit.k or radii[i]!=unit.r: return false
  if positions[i]!=unit.p:
   _relocate(i,unit.p)
   blocker_cells.clear()
   indexed_blockers=0
  i+=1
 return i==bodies.size()

func index_unit(b):
 if retained:
  reset_index()
  indexing=true
 if b.k''').replace(' positions.append(b.p)',' ids.append(b.id)\n teams.append(b.t)\n kinds.append(b.k)\n positions.append(b.p)').replace(' positions.clear()',' retained=false\n ids.clear()\n teams.clear()\n kinds.clear()\n positions.clear()').replace('and bodies[i].t!=team','and teams[i]!=team')
main=main.replace('  for key','  for key')
s=s.replace('extends RefCounted','extends "res://turn_index.gd"',1).replace(' indexing=true\n for unit in turns: index_unit(unit)',' begin_index(turns)').replace(' reset_index()\n if winner<0:', ''' indexing=false
 retained=true
 if winner<0:''')
s=s.replace('# Per-turn lookup lists preserve spawn order, including ties for closest\n# target. Store references so movement and deaths are immediately visible.\n','')
Path('turn_index.gd').write_text(main.rstrip()+'\n')
p.write_text(s)
