extends SceneTree

const Match=preload("res://match.gd")

# Reference path reads live positions, with no cached range rejection.
class FullScan extends Match:
 func opponents_of(team:int,_origin:Vector2=Vector2.ZERO,_reach:float=INF) -> Array:
  return super.opponents_of(team)

 func walk(a,p,dt,speed):
  var was_indexing=indexing
  indexing=false
  super.walk(a,p,dt,speed)
  indexing=was_indexing

func _initialize():
 var indexed=Match.new()
 var reference=FullScan.new()
 for sim in [indexed,reference]:
  for i in 40:
   sim.spawn("archer" if i%3==0 else "soldier",i%2,Vector2(3+i%5,i/5-4)*(1-2*(i%2)))
  sim.u[0].hp=0
  sim.u[0].respawn=.15
  sim.u[0].p=Vector2.ZERO
 for step in 100:
  indexed.tick(.05)
  reference.tick(.05)
  if indexed.u!=reference.u or indexed.effects!=reference.effects or indexed.strikes!=reference.strikes:
   push_error("Turn index diverged at tick %d"%step)
   quit(1)
   return
  indexed.effects.clear()
  reference.effects.clear()
 print("PASS Movement, respawns and targeting match live scans for 100 ticks")
 quit()
