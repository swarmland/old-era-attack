extends SceneTree
var g
var result=0
const ROUTE=[
 ["play-warrior",0,Vector2(-389.,239.),-.1],
 ["play-king",3,Vector2(-408,240),-.1,-PI/2,37.],
 ["play-shooter",1,Vector2(-392,244),.06,1.35],
 ["play-storm",2,Vector2(-16.,-10.),-.24,-.95],
 ["city",3,Vector2(-408,240),-.1,-PI/2,37.],
 ["forest",2,Vector2(-16.,-10.),-.24,-.95],
 ["field",0,Vector2(-397.,238.),-.1],
 ["plain",2,Vector2(92.,48.),-.15,-1.8],
 ["river",1,Vector2(-3.7,-8.),-.15,-.49],
 ["shore",2,Vector2(-352,244),0.],
 ["fleet",2,Vector2(-359.,237.),0.],
 ["knight",0,Vector2(-389.,239.),0.],
 ["portrait",2,Vector2(-389.,239.),0.],
 ["coast",3,Vector2(-357,241),-.1,0.,49.],
 ["ridge",1,Vector2(1,-24),.18,0.],
 ["pine",1,Vector2(-23.,-5.),.24,-1.34],
 ["gate",1,Vector2(-392,244),.06,1.35],
 ["dragon-mage",2,Vector2(2,-39),0.],
 ["dragon-ranger",1,Vector2(2,-39),.20,.25],
 ["dragon-detail",2,Vector2(0,-39),0.]]


func save_frame(key):
 if root.get_texture().get_image().save_png("res://.tmp/review/"+key+".png")!=OK:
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
 g.address.hide()
 if k=="play-storm":
  var hero=g.sim.u[role]
  hero.hp=roundf(hero.cap*.19)
  hero.mana=15
  hero.cd[1]=2.1
  hero.cd[3]=8.8
  hero.xp=61
  hero.items=["Power","Vitality"]
 if k=="play-warrior" and "hud" in OS.get_cmdline_user_args():
  g.sim.u[role].level=10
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
  g.sim.hurt(g.sim.u[4],body,body.cap*3.)
  g.sim.tick_unit(body,1.) # Show the rescue HUD after the fall settles.
  if k!="play-rescue-pickup": g.sim.command(0,g.Cmd.RESCUE,Vector2.ZERO)
  if k in ["play-rescue-channel","play-rescue-passenger"]:
   g.sim.command(0,g.Cmd.RECALL,helper.p)
   g.sim.channel(helper,1.)
  if body.hp>0 or (k!="play-rescue-pickup" and body.get("carrier",-1)!=helper.id):
   push_error("Rescue preview needs a fallen ally: "+k)
   result=1
 if "dragon" in k:
  g.sim.clock=g.sim.Dragon.WAKE
  g.sim.Dragon.update(g.sim)
  g.sim.Dragon.provoke(g.sim)
  if k=="play-dragon-scale":
   g.sim.hurt(g.sim.u[role],g.sim.u[g.sim.raid.id],9999.)
  g.sim.u[role].face=PI
  g.sim.shrine.opens=g.sim.clock+20.
 if k=="fleet":
  for j in 2:
   var boat=g.sim.spawn(["transport","warship"][j],0,Vector2(-351.+6*j,251.-3*j))
   boat.face=.55
 if k in ["portrait","knight"]: g.sim.u[role].face=0.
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
  if k in ["shore","fleet","portrait","knight","dragon-detail"]:
   var cam=g.world.cam
   cam.projection=Camera3D.PROJECTION_PERSPECTIVE
   cam.fov=43
   var aim=g.world.pos(p,1.27)
   var delta=Vector3(1.4,.15,3.7)
   if k=="knight" and "vanguard" in OS.get_cmdline_user_args():
    aim.y=1.48
    delta=Vector3(-1.67,.28,4.26)
   if k=="fleet":
    aim=Vector3(-348,0.,249)
    delta=Vector3(-3,5,13)
   elif k=="shore":
    aim=Vector3(-350,0.,244)
    delta=Vector3(7,4,8)
   elif k=="dragon-detail":
    aim=g.world.pos(g.sim.Dragon.DEN,3.3)
    delta=Vector3(4.,.54,9.)
   cam.position=aim+delta
   cam.look_at(aim)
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
 if "route" in OS.get_cmdline_user_args():
  g.graphics_notice=0
  for scene in ROUTE:
   await shot.callv(scene)
   print("Review ",scene[0]," tier ",g.world.detail," camera ",g.world.cam.transform)
  g.queue_free()
  await create_timer(.3).timeout
  quit(result)
  return
 for j in 6:
  g._process(.016)
  await process_frame
  RenderingServer.force_draw(false)
 save_frame("lobby")
 if "vanguard" in OS.get_cmdline_user_args():
  await shot("play-vanguard",0,Vector2(-397.,238.),-.1)
  await shot("knight",0,Vector2(-389.,239.),0.)
  g.queue_free()
  await create_timer(.3).timeout
  quit(result)
  return
 if "realism" in OS.get_cmdline_user_args():
  g.graphics_notice=0
  await shot("bridge",2,Vector2(-368,241),-.15,-1.3)
  await shot("coast",3,Vector2(-357,241),-.1,0.,49.)
  await shot("forest",2,Vector2(-16.,-10.),-.24,-.95)
  await shot("dragon",1,Vector2(0,-33),.14,0.)
  await shot("city",3,Vector2(-408,240),-.1,-PI/2,37.)
  await shot("court",2,Vector2(-388,240),-.08,PI/2)
  await shot("ridge",1,Vector2(1,-24),.18,0.)
  await shot("river",1,Vector2(-3.7,-8.),-.15,-.49)
  await shot("plain",2,Vector2(92.,48.),-.15,-1.8)
  await shot("spells",2,Vector2(-7.,0.),-.19)
  await shot("warrior",0,Vector2(-397.,238.),-.1)
  await shot("play-dragon-breath",1,Vector2(0,-33),.14,0.)
  await shot("fleet",2,Vector2(-359.,237.),0.)
  await shot("portrait",2,Vector2(-389.,239.),0.)
  await shot("knight",0,Vector2(-389.,239.),0.)
  await shot("dragon-detail",2,Vector2(0,-39),0.)
  g.queue_free()
  await create_timer(.3).timeout
  quit(result)
  return
 if "hud" in OS.get_cmdline_user_args():
  await shot("play-wizard",2,Vector2(-6,.5),-.19)
  await shot("play-compact",2,Vector2(-6,.5),-.19)
  await shot("play-storm",2,Vector2(-6,.5),-.19)
  await shot("play-king",3,Vector2(-406.,240.),-.1,-PI/2,27.)
  await shot("play-shooter",1,Vector2(-20.,-.5),-.085)
  await shot("play-warrior",0,Vector2(0,15),-.1)
  await shot("play-dragon",1,Vector2(0,-33),.14,0.)
  g.queue_free()
  await create_timer(.3).timeout
  quit(result)
  return
 if "rescue" in OS.get_cmdline_user_args():
  await shot("play-rescue-pickup",0,Vector2(-18.,0),-.1)
  await shot("play-rescue-return",0,Vector2(-60.,0),-.1)
  await shot("play-rescue-dead",2,Vector2(-31.,0),-.2)
  await shot("play-rescue-channel",0,Vector2(-60.,0),-.1)
  await shot("play-rescue-passenger",2,Vector2(-31.,0),-.2)
  g.queue_free()
  await create_timer(.3).timeout
  quit(result)
  return
 if "citadel" in OS.get_cmdline_user_args():
  for level in [3,0]:
   g.set_graphics(level)
   g.graphics_notice=0
   var tag="high" if level==3 else "low"
   await shot(tag+"pass",2,Vector2(-6,.5),-.19)
   await shot(tag+"city",3,Vector2(-406.,240.),-.1,-PI/2,27.)
   await shot(tag+"forest",2,Vector2(-16.,-10.),-.24,-.95)
   await shot(tag+"river",1,Vector2(-3.7,-8.),-.15,-.49)
   await shot(tag+"gate",2,Vector2(-390.,245.),-.03,1.38)
   await shot(tag+"field",0,Vector2(-17.,0.),-.1)
  g.queue_free()
  await create_timer(.3).timeout
  quit(result)
  return
 if "valley" in OS.get_cmdline_user_args():
  await shot("river",1,Vector2(-3.7,-8.),-.15,-.49)
  await shot("forest",2,Vector2(-16.,-10.),-.24,-.95)
  await shot("pass",2,Vector2(-6,.5),-.19)
  await shot("city",3,Vector2(-406.,240.),-.1,-PI/2,27.)
  await shot("play-wizard",2,Vector2(-6,.5),-.19)
  await shot("play-king",3,Vector2(-406.,240.),-.1,-PI/2,27.)
  g.queue_free()
  await create_timer(.3).timeout
  quit(result)
  return
 if "alpine" in OS.get_cmdline_user_args():
  await shot("spells",2,Vector2(-7.,0.),-.19)
  await shot("river",1,Vector2(-3.7,-8.),-.15,-.49)
  await shot("ridge",1,Vector2(1,-30),.22,0.)
  await shot("pine",1,Vector2(-23.,-5.),.24,-1.34)
  await shot("forest",2,Vector2(-16.,-10.),-.24,-.95)
  await shot("water",1,Vector2(-9,-16),-.22,0.)
  await shot("play-dragon-breath",1,Vector2(0,-33),.14,0.)
  await shot("play-wizard",2,Vector2(-6,.5),-.19)
  await shot("play-king",3,Vector2(-406.,240.),-.1,-PI/2,27.)
  g.queue_free()
  await create_timer(.3).timeout
  quit(result)
  return
 await shot("dragon",2,Vector2(1,-35),-.14,0.)
 await shot("play-dragon",1,Vector2(0,-33),.14,0.)
 await shot("play-dragon-scale",2,Vector2(1,-35),-.14,0.)
 await shot("play-dragon-map",3,Vector2(-408.,240.),-.1,-PI/2,35.)
 await shot("crossing",2,Vector2(-6,.5),-.32)
 await shot("west",2,Vector2(6.,-.5),-.32,PI*.5)
 await shot("forest",2,Vector2(-16.,-10.),-.24,-.95)
 await shot("citadel",2,Vector2(-389.,240.),-.1,PI*.5)
 await shot("court",2,Vector2(-405.,240.),-.26,PI*.5)
 await shot("city",3,Vector2(-406.,240.),-.1,-PI/2,27.)
 await shot("vale",0,Vector2(-7.,8.),-.1)
 await shot("river",2,Vector2(-5.8,-6.),-.28,-1.08)
 await shot("grove",2,Vector2(-21.,0.),-.19)
 await shot("play-wizard",2,Vector2(-6,.5),-.32)
 await shot("play-king",3,Vector2(-406.,240.),-.1,-PI/2,27.)
 await shot("play-shooter",1,Vector2(-20.,-.5),-.085)
 await shot("play-warrior",0,Vector2(0,15),-.1)
 await shot("play-map",3,Vector2(-408.,240.),-.1,-PI/2,35.)
 g.queue_free()
 await create_timer(.3).timeout
 quit(result)
