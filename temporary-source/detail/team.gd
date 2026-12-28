extends SceneTree
var hall
func _initialize(): run.call_deferred()
func save(tag):
 var file=FileAccess.open("res://.tmp/detail/"+tag+".json",FileAccess.WRITE)
 file.store_string(JSON.stringify(hall.commands))
 file.close()
 hall.commands.clear()
func run():
 hall=load("res://.tmp/detail/hud.gd").new()
 root.add_child(hall)
 hall.size=Vector2(1440,900)
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 hall.game=g
 g.pick=0
 hall.menu()
 save("hall")
 hall.customizing=true
 for job in 4:
  g.pick=job
  hall.menu()
  save("choice"+str(job))
 hall.customizing=false
 g.pick=0
 var seats=PackedInt32Array([-2,-1,-3,1,-1,-1,-1,-1])
 g.matcher.update(seats,0,1,g.choices)
 g.matcher.select(6)
 g.matcher.deadline=g.elapsed+44.
 hall.LobbyHUD.draw_picker(hall)
 save("l0")
 g.matcher.select(3)
 hall.LobbyHUD.draw_picker(hall)
 save("l1")
 g.matcher=g.Matching.new()
 g.mode="connecting"
 hall.menu()
 save("l2")
 g.mode="menu"
 g.start("solo",false)
 hall.LobbyHUD.draw(hall)
 save("l3")
 for role in 4:
  g.me=role
  var a=g.sim.u[role]
  g.focus=a.p
  g.camera(.1)
  g.world.render(g.sim,role,.016)
  hall.commands.clear()
  if role==3: hall.tools.page=hall.tools.TRAIN
  hall.Field.header(hall,g.sim,a)
  if role==3: hall.city.draw(hall,g.sim,a)
  else: hall.Field.belt(hall,g.sim,a)
  hall.Guide.compact_step(hall,g.sim,a)
  hall.atlas.draw()
  save("r%d"%role)
  hall.match_options(g.sim,a)
  save("p%d"%role)
  hall.draw_roster(g.sim,a)
  save("s%d"%role)
  hall.atlas.expanded=true
  hall.atlas.draw()
  save("m%d"%role)
  hall.atlas.water_view=true
  hall.atlas.draw()
  save("w%d"%role)
  hall.atlas.water_view=false
  hall.atlas.expanded=false
  if role==3:
   hall.city.opened=true
   hall.city.draw(hall,g.sim,a)
   save("c3")
   hall.city.opened=false
   for page in [1,2,3]:
    hall.tools.page=page
    hall.city.draw(hall,g.sim,a)
    save("t3"+str(page))
   hall.compact=false
   hall.BattleHUD.score(hall,g.sim,a)
   hall.sidebar(a,g.sim)
   hall.draw_action_bar(g.sim,a)
   hall.city.draw(hall,g.sim,a)
   hall.atlas.draw()
   save("f3")
  if role==3: continue
  if role==1: hall.ShooterHUD.market(hall,a)
  else: hall.Build.draw(hall,a)
  save("b%d"%role)
  if role==1:
   hall.armory_slot=a.weapon
   a.ammo[a.weapon]=3
   a.gold=550
   hall.ShooterHUD.market(hall,a)
   save("a1")
   a.items=hall.ShooterHUD.Armor.NAMES.duplicate()
   a.boots=3
   a.gold=100000
   hall.armory_slot=2
   hall.ShooterHUD.market(hall,a)
   save("d1")
   hall.armory_slot=3
   a.owned|=1<<3
   a.p=Vector2.ZERO
   hall.ShooterHUD.market(hall,a)
   save("e1")
  if role in [0,2]:
   a.mana=36.
   a.hp=a.cap*.68
   a.level=9
   a.xp=64
   a.ranks=[3,2,3,1]
   a.points=0
   a.items=["Power","Vitality","Blast",hall.Build.P.GEAR[0]]
   a.tonic_ready=0.
   a.gold=300
   a.forged=1
   hall.Build.draw(hall,a)
   save("u%d"%role)
   a.cd=[0.,.88,13.,24.]
   if role==0:
    a.lineage=1
    a.shadow_until=g.sim.clock+3.2
    a.echo=237
   if role==2:
    g.sim.u[0].hp=0
    g.sim.u[0].respawn=97.5
    g.sim.u[0].respawn_time=100.
    g.sim.u[1].hp=337
   hall.Field.header(hall,g.sim,a)
   hall.Field.belt(hall,g.sim,a)
   hall.Guide.compact_step(hall,g.sim,a)
   hall.atlas.draw()
   save("c%d"%role)
 hall.free()
 g.queue_free()
 await process_frame
 await process_frame
 quit()
