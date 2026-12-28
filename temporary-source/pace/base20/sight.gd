extends RefCounted

# Rebuild per view. Broad phase only narrows the candidate set. The exact
# radius check below is shared by fog, scouting and team snapshots.
const CELL=32.
var observers:Array[Vector2]=[]
var radii:Array[float]=[]
var cells={}
var answers={}

func rebuild(sim,units,team:int):
 observers.clear()
 radii.clear()
 cells.clear()
 answers.clear()
 for unit in units:
  if unit.t!=team or unit.hp<=0: continue
  var radius:int=sim.sight_radius(unit)
  var p:Vector2=unit.p
  var index=observers.size()
  observers.append(p)
  radii.append(radius*radius)
  for y in range(floori((p.y-radius)/CELL),floori((p.y+radius)/CELL)+1):
   for x in range(floori((p.x-radius)/CELL),floori((p.x+radius)/CELL)+1):
    var key=Vector2i(x,y)
    if not cells.has(key): cells[key]=[]
    cells[key].append(index)

func contains(p:Vector2) -> bool:
 if answers.has(p): return answers[p]
 var nearby=cells.get(Vector2i(floori(p.x/CELL),floori(p.y/CELL)))
 if nearby:
  for i in nearby:
   if p.distance_squared_to(observers[i])<radii[i]:
    answers[p]=true
    return true
 answers[p]=false
 return false
