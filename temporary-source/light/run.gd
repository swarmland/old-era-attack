extends SceneTree
var g
var result=0

func save_frame(key):
 if root.get_texture().get_image().save_png("res://.tmp/light/"+OS.get_cmdline_user_args()[0]+"/"+key+".png")!=OK:
  push_error("Failed to save "+key)
  result=1

func _initialize(): play.call_deferred()
func shot(k,role,p,pitch,yaw=-PI/2,zoom=33.):
 if g.me>=0: g.reset()
 g.pick=role
 if "hud" in OS.get_cmdline_user_args():
  g.hud.compact=k=="play-compact"
  g.choose_lineage({"play-warrior":1,"play-shooter":2,"play-king":2,"play-storm":3}.get(k,0))
 g.start("solo",false)
 if k=="play-storm":
  var hero=g.sim.u[role]
  hero.hp=roundf(hero.cap*.19)
  hero.mana=15
  hero.cd[1]=2.1
  hero.cd[3]=8.8
  hero.xp=61
  hero.items=["Power","Vitality"]
 if k=="play-warrior" and "hud" in OS.get_cmdline_user_args():
  g.sim.u[role].momentum=3
  g.sim.u[role].expires=4.
 g.world.showcase(-1,0,0.,0)
 if k=="grove":
  var elder=g.sim.spawn("treant",0,Vector2(-15.,-1.3))
  elder.face=-PI/2
  var titan=g.sim.spawn("treant",0,Vector2(-14.,2.3))
  titan.school=g.sim.Roster.Race.DWARF
  titan.face=-PI/2
 g.sim.u[role].p=p
 g.sim.u[role].goal=p
 if k.begins_with("play-rescue"):
  var body=g.sim.u[2]
  var helper=g.sim.u[0]
  helper.p=p
  helper.goal=p
  body.p=p+Vector2(2.,0.)
  body.level=7
  g.sim.hurt(g.sim.u[4],body,body.cap)
  if k!="play-rescue-pickup": g.sim.command(0,g.Cmd.RESCUE,Vector2.ZERO)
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
 if k=="spells":
  for i in 3:
   var q=Vector2(2.,-5.+5*i)
   g.sim.fx(q,q,[Color.ORANGE,Color.AQUAMARINE,Color("ae7aff")][i],3.)
   g.sim.fx(q-Vector2(7.,2.),q,Color.GOLD)
 if k=="play-dragon-breath":
  var boss=g.sim.u[g.sim.raid.id]
  boss.wait=.64
  g.sim.fx(boss.p,boss.p+Vector2(4.,10.),g.sim.Dragon.FIRE)
  g.sim.fx(boss.p+Vector2(4.,10.),boss.p+Vector2(4.,10.),g.sim.Dragon.FIRE,2.24)
 for j in (5 if k=="play-dragon-breath" else 12):
  g.camera(.016)
  if "hud" in OS.get_cmdline_user_args(): g.preview_spell()
  g.world.render(g.sim,g.me,.016)
  if g.hud.visible: g.hud.queue_redraw()
  await process_frame
  RenderingServer.force_draw(false)
  if j==3: g.set_meta("start",Time.get_ticks_usec())
 print("VIEW ",k," ",(Time.get_ticks_usec()-g.get_meta("start"))/8000.," ms ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
 save_frame(k)
func play():
 DirAccess.make_dir_recursive_absolute("res://.tmp/light/"+OS.get_cmdline_user_args()[0])
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 for j in 6:
  g._process(.016)
  await process_frame
  RenderingServer.force_draw(false)
 g.set_graphics(int(OS.get_cmdline_user_args()[1]))
 g.graphics_notice=0
 await shot("bridge",2,Vector2(-248,157),-.15,-1.3)
 await shot("coast",3,Vector2(-237,157),-.1,0.,49.)
 await shot("forest",2,Vector2(-16.,-10.),-.24,-.95)
 await shot("dragon",1,Vector2(0,-33),.14,0.)
 await shot("city",3,Vector2(-288,156),-.1,-PI/2,37.)
 await shot("court",2,Vector2(-268,156),-.08,PI/2)
 await shot("ridge",1,Vector2(1,-24),.18,0.)
 await shot("river",1,Vector2(-3.7,-8.),-.15,-.49)
 await shot("plain",2,Vector2(92.,48.),-.15,-1.8)
 await shot("spells",2,Vector2(-7.,0.),-.19)
 await shot("warrior",0,Vector2(-277.,154.),-.1)
 quit(result)
