extends SceneTree
var g
var result=0

func save_frame(key):
 if root.get_texture().get_image().save_png("res://.tmp/clarity/"+key+".png")!=OK:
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
 if DirAccess.make_dir_recursive_absolute("res://.tmp/clarity")!=OK:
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
 for role in [3,2,0,1]:
  if g.me>=0: g.reset()
  g.pick=role
  g.start("solo",false)
  var a=g.sim.u[role]
  var event=InputEventKey.new()
  event.keycode=KEY_SHIFT
  event.pressed=role in [3,2]
  Input.parse_input_event(event)
  Input.flush_buffered_events()
  g.focus=a.p
  g.zoom=40.
  g.pitch=-.5
  if role==0:
   var b=g.sim.u[4]
   b.p=a.p+Vector2.RIGHT*3
   g.sim.command(0,0,a.p)
   g.sim.command(0,2,b.p)
   g.sim.hurt(b,a,50.)
  if role==1: g.sim.u[0].p=a.p+Vector2.UP*3
  for i in 8:
   g.camera(.033)
   if role==3:
    var mouse=InputEventMouseMotion.new()
    mouse.position=Vector2(720,450)
    mouse.global_position=mouse.position
    Input.parse_input_event(mouse)
    Input.flush_buffered_events()
   g.preview_spell()
   if role==2:
    g.sim.u[0].p=g.sim.Wizard.aim(g.sim,a,g.aim_point())
    g.sim.u[0].blind=2.
   g.hud.queue_redraw()
   g.world.render(g.sim,g.me,.033)
   await process_frame
   RenderingServer.force_draw(false)
  save_frame("skill"+str(role))
 quit()
