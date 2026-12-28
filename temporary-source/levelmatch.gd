extends SceneTree
const Harness=preload("res://balance.gd")
const Match=preload("res://match.gd")
func _init():
 var m=Match.new()
 for j in Harness.MAX_STEPS:
  m.tick(1./Harness.STEPS_PER_SECOND)
  m.effects.clear()
  if j%(Harness.STEPS_PER_SECOND*300)==0 or m.winner>=0:
   var stats=[]
   for slot in [0,2,4,6]:
    var a=m.u[slot]
    stats.append([a.level,a.kills,a.deaths,a.forged])
   print(int(m.clock)," winner ",m.winner," stats ",stats)
  if m.winner>=0: break
 quit(int(m.winner<0))
