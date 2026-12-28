extends SceneTree
var g
var result=0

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

var args=OS.get_cmdline_user_args()
func save_frame(key):
 print("Study ",key," detail ",g.world.detail)
 if root.get_texture().get_image().save_png("res://.tmp/era/"+args[0]+"/"+key+".png")!=OK: result=1

func play():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.set_graphics(int(args[1]))
 g.graphics_notice=0
 var scenes=[
 ["play-warrior",0,Vector2(-389.,239.),-.1], ["play-king",3,Vector2(-408,240),-.1,-PI/2,37.], ["play-shooter",1,Vector2(-392,244),.06,1.35], ["play-storm",2,Vector2(-16.,-10.),-.24,-.95],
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
 for scene in scenes:
  if args.size()<=2 or scene[0] in args: await shot.callv(scene)
 g.queue_free()
 await create_timer(.3).timeout
 quit(result)
