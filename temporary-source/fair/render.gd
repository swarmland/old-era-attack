extends SceneTree
const Match=preload("res://match.gd")
const Team=preload("res://team_view.gd")
const Stream=preload("res://state_stream.gd")
func _initialize(): run.call_deferred()
func run():
 var game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 for slot in 8:
  if slot: game.reset()
  var t=slot/4
  game.pick=slot%4
  game.side=t
  game.start("solo",false)
  var host=Match.new()
  host.humans[slot]=true
  var player=host.u[slot]
  var eye=player.p
  for i in 4:
   host.u[(1-t)*4+i].p=eye+Vector2(i+2,1)
  host.windup(host.u[(1-t)*4],eye,3,100.,1.)
  for kind in ["soldier","siege","villager","farm","wall","treant","scout","cavalry"]:
   host.spawn(kind,1-t,eye+Vector2(6,2))
  host.clock=host.Dragon.WAKE
  host.Dragon.update(host)
  var stream=Stream.new()
  var projector=Team.new()
  for frame in 5:
   if frame==3: player.p=host.Dragon.DEN+Vector2(0,4)
   var view=projector.build(host,t,[])
   stream.advance(view,[],frame+1)
   var last=frame if frame>0 else -1
   if not Stream.install(game.sim,slot,last,stream.frame(view,[],last),{}): quit(2)
   game.focus=player.p
   game.roster=frame==1
   game.hud.atlas.expanded=frame==2
   game.hud.atlas.water_view=frame==2 and game.pick==3
   game.camera(.016)
   game.world.render(game.sim,slot,.016)
   game.hud.queue_redraw()
   await process_frame
   RenderingServer.force_draw(false)
  print("Rendered slot ",slot)
 quit()
