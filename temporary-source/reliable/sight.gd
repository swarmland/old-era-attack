extends RefCounted

# Build from living friendly observers once per rendered frame or team update.
var observers:Array[Vector2]=[]
var radii:Array[float]=[]

func rebuild(sim,units,team:int):
 observers.clear()
 radii.clear()
 for unit in units:
  if unit.t==team and unit.hp>0:
   observers.append(unit.p)
   var radius=sim.sight_radius(unit)
   radii.append(radius*radius)

func contains(p:Vector2) -> bool:
 for i in observers.size():
  if observers[i].distance_squared_to(p)<radii[i]: return true
 return false
