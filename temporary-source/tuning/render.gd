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
 if "siege" in k:
  var m=g.sim
  m.clock=1430.
  m.Dragon.update(m)
  m.feed.clear()
  m.shrine.opens=m.clock+9.
  var f=m.crowns[0].fort
  f.ready=true
  f.opened=1320.
  f.study=m.Fort.RESEARCH
  f.held=2
  f.next_engine=m.clock+38.
  m.spawn("armory",0,Vector2(-82,-18))
  m.spawn("academy",0,Vector2(-86,14))
  var engine=m.spawn("siege",0,Vector2(59.,1.))
  engine.job=-2
  engine.cap=3500.
  engine.hp=3100.
  var foe=m.crowns[1].fort
  m.hurt(engine,m.u[foe.keep],740.)
  m.u[2].p=Vector2(56.,-2.)
  m.u[0].p=Vector2(63.,0)
 g.pitch=pitch
 g.yaw=yaw
 g.focus=Vector2(61.,0) if role==3 else p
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
 await shot("play-siege",2,Vector2(56.,-2.),-.16)
 await shot("play-siege-king",3,Vector2(-81.,0.),-.1,-PI/2,28.)
 g.queue_free()
 await create_timer(.3).timeout
 quit(result)
