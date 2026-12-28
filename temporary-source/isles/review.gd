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
 g.pick=3
 g.start("solo",false)
 g.sim.crowns[0].fort.age=2
 g.sim.crowns[0].fort.naval=true
 g.sim.banks[0]=[999,999,999,999]
 g.sim.command(3,50,Vector2.ZERO)
 g.sim.command(3,51,Vector2.ZERO)
 for k in ["fleet","city","atlas","route","water","bridge","trails"]:
  if k=="locked":
   g.reset()
   g.pick=3
   g.start("solo",false)
  g.sim.notices.clear()
  g.focus=g.sim.navy.fleet(g.sim,0)[0].p if k=="fleet" else g.sim.u[3].p
  if k=="bridge": g.focus=Vector2(-239,157)
  g.zoom=28 if k in ["fleet","bridge"] else 62
  if k=="trails":
   g.focus=Vector2(-150,118)
   g.zoom=46.
   g.sim.u[0].p=g.focus
   g.sim.u[0].goal=g.focus
  g.hud.atlas.expanded=k in ["atlas","water","route"]
  g.hud.atlas.water_view=k=="water"
  g.hud.atlas.filter_index=0 if k=="route" else -1
  for j in 5:
   if k=="route" and j==0:
    g.hud.atlas.layout()
    var e=InputEventMouseButton.new()
    e.button_index=1
    e.pressed=true
    e.position=g.hud.atlas.project(Vector2(-337,-168))
    g.map_input(e)
    e.pressed=false
    g._unhandled_input(e)
   g._process(.033)
   await process_frame
   RenderingServer.force_draw(false)
  save_frame(k)
 quit()
