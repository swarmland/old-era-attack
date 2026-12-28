extends SceneTree
const H=preload("res://.tmp/detail/hud.gd")
var hall
var g
var out
var total=0
func _initialize(): run.call_deferred()
func record(tag):
 var texts=[]
 for c in hall.commands:
  if c[0]=="text": texts.append(c)
 out.store_line(JSON.stringify([tag,[hall.size.x,hall.size.y],texts]))
 hall.commands.clear()
 total+=1
func scene(a):
 var sim=g.sim
 hall.atlas.layout()
 if hall.focused(): hall.Field.header(hall,sim,a)
 else:
  hall.BattleHUD.score(hall,sim,a)
  hall.sidebar(a,sim)
 var boss=hall.events(sim,a)
 hall.draw_objective(sim,a,boss)
 hall.draw_action_bar(sim,a)
 hall.Build.feedback(hall,a)
 if a.role==3: hall.city.draw(hall,sim,a)
 hall.atlas.draw()
func run():
 hall=H.new()
 root.add_child(hall)
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 hall.game=g
 out=FileAccess.open("res://.tmp/detail/survey.jsonl",FileAccess.WRITE)
 for s in [Vector2(1440,900),Vector2(1600,900),Vector2(2100,900),Vector2(1440,1080),Vector2(1440,1280)]:
  hall.size=s
  for role in 4:
   g.pick=role
   for race in g.Loadouts.count(role):
    g.choices[role]=race
    for custom in [true,false]:
     hall.customizing=custom
     hall.lobby_mode=race%3
     hall.menu()
     record("hall_%d_%d_%d"%[role,race,int(custom)])
 g.pick=0
 g.start("solo",false)
 var sim=g.sim
 for slot in 8:
  g.me=slot
  g.side=slot/4
  var a=sim.u[slot]
  var role=a.role
  g.focus=a.p
  g.camera(.1)
  g.world.render(sim,slot,.016)
  for race in g.Loadouts.count(role):
   if role==3: sim.crowns[a.t].race=race
   else: a.lineage=race
   var key="%d_%d"%[slot,race]
   for stage in 2:
    var tag=key+"_"+str(stage)
    sim.clock=2261. if stage else 1.
    a.gold=123456 if stage else 80
    if role in [0,2]:
     a.level=30 if stage else 1
     a.hp=12500 if stage else a.cap
     a.cap=12500 if stage else 5120
     a.points=13 if stage else 1
     a.ranks=[4,4,4,3] if stage else [0,0,0,0]
     a.items=["Vitality","Striders","Bastion","Power"] if stage else []
     if stage: a.tonic_ready=0.
    for s in [Vector2(1440,900),Vector2(1600,900),Vector2(2100,900),Vector2(1440,1080),Vector2(1440,1280)]:
     hall.size=s
     for compact in [true,false]:
      hall.compact=compact
      hall.city.opened=false
      scene(a)
      record("field_"+tag+"_"+str(compact))
      if role==3:
       if compact:
        for page in [1,2,3]:
         hall.tools.page=page
         scene(a)
         record("deck"+str(page)+"_"+tag)
       hall.city.opened=true
       hall.city.draw(hall,sim,a)
       record("city_"+tag+"_"+str(compact))
       hall.city.opened=false
     hall.compact=true
     hall.atlas.expanded=true
     for water in [true,false]:
      hall.atlas.water_view=water
      hall.atlas.draw()
      record("map_"+tag+"_"+str(water))
     hall.atlas.expanded=false
     hall.atlas.water_view=false
     hall.match_options(sim,a)
     record("pause_"+tag)
     hall.draw_roster(sim,a)
     record("roster_"+tag)
     if role in [0,2]:
      hall.Build.draw(hall,a)
      record("book_"+tag)
     elif role==1:
      for i in 9:
       hall.armory_slot=i
       hall.ShooterHUD.market(hall,a)
       record("shop"+str(i)+"_"+tag)
   print("AUDIT ",key," ",total)
 out.close()
 hall.free()
 g.queue_free()
 await process_frame
 await process_frame
 print("DONE ",total)
 quit()
