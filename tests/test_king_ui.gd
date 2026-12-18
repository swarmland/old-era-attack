extends SceneTree
const Display=preload("res://hud/rts_hud.gd")

var g
var errors=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  errors+=1
  push_error(label)

func mouse(p,button=1,shift=false,ctrl=false,pressed=true):
 var e=InputEventMouseButton.new()
 e.button_index=button
 e.position=p
 e.pressed=pressed
 e.shift_pressed=shift
 e.ctrl_pressed=ctrl
 g._unhandled_input(e)

func key(code,shift=false):
 var e=InputEventKey.new()
 e.keycode=code
 e.pressed=true
 e.shift_pressed=shift
 g._unhandled_input(e)

class BarProbe:
 const INK=Color.BLACK
 const IVORY=Color.WHITE
 var size=Vector2(1280,720)
 var troop_bar_cells={}
 var hero_labels=[]
 var marker_exclusions=[]
 const TEAMS=[Color.CYAN,Color.RED,Color.PURPLE]
 var troop_losses=[]
 var boxes=[]
 var bold
 func bar_width(w,value): return w*value
 var losses=[]
 var tags=[]
 var markers=0
 func fit(_text,_font,size_hint,_width): return size_hint
 func draw_rect(r,_color):
  if r.size.y>2.: tags.append(r)
 func draw_circle(_p,_r,_color): markers+=1
 func draw_arc(_p,_r,_a,_b,_count,_color,_width,_smooth): pass
 func draw_string(_font,_pos,text,_alignment,_width,_size,_color): losses.append(text)
 var ticks=0
 var leader_tips=[]
 var leaders=0
 func get_bone_global_pose(_id): return Transform3D.IDENTITY
 func to_global(p): return p
 func is_position_behind(_p): return false
 func unproject_position(p): return Vector2(400.,320. if p.y>1. else 348.)
 func box(x,y,w,height,_color): boxes.append(Rect2(x,y,w,height))
 func draw_line(_a,_b,_c,width,_aa=false):
  if width==1.6: ticks+=1
  else:
   leaders+=1
   leader_tips.append(_b)

func check_group_feedback(h):
 var ui=h.BattleHUD
 check(ui.full_bar("guard",false,0,false),"Guards retain full health bars")
 check(ui.full_bar("archer",true,1,false),"Inspecting one troop shows full health")
 check(ui.full_bar("cavalry",true,8,true),"A selected target keeps its bar")
 check(not ui.full_bar("soldier",true,8,false),"A healthy rank needs only its rings")
 var probe=BarProbe.new()
 probe.bold=h.bold
 var at=Vector2(400,300)
 var pitch=Vector2(30,9)
 var label=Rect2(369,255,62,40)
 ui.troop_bar_anchor(probe,Vector2(442,260),26.)
 check(ui.covers_bar(probe.troop_bar_cells,label,pitch),"Wide loss text detects the edge of a neighbouring health bar")
 check(not ui.covers_bar(probe.troop_bar_cells,Rect2(349,255,62,40),pitch),"A clear caption leaves its neighbour readable")
 ui.begin_labels(probe)
 for offset in [0,45,90]:
  ui.troop_bar_anchor(probe,at+Vector2(0,offset),ui.troop_width(26.))
  ui.queue_loss(probe,at+Vector2(0,offset),62,1,.1,1.,false)
 ui.draw_losses(probe,26.)
 check(probe.losses==["3 units","−62 each"],"One loss and an explicit troop count represent simultaneous hits")
 check(probe.tags.size()==1 and probe.tags[0].end.y<=at.y-25.,"A grouped loss leaves room above the hit for sparks and helmets")
 check(probe.leaders==2,"A grouped loss connects to the leading bar with a contrasting stroke")
 probe.troop_losses[0].age=.55
 ui.draw_losses(probe,26.)
 check(probe.tags.size()==2 and probe.tags[1].position.y<probe.tags[0].position.y-9.,"Grouped losses rise away from the struck rank")
 probe.troop_losses[0].age=.1
 ui.queue_loss(probe,at,49,1,.1,1.,false)
 ui.queue_loss(probe,at,62,0,.1,1.,false)
 ui.queue_loss(probe,at,62,1,.1,1.,true)
 ui.queue_loss(probe,at,62,1,.2,1.,false)
 ui.queue_loss(probe,at+Vector2(0,160),62,1,.1,1.,false)
 check(probe.troop_losses.size()==6,"Different amounts, teams, kills, times and distant ranks stay distinct")
 probe.losses.clear()
 probe.hero_labels.append(Rect2(382,258,40,30))
 ui.draw_losses(probe,26.)
 check(not probe.losses.has("3 units"),"Grouped losses yield to a commander badge")
 ui.begin_labels(probe)
 probe.tags.clear()
 for x in [400.,482.]:
  for y in [129.,174.]:
   ui.queue_loss(probe,Vector2(x,y),62 if x==400. else 49,1,.1,1.,false)
 ui.draw_losses(probe,26.)
 check(probe.tags.size()==2 and probe.tags[0].position.y>=83. and not probe.tags[0].intersects(probe.tags[1]),
  "Adjacent grouped hits stay below the header and separate at the top edge")

 # Use staggered columns, with the leading bar queued last.
 for age in [.04,.3,.6,.86]:
  ui.begin_labels(probe)
  probe.tags.clear()
  probe.leader_tips.clear()
  for x in [400.,460.]:
   for row in [2,1,0]:
    var bar=Vector2(x+row*3.,300.+row*37.)
    ui.troop_bar_anchor(probe,bar,ui.troop_width(26.))
    ui.queue_loss(probe,bar,62 if x==400. else 49,1,age,1.,false)
  ui.draw_losses(probe,26.)
  check(probe.tags.size()==2 and probe.tags[1].position.x-probe.tags[0].end.x>8.,"Adjacent ranks leave a readable gap at "+str(age))
  check(probe.leader_tips==[Vector2(400,294),Vector2(400,294),Vector2(460,294),Vector2(460,294)],
   "Both pointers follow the front bars as the labels rise at "+str(age))

func check_final_bar(h):
 var probe=BarProbe.new()
 probe.bold=h.bold
 var actor=preload("res://render/gait.gd").new()
 actor.champion_rig={role="soldier",steed=null,rig=probe,bones={Spine2=1}}
 actor.previous_hp=55.
 actor.previous_cap=100.
 actor.before_hit=72.
 actor.hit_time=.08
 var entry={node=actor,id=100,age=.05}
 h.BattleHUD.troop_bar_anchor(probe,Vector2(400.,320.),26.)
 h.BattleHUD.last_contacts(probe,[entry],probe,884./26.)
 h.BattleHUD.draw_losses(probe,884./26.)
 check(probe.losses==["−55"],"Final loss excludes the previous damage trail")
 check(probe.leaders==2,"A displaced health bar points to the falling torso")
 check(probe.ticks==1 and probe.boxes.size()==2,"A visible fall finishes the health trail once")
 check(is_equal_approx(probe.boxes[1].size.x,26.*.72),"The final interval continues from the prior damage trail")
 check(probe.boxes[0].position==Vector2(416.,319.) and probe.boxes[1].position==Vector2(417.,322.),"The fading interval leaves the live unit its own row")
 entry.age=.31
 h.BattleHUD.last_contacts(probe,[entry],probe,884./26.)
 check(probe.boxes[3].size.x<probe.boxes[1].size.x,"Lost health shrinks after a short hold")
 entry.age=.55
 h.BattleHUD.last_contacts(probe,[entry],probe,884./26.)
 entry.age=.8
 h.BattleHUD.last_contacts(probe,[entry],probe,884./26.)
 check(probe.markers>0,"A visible troop fall gets a short confirmation after the health trail")
 var marks=probe.markers
 entry.age=2.1
 h.BattleHUD.last_contacts(probe,[entry],probe,884./26.)
 entry.age=.8
 entry.id=1
 h.BattleHUD.last_contacts(probe,[entry],probe,884./26.)
 check(probe.markers==marks,"No late markers or permanent defeat symbol on a rescuable hero")
 entry.age=.08
 h.BattleHUD.last_contacts(probe,[entry],probe,884./26.)
 check(probe.ticks==2,"An expired interval and a hero never draw extra troop markers")
 var troops={100:actor}
 check(Display.march_status([99,100],troops)=="March · In combat","A hit shows combat while preserving the march order")
 actor.hit_time=.8
 check(Display.march_status([99,100],troops)=="Marching","The contact status clears after recovery")
 actor.action=.2
 check(Display.march_status([100],troops)=="March · In combat","An acting troop also updates the marching group")
 check(Display.march_status([99],troops)=="Marching","Unselected actors never change the group status")
 h.BattleHUD.begin_labels(probe)
 probe.losses.clear()
 actor.last_loss=28.
 actor.hit_time=.07
 actor.before_hit=87.
 var point=Vector2(544.,310.)
 var zoom=26.
 var width=h.BattleHUD.troop_width(zoom)
 h.BattleHUD.lost_health(probe,actor,{hp=59.,cap=100.},point,width,6,true)
 check(probe.boxes.back().size.y==2.,"The loss trail leaves full-height fill for remaining health")
 h.BattleHUD.troop_bar_anchor(probe,point-Vector2(0,18),width)
 h.BattleHUD.draw_losses(probe,zoom)
 check(probe.losses.is_empty(),"A live bar blocks a nearby loss number")
 h.BattleHUD.begin_labels(probe)
 h.BattleHUD.lost_health(probe,actor,{hp=59.,cap=100.},point,width,6,true)
 h.BattleHUD.troop_bar_anchor(probe,point-Vector2(0,42),width)
 h.BattleHUD.draw_losses(probe,zoom)
 check(probe.losses.is_empty(),"Damage text leaves the reacting troop in the previous rank visible")
 h.BattleHUD.begin_labels(probe)
 check(probe.troop_losses.is_empty() and probe.troop_bar_cells.is_empty(),"Every frame releases old damage readouts")
 h.BattleHUD.lost_health(probe,actor,{hp=59.,cap=100.},point,width,6,true)
 h.BattleHUD.draw_losses(probe,zoom)
 check(probe.losses==["−28"],"A visible heavy hit shows health lost while the unit survives")
 h.BattleHUD.begin_labels(probe)
 probe.losses.clear()
 actor.hit_time=.72
 h.BattleHUD.lost_health(probe,actor,{hp=59.,cap=100.},point,width,6,true)
 h.BattleHUD.draw_losses(probe,zoom)
 check(probe.losses==["−28"],"Damage stays legible after the health trail closes")
 actor.sample_hit({hit=0.,hp=59.,cap=100.},.3)
 h.BattleHUD.begin_labels(probe)
 h.BattleHUD.lost_health(probe,actor,{hp=59.,cap=100.},point,width,6,true)
 check(probe.troop_losses.is_empty(),"The loss expires even after recoil stops")
 actor.free()

func check_bar_space(h):
 var probe=BarProbe.new()
 var label=Rect2(370.,286.,68.,46.)
 probe.hero_labels.append(label)
 var badge_clear=true
 var separated=true
 var visible=true
 for zoom in [16.,26.,42.,60.]:
  var width=h.BattleHUD.troop_width(zoom)
  for side in [-1.,1.]:
   probe.troop_bar_cells.clear()
   var source=label.get_center()+Vector2(side*16.,0.)
   var placed=h.BattleHUD.troop_bar_anchor(probe,source,width)
   badge_clear=badge_clear and not label.intersects(Rect2(placed-Vector2(width*.5,1.),Vector2(width,8.)))
   probe.troop_bar_cells.clear()
   var first=h.BattleHUD.troop_bar_anchor(probe,Vector2(200.,320.),width)
   var last=h.BattleHUD.troop_bar_anchor(probe,first+Vector2(side*2.,13.),width,true)
   separated=separated and absf(first.x-last.x)>=width
   for x in [width*.5+1.,probe.size.x-width*.5-1.]:
    probe.troop_bar_cells.clear()
    var edge=Vector2(x,326.)
    h.BattleHUD.troop_bar_anchor(probe,edge,width)
    var spot=h.BattleHUD.troop_bar_anchor(probe,edge,width,true)
    visible=visible and spot!=edge and spot.x>=width*.5 and spot.x<=probe.size.x-width*.5
 check(badge_clear,"Left and right troop bars clear hero badges across command zoom levels")
 check(separated,"Nearby fading bars separate from a live row across command zoom levels")
 check(visible,"A departing bar turns inward at both viewport edges")
 var ground=Vector2(370.,422.)
 var zone=Rect2(ground-Vector2(12,22),Vector2(24,38))
 probe.marker_exclusions.append(zone)
 var at=h.BattleHUD.mark_position(probe,ground)
 check(at.is_finite() and not zone.grow(12.).has_point(at),"Fallen marker clears a selected unit and its ring")
 var other=h.BattleHUD.mark_position(probe,ground)
 check(other.is_finite() and other.distance_to(at)>=26.,"Two nearby falls use distinct marker slots")
 probe.marker_exclusions.append(Rect2(ground-Vector2(70,70),Vector2(140,140)))
 check(not h.BattleHUD.mark_position(probe,ground).is_finite(),"Completely occupied areas suppress overlapping markers")
 var display_units={1:{job=-1,directive={verb=g.RTS.MARCH}},2:{job=-1,directive={verb=g.RTS.MARCH}}}
 check(Display.shared_order(display_units,[1,2])==g.RTS.MARCH,"A shared march can highlight the order button")
 display_units[2].directive.verb=g.RTS.HOLD
 check(Display.shared_order(display_units,[1,2])==-2,"Mixed orders never highlight a single action")
 display_units[1].directive.verb=g.RTS.HOLD
 check(Display.shared_order(display_units,[1,2])==g.RTS.HOLD,"A shared hold replaces the previous order")

func _initialize(): run.call_deferred()

func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.pick=3
 g.start("solo",false)
 g.set_process(false)
 g.camera(.016)
 await process_frame
 var h=g.hud
 check_group_feedback(h)
 check_final_bar(h)
 check_bar_space(h)
 var bar_origin=Vector2(400.,320.)
 var placed=[]
 for i in 6:
  var q=h.BattleHUD.troop_bar_anchor(h,bar_origin,26.)
  check(not placed.has(q) and absf(q.y-bar_origin.y)<=27.,"Overlapping troop bars separate within a short leader")
  placed.append(q)
 check(h.BattleHUD.troop_bar_anchor(h,bar_origin,26.)==bar_origin,"Overflow stays at the original unit")
 check(h.BattleHUD.troop_bar_anchor(h,bar_origin+Vector2.RIGHT*32.,26.)==bar_origin+Vector2.RIGHT*32.,"Adjacent troops use the same row")
 h.troop_bar_cells.clear()
 check(h.BattleHUD.troop_bar_anchor(h,bar_origin,26.)==bar_origin,"New frames reuse released health bar positions")
 h.troop_bar_cells.clear()
 var cmd=h.Field.Command
 var ui=g.squad_ui
 var sim=g.sim
 var king=sim.u[g.me]
 var p=king.p+Vector2(4,2)
 var sword=sim.spawn("soldier",0,p)
 var archer=sim.spawn("archer",0,p+Vector2(2,0))
 var screen=g.world.cam.unproject_position(g.world.pos(p))
 mouse(screen-Vector2(22,35))
 var motion=InputEventMouseMotion.new()
 motion.position=g.world.cam.unproject_position(g.world.pos(archer.p))+Vector2(20,24)
 g._unhandled_input(motion)
 var preview=ui.box_members(g)
 await process_frame
 mouse(motion.position,1,false,false,false)
 check(ui.ids==preview and ui.ids.has(sword.id) and ui.ids.has(archer.id),"Marquee preview matches released selection")
 ui.select(g,PackedInt32Array([sword.id,archer.id]),false)
 var tray=h.army_bounds()
 check(tray.end.y<h.court().position.y and tray.encloses(cmd.summary_box(h)),"Order tray fits the selection and clears the dock")
 check(cmd.selection_box(h,0).end.y<tray.position.y,"Selection chips stay above the enlarged order tray")
 var previous_box=cmd.summary_box(h)
 for i in 5:
  var button=h.order_box(i)
  check(tray.encloses(button) and not previous_box.intersects(button),"Labeled action %d has a distinct click area"%i)
  previous_box=button
 var first=cmd.group_box(h,0).get_center()
 mouse(first)
 check(ui.groups.get(KEY_1)==ui.ids and not ui.drag,"Save a selection with the plus chip")
 var chip=cmd.selection_box(h,0).get_center()
 mouse(chip)
 check(ui.ids==PackedInt32Array([sword.id]),"Isolate a troop type")
 mouse(first)
 check(ui.ids.size()==2 and g.focus==sword.p,"Recall and locate a saved group")
 mouse(chip,1,true)
 check(ui.ids==PackedInt32Array([archer.id]),"Shift-click removes only the chosen type")
 mouse(first,2)
 check(not archer.has("directive"),"Right-click on control groups never moves troops")
 sword.hp=0
 ui.prune(g)
 check(ui.groups[KEY_1]==ui.ids,"Saved groups drop fallen members")
 ui.clear()
 mouse(cmd.group_box(h,0).get_center(),1,false,true)
 check(ui.groups.is_empty(),"Ctrl-click empty selection clears group")
 var worker=sim.u[10]
 worker.job=-1
 key(KEY_N,true)
 check(ui.ids.size()==1 and cmd.duty(sim,sim.u[ui.ids[0]])==4,"Jump to an idle villager")
 var gold=sim.u.values().filter(func(b):return b.k==sim.SITES[0] and b.hp>0 and not sim.Vale.guarded(sim,b))[0]
 var pin=Rect2(h.size*.5,Vector2(36,36))
 h.site_pins[gold.id]=pin
 ui.select(g,PackedInt32Array([worker.id]),false)
 mouse(pin.get_center(),2)
 check(worker.job==gold.id,"Raised resource pin dispatches to the deposit instead of the ground behind it")
 h.site_pins.clear()
 var field=sim.u.values().filter(func(b):return b.t==0 and b.k=="farm")[0]
 worker.job=field.id
 mouse(cmd.FARMERS.get_center())
 check(ui.ids.has(worker.id),"Select farmers without recalling the army")
 mouse(cmd.FARMERS.get_center())
 check(g.focus==sim.u[ui.ids[0]].p,"Second click locates farmers")
 var site=sim.Fort.point(0,82,-18)
 g.focus=site
 g.camera(.016)
 var tile=h.size*.5+Vector2(97,0)
 var before=g.world.point(tile)
 mouse(tile,MOUSE_BUTTON_WHEEL_UP)
 g.camera(.016)
 check(before.distance_to(g.world.point(tile))<.02,"Zoom anchors the ground under the pointer")
 check(g.zoom>30. and g.zoom<33.,"Strategy zoom eases into its first frame")
 for i in 18: g.camera(.02)
 check(is_equal_approx(g.zoom,30.) and before.distance_to(g.world.point(tile))<.02,"Zoom finishes on the anchored tile")
 mouse(tile,MOUSE_BUTTON_MIDDLE)
 motion.position=tile+Vector2(50,0)
 motion.relative=Vector2(50,0)
 g._unhandled_input(motion)
 mouse(motion.position,MOUSE_BUTTON_MIDDLE,false,false,false)
 check(g.focus.x<site.x and ui.ids.has(worker.id) and not g.panning,"Middle drag pans without disturbing orders")
 g.focus=site
 g.camera(.016)
 sim.banks[0][1]=0
 key(KEY_Y)
 var plan=sim.RTS.build_plan(sim,0,[worker],sim.Production.FARM,site)
 check(plan.error!="" and not worker.has("directive"),"Preview catches missing wood without assigning a builder")
 await process_frame
 mouse(h.size*.5)
 check(g.placement==g.Cmd.FARM and sim.banks[0][1]==0,"Rejected placement stays active at no cost")
 sim.banks[0][1]=100
 mouse(h.size*.5)
 check(g.placement<0 and sim.banks[0][1]==55 and worker.has("directive"),"Retry sends the selected builder and charges once")
 await process_frame
 mouse(h.city.button(h).get_center())
 mouse(h.city.water_button(h).get_center())
 check(h.atlas.expanded and h.atlas.water_view and not h.city.opened,"City opens the water map directly")
 key(KEY_ESCAPE)
 key(KEY_F2)
 check(h.city.opened,"F2 opens city")
 var city_chip=h.city.chip(h,0).get_center()
 mouse(city_chip)
 check(ui.ids.size()>=2 and g.focus==sim.u[ui.ids[0]].p,"Select deployed villagers and jump to first")
 mouse(city_chip)
 check(ui.ids.size()>=2 and g.focus==sim.u[ui.ids[1]].p,"Cycle worker locations")
 key(KEY_ESCAPE)
 check(not h.city.opened,"Close city with Escape")
 key(KEY_6)
 check(h.city.opened and h.city.siege_open,"Locked siege opens checklist")
 mouse(h.city.action(h).get_center())
 check(g.placement==g.Cmd.production(sim.Production.ARMORY),"Checklist starts missing armory placement")
 key(KEY_ESCAPE)
 sim.spawn("armory",0,site)
 sim.spawn("academy",0,site+Vector2(6,0))
 check(h.city.siege_step(sim,0).get("map",false),"Buildings alone do not unlock siege")
 var fort=sim.crowns[0].fort
 var town=sim.crowns[0].town
 check(h.city.next_age(sim,fort).begins_with("Start"),"City explains first rich harvest")
 fort.sites={100:true,101:true}
 fort.supply=sim.Fort.LOADS
 fort.study=sim.Fort.RESEARCH

 check(h.city.siege_step(sim,0).label.contains("Warrior"),"Checklist identifies missing hero levels")
 key(KEY_F2)
 check(not h.city.siege_open and not h.city.contains(h,h.city.action(h).get_center()),"Closed checklist leaves the field usable")
 mouse(h.city.siege_button(h).get_center())
 mouse(h.city.action(h).get_center())
 check(h.atlas.expanded and not h.city.opened,"Unmet goals open the assault map")
 key(KEY_ESCAPE)
 town.food=0
 check(h.city.growth(sim,0,6).contains("10 more food"),"Food shortage explains direct recruitment")
 town.food=50
 check(h.city.growth(sim,0,15).contains("spring"),"City explains spring staffing")
 town.supplied=1
 check(h.city.growth(sim,0,15).contains("45 open slots"),"City reports available slots")
 fort.ready=true
 sim.banks[0]=[1000,500,300,100]
 var selected_worker=sim.u[ui.ids[0]] if ui.ids.size() else worker
 ui.select(g,PackedInt32Array([selected_worker.id]),false)
 key(KEY_F2)
 mouse(h.city.siege_button(h).get_center())
 mouse(h.city.action(h).get_center())
 check(sim.u[sim.serial-1].k=="siege" and selected_worker.hp>0 and town.food==40 and sim.banks[0][0]==920 and sim.banks[0][2]==280,"Siege purchase preserves the selected worker")
 key(KEY_F2)
 var panel=h.city.panel(h)
 var investments=h.city.investments
 mouse(investments.tab(panel).get_center())
 mouse(investments.card(panel,0).get_center())
 h.queue_redraw()
 await process_frame
 check(investments.active and fort.picks.is_empty(),"Preview upgrade without spending")
 mouse(investments.confirm(panel).get_center())
 check(fort.picks==[0] and sim.banks[0][0]==520,"Explicit City confirmation purchases the selected upgrade")
 mouse(investments.confirm(panel).get_center())
 check(fort.picks==[0] and sim.banks[0][0]==520,"Extra clicks cannot buy another tier")
 key(KEY_ESCAPE)
 var tools=h.tools
 var before_ids=ui.ids.duplicate()
 mouse(tools.tab(h,tools.TRAIN).get_center())
 var recruits=sim.Pop.census(sim,0)
 for i in 2: mouse(h.production_row(sim.Production.VILLAGER).get_center())
 check(sim.Pop.census(sim,0)==recruits+2 and ui.ids==before_ids,"Recruit repeatedly while preserving the selection")
 check(tools.current(h)==tools.TRAIN and not tools.tile(h,tools.WALL).has_area(),"Train only shows recruits")
 mouse(tools.tab(h,tools.BUILD).get_center())
 check(tools.current(h)==tools.BUILD and not h.production_row(0).has_area(),"Switch tools without issuing an order")
 var wall=tools.tile(h,tools.WALL).get_center()
 key(KEY_ESCAPE)
 check(tools.current(h)==tools.ORDERS and ui.ids==before_ids and not tools.tile(h,tools.WALL).has_area(),"Escape closes Build and restores the selection")
 check(h.order_box(4).has_point(wall) and h.king_panel_at(wall),"The wider visible order tray consumes the former build position")
 key(KEY_ESCAPE)
 check(not h.king_panel_at(wall) and not g.options and ui.ids.is_empty(),"Escape releases the tray area before opening the menu")
 ui.select(g,before_ids,false)
 mouse(tools.tab(h,tools.BUILD).get_center())
 mouse(wall)
 check(g.placement==ui.NEW_WALL and ui.anchor==null,"Wall button starts a new line")
 key(KEY_ESCAPE)
 key(KEY_R)
 var start=sim.Fort.point(0,89,19)
 g.focus=start
 g.camera(.016)
 var origin=g.world.cam.unproject_position(g.world.pos(start))
 var end=g.world.cam.unproject_position(g.world.pos(start+Vector2.LEFT*3.6))
 var stone=sim.banks[0][2]
 mouse(origin)
 check(ui.anchor!=null and sim.banks[0][2]==stone,"First wall click anchors without payment")
 mouse(end)
 check(g.placement<0 and sim.banks[0][2]==stone-70 and sim.u[sim.serial-1].get("blueprint")=="rampart","Second click builds two wall sections")
 var tower=sim.spawn("tower",0,start+Vector2(5,0))
 var recruit=sim.spawn("archer",0,start)
 ui.select(g,PackedInt32Array([recruit.id]),false)
 mouse(g.world.cam.unproject_position(g.world.pos(tower.p,3.4)),2)
 check(sim.Garrison.incoming(sim,tower),"Right-clicking the platform dispatches a selected archer")
 h.queue_redraw()
 await process_frame
 var pop=sim.Pop.census(sim,0)
 for i in 100:
  if sim.Garrison.staffed(tower): break
  sim.navigation.begin_turn()
  sim.tick_unit(recruit,.05)
 check(sim.Garrison.staffed(tower) and not sim.u.has(recruit.id) and sim.Pop.census(sim,0)==pop,"Arrival staffs tower without duplicating unit or losing population")
 ui.clear()
 town.food=20
 sim.banks[0]=[160,0,40,0]
 var first_engine=sim.serial
 key(KEY_6)
 check(sim.serial==first_engine+1 and sim.u[first_engine].k=="siege" and town.food==10,"6 trains one engine after readiness")
 mouse(tools.tab(h,tools.TRAIN).get_center())
 mouse(h.production_row(sim.Production.SIEGE).get_center())
 check(sim.serial==first_engine+2 and sim.u[first_engine+1].k=="siege" and town.food==0 and sim.banks[0]==[0,0,0,0],"Train menu uses the same paid order")
 key(KEY_6)
 check(sim.serial==first_engine+2,"No siege when the treasury is empty")
 g.queue_free()
 await process_frame
 quit(int(errors>0))
