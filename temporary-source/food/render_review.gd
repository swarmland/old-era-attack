extends SceneTree
var g
var result=0

func save_frame(key):
 if root.get_texture().get_image().save_png("res://.tmp/review/"+key+".png")!=OK:
  push_error("Failed to save "+key)
  result=1

func _initialize(): play.call_deferred()
func shot(k,role,p,pitch,yaw=-PI/2,zoom=33.):
 if g.me>=0: g.reset()
 g.pick=role
 g.start("solo",false)
 g.world.showcase(-1,0,0.,0)
 if k=="grove":
  var elder=g.sim.spawn("treant",0,Vector2(-15.,-1.3))
  elder.face=-PI/2
  var titan=g.sim.spawn("treant",0,Vector2(-14.,2.3))
  titan.school=g.sim.Wizard.Race.DWARF
  titan.face=-PI/2
 g.sim.u[role].p=p
 g.sim.u[role].goal=p
 if "dragon" in k:
  g.sim.clock=g.sim.Dragon.WAKE
  g.sim.Dragon.update(g.sim)
  g.sim.Dragon.provoke(g.sim)
  if k=="play-dragon-scale":
   g.sim.hurt(g.sim.u[role],g.sim.u[g.sim.raid.id],9999.)
  g.sim.u[role].face=PI
  g.sim.shrine.opens=g.sim.clock+20.
 g.pitch=pitch
 g.yaw=yaw
 g.focus=p
 g.zoom=zoom
 g.hud.visible=k.begins_with("play-")
 g.hud.atlas.expanded=k in ["play-map","play-dragon-map"]
 for j in 12:
  g.camera(.016)
  g.world.render(g.sim,g.me,.016)
  if g.hud.visible: g.hud.queue_redraw()
  await process_frame
  RenderingServer.force_draw(false)
 save_frame(k)
func play():
 if DirAccess.make_dir_recursive_absolute("res://.tmp/review")!=OK:
  push_error("Could not create review directory")
  quit(1)
  return
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 for j in 6:
  g._process(.016)
  await process_frame
  RenderingServer.force_draw(false)
 save_frame("lobby")
 await shot("dragon",2,Vector2(1,-35),-.14,0.)
 await shot("play-dragon",1,Vector2(0,-33),.14,0.)
 await shot("play-dragon-scale",2,Vector2(1,-35),-.14,0.)
 await shot("play-dragon-map",3,Vector2(-81.,0),-.1,-PI/2,35.)
 await shot("crossing",2,Vector2(-6,.5),-.32)
 await shot("west",2,Vector2(6.,-.5),-.32,PI*.5)
 await shot("forest",2,Vector2(-16.,-10.),-.24,-.95)
 await shot("citadel",2,Vector2(-62.,0),-.1,PI*.5)
 await shot("court",2,Vector2(-78.,0),-.26,PI*.5)
 await shot("city",3,Vector2(-79.,0),-.1,-PI/2,27.)
 await shot("vale",0,Vector2(-7.,8.),-.1)
 await shot("river",2,Vector2(-5.8,-6.),-.28,-1.08)
 await shot("grove",2,Vector2(-21.,0.),-.19)
 await shot("play-wizard",2,Vector2(-6,.5),-.32)
 await shot("play-king",3,Vector2(-79.,0),-.1,-PI/2,27.)
 await shot("play-shooter",1,Vector2(-20.,-.5),-.085)
 await shot("play-warrior",0,Vector2(0,15),-.1)
 await shot("play-map",3,Vector2(-81.,0),-.1,-PI/2,35.)
 g.queue_free()
 await create_timer(.3).timeout
 quit(result)
