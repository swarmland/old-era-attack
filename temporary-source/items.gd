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
  hero.mana=100
  hero.cd[1]=0.
  hero.cd[3]=0.
  hero.xp=61
  hero.items=["Power","Vitality","Power"]
  hero.gold=180
  g.comms.inspecting=true
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
  var move=InputEventMouseMotion.new()
  move.position=Vector2(172,232)
  root.push_input(move,true)
  g.hud.draw.connect(inspect_slot)
  var e=InputEventKey.new()
  e.keycode=KEY_SHIFT
  e.pressed=true
  Input.parse_input_event(e)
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
 save_frame("lobby")
 if "hud" in OS.get_cmdline_user_args():
  await shot("play-shooter",1,Vector2(-20.,-.5),-.085)
  await shot("play-storm",2,Vector2(-6,.5),-.19)
  g.queue_free()
  await create_timer(.3).timeout
  quit(result)

func inspect_slot():
 var h=g.hud
 h.pointer=Vector2(172,232)
 h.can_hover=true
 h.draw_shop(g.sim.u[2])
 h.draw_tip()
