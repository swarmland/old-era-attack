exec(open('.tmp/repair/change.py').read().split("change('shooter")[0])
change('match.gd','var obstacles=[]','''var obstacles=[]
# Static blockers cannot change cells during a turn. Build on first query,
# then include new foundations and walls created later in the same turn.
const BLOCK_CELL=20.
var blocker_cells={}
var indexed_blockers=0''')
change('match.gd',' obstacles.clear()',''' obstacles.clear()
 blocker_cells.clear()
 indexed_blockers=0''')
change('match.gd','func overlaps_solid(a,q):\n for b in (obstacles if indexing else u.values()):','''func blockers_in(start:Vector2,end:Vector2,padding:float):
 if not indexing: return u.values()
 while indexed_blockers<obstacles.size():
  var body=obstacles[indexed_blockers]
  var cell=Vector2i((body.p/BLOCK_CELL).floor())
  if not blocker_cells.has(cell): blocker_cells[cell]=[]
  blocker_cells[cell].append(body)
  indexed_blockers+=1
 var margin=Vector2.ONE*(max_radius+padding+.001)
 var lo=Vector2i(((start.min(end)-margin)/BLOCK_CELL).floor())
 var hi=Vector2i(((start.max(end)+margin)/BLOCK_CELL).floor())
 var nearby=[]
 for y in range(lo.y,hi.y+1):
  for x in range(lo.x,hi.x+1):
   var group=blocker_cells.get(Vector2i(x,y))
   if group: nearby.append_array(group)
 return nearby

func overlaps_solid(a,q):
 for b in blockers_in(q,q,a.r):''')
change('match.gd',' for o in (obstacles if indexing else u.values()):',' for o in blockers_in(a.p,b.p,0.):')
change('match.gd','  if Gear.concealed(b,d+b.r) or Gear.obscured(strikes,a.p,b.p): continue\n  if d>aggro and (not player or a.target!=b.id): continue','''  if d>aggro and (not player or a.target!=b.id): continue
  if Gear.concealed(b,d+b.r): continue''')
change('match.gd','  if score<best and stats[2]>6','  if score<best and not strikes.is_empty() and Gear.obscured(strikes,a.p,b.p): continue\n  if score<best and stats[2]>6')
change('test_turn_index.gd',' func walk(a,p,dt,speed):',''' func blockers_in(_start:Vector2,_end:Vector2,_padding:float):
  return obstacles if indexing else u.values()

 func walk(a,p,dt,speed):''')
