extends RefCounted

# Rebuild per view. Broad phase only narrows the candidate set. The exact
# radius check below is shared by fog, scouting and team snapshots.
const Gear=preload("res://sim/arsenal.gd")
var smoke=[]
const CELL=32.
var observers:Array[Vector2]=[]
var radii:Array[float]=[]
var cells={}
var answers={}

func rebuild(sim,units,team:int):
 smoke=sim.strikes.filter(func(s): return s.get("cloud",false))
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

# A large terrain feature becomes visible as soon as either edge touches sight.
func overlaps(p:Vector2,radius:float) -> bool:
 for i in observers.size():
  var reach=sqrt(radii[i])+radius
  if p.distance_squared_to(observers[i])<=reach*reach: return true
 return false

func detects(unit):
 if not unit.get("prone",false) and smoke.is_empty(): return contains(unit.p)
 for i in cells.get(Vector2i(floori(unit.p.x/CELL),floori(unit.p.y/CELL)),[]):
  var d=observers[i].distance_squared_to(unit.p)
  if d>=radii[i] or (unit.get("prone",false) and d>Gear.DETECT*Gear.DETECT): continue
  if not Gear.obscured(smoke,observers[i],unit.p): return true
 return false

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
