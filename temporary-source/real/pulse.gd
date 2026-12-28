extends SceneTree
const Slope=preload("res://arcana_art.gd")

var failed=false
func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failed=true
  push_error(label)

func _initialize(): run.call_deferred()
func run():
 var game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.pick=2
 game.start("solo",false)
 var world=game.world
 var actor=world.Gait.new()
 world.add_child(actor)
 actor.assemble(world,"cavalry0",14)
 var c=actor.champion_rig
 var rig=c.rig
 actor.initialized=true
 var u={k="cavalry",wait=0.,hit=0.}
 for fps in [30.,60.,120.]:
  var peak_jump=0.
  var earliest=INF
  var latest=0.
  var contacts=0
  var minimum=INF
  var maximum=-INF
  var total=0
  var dt=1./fps
  for id in 12:
   c.steed.lead=sin(id*2.39+.4)
   c.shield_carry=.5+.5*sin(id*1.83+.36)
   actor.breath_time=id*1.7
   for grade in [-.48,0.,.48]:
    for roll in [-.27,0.,.27]:
     actor.rotation=Vector3(grade,0.,roll)
     var previous=[]
     var reached=false
     for j in range(-1,ceili(.57*fps)):
      u.wait=1. if j==0 else 0.
      actor.update_action(u,dt,-1.)
      c.animate(actor,null,0.)
      var sword=actor.to_local(c.equipment[0].global_position)
      var shield=actor.to_local(c.equipment[1].global_position)
      if j==-1: previous=[sword,shield]
      if j==0: peak_jump=maxf(peak_jump,maxf(sword.distance_to(previous[0]),shield.distance_to(previous[1])))
      if actor.strike>.99 and not reached:
       reached=true
       contacts+=1
       earliest=minf(earliest,j*dt)
       latest=maxf(latest,j*dt)
       minimum=minf(minimum,shield.x)
       maximum=maxf(maximum,sword.x)
      total+=1
  print("FPS ",fps," samples ",total," cue jump ",peak_jump," contact count ",contacts," first contact ",earliest," to ",latest," shield min ",minimum," sword max ",maximum)
 game.queue_free()
 await process_frame
 quit()
