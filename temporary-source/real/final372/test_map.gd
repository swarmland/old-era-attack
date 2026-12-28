extends SceneTree
var g
var errors=0

func check(ok,description):
 if ok: print("PASS ",description)
 else:
  errors+=1
  push_error(description)

func key(k,shift=false):
 var e=InputEventKey.new()
 e.shift_pressed=shift
 e.keycode=k
 e.pressed=true
 g._unhandled_input(e)

func mouse(p,button,pressed=true):
 var e=InputEventMouseButton.new()
 e.button_index=button
 e.pressed=pressed
 e.position=p
 g._unhandled_input(e)

func _initialize():
 run.call_deferred()

func check_command_ridge():
 var old_focus=g.focus
 var old_zoom=g.zoom
 var cam=g.world.cam
 var terrain=g.world.arcana
 var previous=terrain.crowns
 g.zoom=26.
 g.focus=Vector2(33.,-2.)
 g.camera(.016)
 var flat=cam.basis.z
 var centre=cam.get_viewport().get_visible_rect().size*.5
 terrain.crowns=[{summit={p=g.focus+Vector2(-3.,1.5)}}]
 var near=g.world.pos(g.focus)
 var far=g.world.pos(g.focus-Vector2(0,1.87))
 var spacing=cam.unproject_position(near).y-cam.unproject_position(far).y
 g.camera(.016)
 var first=flat.angle_to(cam.basis.z)
 for frame in 36: g.camera(.016)
 var opened=cam.unproject_position(near).y-cam.unproject_position(far).y
 print("Command rank separation in pixels ",spacing," to ",opened)
 check(first<deg_to_rad(4.) and opened>spacing*1.5,"A reverse slope eases the command camera above overlapping ranks")
 check(g.world.point(centre).distance_to(g.focus)<.04,"The command camera keeps the same terrain point under its centre")
 var focus=g.focus
 var point=focus+Vector2(-2.,-5.)
 var pixel=cam.unproject_position(g.world.pos(point))
 g.lens.scroll_map(g.zoom,MOUSE_BUTTON_WHEEL_UP,(g.world.point(pixel)-focus)/g.zoom)
 var drift=0.
 for frame in 30:
  g.camera(.016)
  drift=maxf(drift,pixel.distance_to(cam.unproject_position(g.world.pos(point))))
 print("Peak zoom drift in pixels ",drift)
 check(drift<1.,"The pointed stone stays under the cursor while zooming on a slope")
 # Zooming diagonally across the side of the hill can leave the
 # camera pitching for another second after the wheel stops.
 g.focus=terrain.crowns[0].summit.p+Vector2(4.3,0.)
 g.zoom=21.
 for frame in 75: g.camera(1./60.)
 point=g.focus+Vector2.from_angle(-PI/3.)*5.
 pixel=cam.unproject_position(g.world.pos(point))
 g.lens.scroll_map(g.zoom,MOUSE_BUTTON_WHEEL_UP,(g.world.point(pixel)-g.focus)/g.zoom)
 drift=0.
 for frame in 90:
  g.camera(1./60.)
  drift=maxf(drift,pixel.distance_to(cam.unproject_position(g.world.pos(point))))
 print("Settling drift in pixels ",drift)
 check(drift<1.,"The cursor remains anchored after the wheel stops while pitch settles")
 g.focus=focus
 g.zoom=60.
 for frame in 60: g.camera(.016)
 check(cam.basis.z.distance_to(flat)<.001,"Strategic zoom restores the standard camera angle")
 g.zoom=26.
 for frame in 36: g.camera(.016)
 terrain.crowns=previous
 for frame in 60: g.camera(.016)
 check(cam.basis.z.distance_to(flat)<.001,"A hidden or expired summit no longer tilts the command view")
 g.focus=old_focus
 g.zoom=old_zoom
 g.camera(.016)

# The camera must have room for both boots at the foot of a slope
# and the heads of mounted riders beyond the hero.
func check_party_ridge():
 var cam=g.world.cam
 var hero=g.sim.u[g.me]
 var old=hero.p
 var home=cam.rotation.x
 var height=cam.get_viewport().get_visible_rect().size.y
 var dt=1./60.
 hero.p=Vector2(33.,-2.)
 for offset in [Vector2(1.,-4.),Vector2(-3.,1.5),Vector2.ZERO,Vector2(0.,-7.)]:
  var peak=0.
  g.sim.crowns[0].summit={p=hero.p+offset,ends=g.sim.clock+30.}
  for frame in 75:
   var before=cam.rotation.x
   g.camera(dt)
   peak=maxf(peak,absf(cam.rotation.x-before))
  var visible=0
  for i in 16:
   var p=hero.p+Vector2((1. if i%2 else -1.)*(1.2+2.*(i/8)),(i/2%4-2)*1.87)
   var feet=Vector3(p.x,g.sim.Arcana.elevation(g.sim.crowns,p),p.y)
   var top=feet+Vector3.UP*(2.65 if i<8 else 1.83)
   if cam.unproject_position(top).y>.01*height and cam.unproject_position(feet).y<.99*height: visible+=1
  check(visible==16 and peak<deg_to_rad(4.),"Ridge approach keeps both ranks in frame without snapping "+str(offset))
  g.sim.crowns[0].erase("summit")
  for frame in 60: g.camera(dt)
  check(absf(cam.rotation.x-home)<.001,"Follow pitch settles after leaving the ridge "+str(offset))
 hero.p=old
 g.camera(dt)

func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.pick=3
 g.start("solo")
 await process_frame
 await process_frame
 check_command_ridge()
 var msaa=root.msaa_3d
 key(KEY_F8)
 check(g.fast and not g.world.sun.shadow_enabled and not g.world.leaves.visible
  and not g.world.daylight.visible and not g.world.grasses.visible and root.msaa_3d==Viewport.MSAA_DISABLED,"Performance mode reduces render load")
 key(KEY_F8)
 check(g.graphics==1 and not g.world.grasses.visible and g.world.daylight.visible,"Balanced retains screen shading")
 key(KEY_F8)
 check(g.graphics==2 and not g.world.daylight.mesh.material.get_shader_parameter("terrain_rays"),"High uses screen rays")
 key(KEY_F8)
 check(not g.fast and g.world.sun.shadow_enabled and g.world.leaves.visible
  and g.world.daylight.visible and g.world.grasses.visible and root.msaa_3d==msaa,"Quality restores original settings")
 var parity=true
 for unit in g.sim.u.values():
  if g.world.in_sight(unit.p)!=g.sim.seen(unit.p,0): parity=false
 check(parity,"Rendered sight matches simulation for every unit and deposit")
 key(KEY_T)
 check(g.army==1 and not g.roster,"T cycles King groups")
 key(KEY_T)
 key(KEY_T)
 key(KEY_T)
 key(KEY_TAB)
 check(g.roster and g.sim.humans.size()==1,"Tab shows the live roster with seven AI")
 key(KEY_V)
 check(g.sim.u[3].call_ready>g.sim.clock,"King can request backup from the roster")
 key(KEY_ESCAPE)
 check(not g.roster and g.me==3,"Esc closes roster without leaving")
 var atlas=g.hud.atlas
 var target=Vector2(-15,11)
 var king=g.sim.u[3]
 var old=king.goal
 var portraits=g.hud.Field
 for i in 3:
  var box=portraits.ally_box(g.hud,3,i)
  check(not box.intersects(atlas.panel),"Ally portrait leaves the map clear")
  mouse(box.get_center(),1)
  check(g.focus==g.sim.u[i].p and not g.squad_ui.drag and king.goal==old,"King can inspect ally %d without ordering troops"%i)
 var strip=g.hud.objective_rect
 check(strip.has_area(),"Opening objective strip is visible")
 mouse(strip.end-Vector2(20,14),1)
 check(atlas.expanded and king.goal==old and g.placement<0,"Objective opens the checklist without issuing a command")
 key(KEY_M)
 check(not g.hud.FleetHUD.bounds(g.sim.crowns[0].fort).has_point(g.hud.FleetHUD.button(0).get_center()),"Locked fleet leaves the field clickable")
 check(atlas.unproject(atlas.project(target)).is_equal_approx(target),"Compact coordinates")
 mouse(atlas.project(target),1)
 check(g.focus.is_equal_approx(target) and king.goal==old,"King pan without movement")
 var e=InputEventMouseMotion.new()
 e.position=atlas.project(Vector2(21,-7))
 g._unhandled_input(e)
 check(g.focus.is_equal_approx(Vector2(21,-7)),"Drag camera")
 mouse(e.position,1,false)
 key(KEY_M)
 check(atlas.expanded and atlas.unproject(atlas.project(target)).is_equal_approx(target),"Expanded coordinates")
 mouse(atlas.project(target),MOUSE_BUTTON_MIDDLE)
 check(g.sim.rallies[0].is_empty(),"Backup cooldown blocks rally")
 king.call_ready=0.
 mouse(atlas.project(target),MOUSE_BUTTON_MIDDLE)
 check(g.sim.rallies[0][3].p.is_equal_approx(target) and king.goal==old,"Middle click rallies without moving the King")
 await process_frame
 mouse(atlas.project(target),2)
 check(g.sim.Fort.inside(0,king.goal),"King movement stays in courtyard")
 var mine=g.sim.Vale.closest(g.sim,Vector2(-35,-15))
 mouse(atlas.filter_row(0).get_center(),1)
 check(atlas.expanded and atlas.filter_index==0,"Resource legend isolates gold")
 mouse(atlas.clear_rect().get_center(),1)
 check(atlas.expanded and atlas.filter_index==-1,"Clear filter resets the legend without closing it")
 mouse(atlas.bounds.end+Vector2(54,-400),1)
 check(atlas.expanded,"Reading the legend does not close the map")
 mouse(atlas.close_rect().get_center(),1)
 check(not atlas.expanded,"Map close control dismisses the panel")
 key(KEY_M)
 mouse(atlas.filter_row(0).get_center(),1)
 var rich=g.sim.Vale.closest(g.sim,Vector2(-499,-324))
 var pin=atlas.project(rich.p)
 check(atlas.site_at(pin+Vector2(6,0))==rich,"Rich deposits snap beyond the world gather radius")
 mouse(pin,1)
 mouse(pin,1,false)
 await process_frame
 await process_frame
 check(atlas.pinned_id==rich.id and atlas.preview_active,"Clicking a resource keeps the route visible")
 atlas.supply_route(g.sim,0,rich)
 check(atlas.distance_m>rich.p.distance_to(king.p) and atlas.route.size()>2,"Island trip follows bridges from the gate")
 mouse(atlas.filter_row(3).get_center(),1)
 check(atlas.pinned_id<0 and atlas.site_at(pin)==null,"Filtered gold cannot receive a water order")
 mouse(atlas.filter_row(3).get_center(),1)
 check(atlas.filter_index==-1,"Second click restores every resource")
 mouse(atlas.project(mine.p),2)
 check(g.sim.u[10].job==mine.id and g.sim.u[13].job!=mine.id,"Right click sends one villager to a deposit")
 key(KEY_G)
 var hover=InputEventMouseMotion.new()
 hover.position=root.get_final_transform()*atlas.project(mine.p)
 hover.global_position=hover.position
 Input.parse_input_event(hover)
 Input.flush_buffered_events()
 var one=InputEventKey.new()
 one.keycode=KEY_Q
 one.shift_pressed=true
 one.pressed=true
 g._unhandled_input(one)
 check(g.sim.u[10].job==mine.id and g.sim.u[13].job!=mine.id,"Shift Q on expanded map assigns one worker")
 key(KEY_Q)
 check(g.sim.u[13].job==mine.id and atlas.expanded,"Q sends all workers without closing map")
 key(KEY_G)
 check(not g.sim.u[10].manual and not g.sim.u[13].manual,"G restores auto gather on expanded map")
 key(KEY_ESCAPE)
 check(not atlas.expanded and g.me==3,"Escape closes only the map")
 check(not atlas.revealed(g.sim.u[7],0),"Enemy concealed")
 check(atlas.revealed(g.sim.u[7],1),"Teammate visible")
 var crown=g.sim.crowns[0]
 g.focus=king.p
 g.camera(.05)
 var front=g.sim.spawn("soldier",0,king.p+Vector2(3,0))
 var pick=g.world.cam.unproject_position(g.world.pos(front.p))
 for overlay in [KEY_TAB,KEY_F1,KEY_C]:
  mouse(pick,1)
  key(overlay)
  mouse(pick+Vector2(80,40),1,false)
  key(KEY_ESCAPE)
  check(not g.squad_ui.drag and g.squad_ui.ids==PackedInt32Array([front.id]),"Overlay cancels box selection without changing the unit: "+OS.get_keycode_string(overlay))
 mouse(pick,1)
 mouse(pick,1,false)
 check(g.squad_ui.ids==PackedInt32Array([front.id]) and king.goal==old,"Click selects one soldier and leaves the King in place")
 var ground=g.hud.size*.5+Vector2(128,0)
 var dest=g.world.point(ground)
 var prior=crown.orders.duplicate()
 mouse(ground,2)
 check(front.get("directive",{}).get("p")==dest and crown.orders==prior,"Right-click moves only the selected soldier")
 key(KEY_H)
 check(front.get("directive",{}).get("verb")==g.RTS.HOLD,"Hold replaces the individual order")
 var friend=g.sim.spawn("archer",0,front.p+Vector2(1,0))
 mouse(pick-Vector2(35,51),1)
 mouse(pick+Vector2(56,25),1,false)
 check(g.squad_ui.ids.has(front.id) and g.squad_ui.ids.has(friend.id) and not g.squad_ui.ids.has(3),"Box selects mixed troops and excludes the King")
 key(KEY_ESCAPE)
 var tools=g.hud.tools
 mouse(tools.tab(g.hud,tools.ORDERS).get_center(),1)
 mouse(g.hud.squad_box(1).get_center(),1)
 mouse(g.hud.order_box(3).get_center(),1)
 mouse(ground,1)
 check(crown.guard[1] and g.placement<0,"Guard can immediately replace a march")
 mouse(tools.tab(g.hud,tools.TRAIN).get_center(),1)
 mouse(g.hud.production_row(1).get_center(),2)
 check(crown.guard[1] and crown.orders[1].is_equal_approx(dest),"Right-click on production never sends troops")
 mouse(tools.tab(g.hud,tools.ORDERS).get_center(),1)
 mouse(g.hud.order_box(0).get_center(),1)
 check(g.placement==g.Cmd.GATHER,"Worker assignment starts from command panel")
 mouse(ground,2)
 check(g.placement<0 and crown.guard[1],"Cancel worker targeting without changing the guard order")
 key(KEY_F)
 check(crown.guard.count(true)==4 and king.cd.all(func(value):return value==0),"Castle defense is an immediate army order")
 key(KEY_7)
 check(g.placement==g.Cmd.BUILD,"Number keys and mouse both preview buildings")
 key(KEY_ESCAPE)
 mouse(tools.tab(g.hud,tools.BUILD).get_center(),1)
 mouse(g.hud.production_row(g.hud.Production.ARMORY).get_center(),1)
 check(g.placement==26,"Select armory")
 key(KEY_ESCAPE)
 check(g.placement==-1 and g.me==3,"Cancel placement")
 key(KEY_Y)
 check(g.placement==g.sim.Pop.BUILD,"King can preview a farm from the keyboard")
 key(KEY_ESCAPE)
 mouse(g.hud.village_action(0).get_center(),1)
 check(g.placement==g.sim.Pop.BUILD,"King can preview a farm from the population panel")
 key(KEY_ESCAPE)
 mouse(g.hud.village_action(1).get_center(),1)
 check(atlas.expanded and atlas.water_view,"Village water button opens the spring list")
 await process_frame
 var sites=atlas.springs()
 check(sites.size()==16 and sites[0].p.y<sites[-1].p.y,"All rich springs in north to south order")
 var linked=true
 var pins=atlas.spring_positions(sites)
 for i in sites.size():
  if atlas.spring_at(atlas.spring_row(i).get_center())!=sites[i] or atlas.spring_at(atlas.project(sites[i].p))!=sites[i]: linked=false
  if atlas.spring_at(pins[i])!=sites[i]: linked=false
  for j in i:
   if pins[i].distance_to(pins[j])<34.: linked=false
 check(linked and atlas.spring_row(sites.size()-1).end.y<atlas.bounds.position.y+550,"All spring pins and rows resolve separately above the footer")
 var row=atlas.spring_row(1).get_center()
 check(atlas.spring_at(row)==sites[1] and atlas.spring_at(atlas.project(sites[1].p))==sites[1],"Spring rows and pins share the target")
 king.call_ready=0.
 mouse(row,MOUSE_BUTTON_MIDDLE)
 check(g.sim.rallies[0][3].p==sites[1].p and atlas.expanded,"Middle click rallies at the chosen spring")
 var before_inspection=king.goal
 mouse(row,1)
 check(not atlas.expanded and not atlas.water_view and g.focus==sites[1].p and king.goal==before_inspection,"Inspecting a spring pans without issuing movement")
 key(KEY_L)
 check(atlas.expanded and atlas.water_view,"L opens water view")
 mouse(atlas.switch_rect().get_center(),1)
 check(atlas.expanded and not atlas.water_view and atlas.spring_at(row)==null,"Battlefield toggle disables spring targets")
 key(KEY_L)
 var selected=sites[3]
 for guard in selected.guards: g.sim.u[guard].hp=0
 hover.position=root.get_final_transform()*atlas.spring_row(3).get_center()
 hover.global_position=hover.position
 Input.parse_input_event(hover)
 Input.flush_buffered_events()
 g._unhandled_input(one)
 check([g.sim.u[10].job,g.sim.u[13].job].count(selected.id)==1,"Shift Q sends one worker from the spring list")
 key(KEY_ESCAPE)
 key(KEY_U)
 check(g.sim.Fort.guards(g.sim,0)==4,"King reserve hotkey adds two courtyard defenders")
 var muted=g.comms.voice.muted
 key(KEY_J)
 check(g.comms.voice.muted==muted and g.sim.notices[king.id][0]=="Requires Steel age","King J reaches sailing without muting voice")
 key(KEY_J,true)
 check(g.comms.voice.muted!=muted,"Shift J changes King voice")
 key(KEY_J,true)
 var fleet_ui=g.hud.FleetHUD
 check(not g.hud.king_panel_at(fleet_ui.LOCATE.get_center()),"Locked fleet has no invisible hit target")
 mouse(fleet_ui.button(3,g.hud.focused()).get_center(),1)
 check(g.placement<0,"An empty fleet cannot start targeting")
 g.sim.banks[0]=[999,999,999,999]
 g.sim.crowns[0].fort.age=2
 check(g.hud.king_panel_at(fleet_ui.LOCATE.get_center()),"Steel unlocks the compact fleet strip")
 check(not g.hud.king_panel_at(fleet_ui.HEADER.get_center()),"Detailed fleet header leaves no hidden hit target")
 g.sim.spawn("academy",0,g.sim.Fort.point(0,86.,14.))
 for i in 3: mouse(fleet_ui.button(i,g.hud.focused()).get_center(),1)
 var ships=g.sim.navy.fleet(g.sim,0)
 check(ships.size()==2,"Fleet panel researches and launches both hulls")
 mouse(fleet_ui.LOCATE.get_center(),1)
 check(g.focus==ships[0].p,"Fleet header finds first hull")
 mouse(fleet_ui.LOCATE.get_center(),1)
 check(g.focus==ships[1].p,"Header cycles to the transport")
 mouse(fleet_ui.button(3,g.hud.focused()).get_center(),1)
 key(KEY_M)
 check(g.placement==g.Cmd.SAIL and atlas.expanded,"Sail selection carries into the atlas")
 var inland=Vector2(-462,-306)
 hover=InputEventMouseMotion.new()
 hover.position=root.get_final_transform()*atlas.project(inland)
 hover.global_position=hover.position
 Input.parse_input_event(hover)
 Input.flush_buffered_events()
 g.hud.queue_redraw()
 await process_frame
 await process_frame
 var landing=Vector2(g.sim.navy.destination(inland))*g.sim.navy.CELL
 check(atlas.passage.size()>1 and atlas.passage[-1]==landing and atlas.sailing_metres>=ships[0].p.distance_to(landing),"Fleet preview follows the sea chart to the intended coast")
 mouse(atlas.project(inland),1)
 check(g.placement<0 and ships[0].goal==landing,"Map click sails to the previewed anchorage")
 key(KEY_ESCAPE)
 g.reset()
 g.pick=0
 g.start("solo")
 await process_frame
 await process_frame
 key(KEY_J)
 check(g.comms.voice.muted!=muted,"Warrior retains J for voice")
 key(KEY_J)
 var before=g.sim.u[0].goal
 var learn=InputEventKey.new()
 learn.ctrl_pressed=true
 learn.keycode=KEY_E
 learn.pressed=true
 g._unhandled_input(learn)
 check(g.sim.u[0].ranks==[0,1,0,0] and g.sim.u[0].cd[1]==0,"Ctrl E learns without casting")
 mouse(portraits.ally_box(g.hud,0,1).get_center(),1)
 check(g.focus==g.sim.u[2].p and g.sim.u[0].goal==before,"Warrior scouts the Wizard without walking")
 key(KEY_SPACE)
 mouse(g.hud.objective_rect.get_center(),1)
 check(atlas.expanded and g.sim.u[0].goal==before,"Warrior opens the checklist without moving")
 key(KEY_M)
 mouse(atlas.project(target),1)
 g.camera(.05)
 check(not g.following and g.focus.distance_to(target)<.01 and g.sim.u[0].goal==before,"Inspect without moving")
 key(KEY_SPACE)
 check(g.following,"Space recenters")
 mouse(Vector2(650,430),MOUSE_BUTTON_MIDDLE)
 e.position=Vector2(710,430)
 e.relative=Vector2(60,0)
 g._unhandled_input(e)
 mouse(e.position,MOUSE_BUTTON_MIDDLE,false)
 check(not g.following and g.focus.x<g.sim.u[0].p.x and g.sim.u[0].goal==before,"Drag the terrain without walking")
 mouse(e.position,MOUSE_BUTTON_MIDDLE)
 g.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
 check(not g.panning,"Losing application focus cancels camera drag")
 mouse(e.position,MOUSE_BUTTON_MIDDLE,false)
 key(KEY_SPACE)
 mouse(atlas.project(target),2)
 check(g.sim.u[0].goal.is_equal_approx(target),"Warrior movement")
 mouse(g.hud.Field.SHOP.get_center(),1)
 var ui=g.hud.Build
 var origin=ui.bounds(g.hud).position
 mouse(origin+ui.tile(6).get_center(),1)
 check(g.sim.u[0].items.size()==1,"Shop purchase")
 g.sim.reward(g.sim.u[0],500,100)
 check(g.build_open,"Shop remains open to train skills")
 await process_frame
 mouse(origin+ui.tile(0).get_center(),1)
 mouse(origin+ui.tile(9).get_center(),1)
 mouse(origin+ui.tile(16).get_center(),1)
 var warrior=g.sim.u[0]
 check(g.build_open and warrior.ranks[0]==1 and warrior.items.size()==2 and warrior.items[1]=="Striders" and warrior.forged==2,"Train, purchase and forge through the build panel")
 key(KEY_ESCAPE)
 check(not g.build_open and not g.options,"Close build without leaving play")
 var cam=g.world.cam
 g.camera(.1)
 check(cam.near>=.4 and cam.far<=200.,"Warrior camera reserves depth precision for nearby ground")
 var offset=cam.position-g.world.pos(g.sim.u[0].p)
 var orientation=cam.basis
 var fov=cam.fov
 check(rad_to_deg(-cam.rotation.x)<25. and fov<40.,"Party view stays close and low at spawn")
 var centre=cam.get_viewport().get_visible_rect().size*.5
 var bottom=centre*Vector2(1.,2.)
 var near_reach=g.world.point(bottom).y-g.sim.u[0].p.y
 var near_width=g.world.point(centre*Vector2(2.,1.)).x-g.sim.u[0].p.x
 mouse(centre,MOUSE_BUTTON_WHEEL_DOWN)
 for frame in 30: g.camera(1./60.)
 var reach=g.world.point(bottom).y-g.sim.u[0].p.y
 var width=g.world.point(centre*Vector2(2.,1.)).x-g.sim.u[0].p.x
 print("Follow ground reach ",near_reach," to ",reach," half width ",near_width," to ",width)
 check(reach>near_reach*1.2 and width>near_width*1.2,"One zoom step opens the space beside and behind the hero")
 check(absf(cam.rotation.x+g.HERO_ANGLE)<.01,"One zoom step restores the tactical follow pitch")
 var ground_visible=true
 var framed=true
 var size=cam.get_viewport().get_visible_rect().size
 for distance in range(9,37):
  g.hero_distance=distance
  g.hero_zoom=distance
  g.camera(.016)
  var bounds=g.world.follow_bounds()
  for corner in [Vector2.ZERO,Vector2(size.x,0.),size,Vector2(0.,size.y)]:
   var ray=cam.project_ray_normal(corner)
   ground_visible=ground_visible and ray.y<-.03
   var point=cam.position+ray*minf(cam.position.y/-ray.y,cam.far/-ray.dot(cam.basis.z))
   framed=framed and bounds.has_point(Vector2(point.x,point.z))
 check(ground_visible,"Party zoom keeps all four corner rays below the horizon")
 check(framed,"Party culling retains the visible floor at every zoom")
 g.hero_zoom=g.HERO_DISTANCE
 g.hero_distance=g.HERO_DISTANCE
 g.camera(.016)
 # A rider two metres behind the hero should project below the hero's
 # face even where the terrain between the hero and the camera rises.
 var site=g.sim.u[g.me].p
 for team in [0,1]:
  for z in [5.,-13.]:
   var focus=g.sim.Fort.point(team,83.,z)
   g.sim.u[g.me].p=focus
   for step in 12: g.camera(.016)
   var rise=tan(-cam.rotation.x)*2.75
   check(rise>5.5 and cam.is_position_in_frustum(g.world.pos(focus)),"Party camera sees over the near parapet")
 g.sim.u[g.me].p=site
 for step in 60: g.camera(.016)
 check(cam.basis.z.distance_to(orientation.z)<.001,"Leaving the castle restores the field pitch")
 var near_site=site+Vector2(0.,2.)
 g.sim.crowns[0].summit={p=site+Vector2(-3.,1.5),ends=30.}
 var face=Vector3(site.x,g.sim.Arcana.elevation(g.sim.crowns,site)+1.65,site.y)
 var rider_top=Vector3(near_site.x,g.sim.Arcana.elevation(g.sim.crowns,near_site)+2.6,near_site.y)
 g.camera(.016)
 var onset=-cam.rotation.x
 for frame in 24: g.camera(.016)
 check(onset<deg_to_rad(29.) and cam.unproject_position(face).y<cam.unproject_position(rider_top).y,"Follow camera eases above riders on the near slope")
 g.sim.crowns[0].erase("summit")
 for frame in 60: g.camera(.016)
 check(absf(cam.fov-fov)<.01 and cam.basis.z.distance_to(orientation.z)<.001,"Flat terrain restores the party framing")
 check_party_ridge()
 mouse(atlas.project(target),MOUSE_BUTTON_RIGHT)
 check(g.marker>0 and g.last_target.is_equal_approx(target),"A fresh move shows its destination")
 for role in [1,2]:
  g.reset()
  check(g.marker==0 and g.last_target==Vector2.ZERO,"Changing roles clears the previous match's order marker")
  g.pick=role
  g.start("solo")
  g.camera(.1)
  if role==g.Roster.SHOOTER:
   check(cam.near<.1,"Leaving follow mode restores close first-person meshes")
   var center=g.hud.size*.5
   for action in [KEY_ESCAPE,KEY_TAB,KEY_M,KEY_F1,KEY_ENTER,KEY_K]:
    mouse(center,MOUSE_BUTTON_LEFT)
    mouse(center,MOUSE_BUTTON_LEFT,false)
    check(g.tap_fire,"Brief click is buffered before a tick "+str(action))
    key(action)
    key(KEY_ESCAPE)
    check(g.active_input() and not g.tap_fire,"Opening an overlay cancels the buffered shot "+str(action))
   mouse(center,MOUSE_BUTTON_LEFT)
   g.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
   check(not g.tap_fire,"Losing application focus discards a pending shot")
   mouse(center,MOUSE_BUTTON_LEFT,false)
   key(KEY_F)
   mouse(portraits.ally_box(g.hud,1,0).get_center(),1)
   check(g.focus==g.sim.u[0].p and not g.tap_fire,"Eagle portrait inspection does not fire")
   mouse(g.hud.Field.SHOP.get_center(),1)
   check(g.build_open and g.eagle,"Eagle view can open the compact armory")
   key(KEY_ESCAPE)
   check(g.eagle and not g.build_open,"Closing the armory returns to scouting")
   mouse(atlas.project(target),1)
   mouse(atlas.project(target),1,false)
   g.camera(.05)
   check(g.eagle and not g.active_input() and g.focus.distance_to(target)<.1 and cam.near>.4,"Shooter can inspect remote terrain without moving or firing")
   key(KEY_F)
   g.camera(.05)
   check(not g.eagle and cam.near<.1,"Eagle exits into the same first-person camera")
   key(KEY_Z)
   check(g.sim.u[1].prone,"Z toggles prone without a rally")
   key(KEY_Z)
   g.sim.u[1].gold=500
   key(KEY_K)
   await process_frame
   var market=g.hud.ShooterHUD
   var corner=market.panel(g.hud).position
   var shooter=g.sim.u[1]
   check(g.hud.armory_slot==shooter.weapon,"Armory opens on the current slot")
   key(KEY_LEFT)
   check(g.hud.armory_slot==market.ORDER[2],"Armory arrow wraps to utility in the same row")
   key(KEY_UP)
   check(g.hud.armory_slot==market.ORDER[8],"Armory arrow wraps vertically in the same category")
   key(KEY_RIGHT)
   key(KEY_DOWN)
   check(g.hud.armory_slot==shooter.weapon and shooter.gold==500,"Grid navigation never commits a purchase")
   key(KEY_9)
   check(g.hud.armory_slot==8 and shooter.gold==500,"Armory number keys only inspect")
   shooter.gold=0
   key(KEY_ENTER)
   check(shooter.gold==0 and not g.sim.Gear.owned(shooter,8),"No unaffordable purchase")
   shooter.gold=500
   mouse(corner+market.tile(5).get_center(),1)
   check(g.hud.armory_slot==5 and g.sim.u[1].gold==500,"Inspect a weapon without spending gold")
   mouse(corner+market.button(5,0).get_center(),1)
   mouse(corner+market.button(5,2).get_center(),1)
   mouse(corner+market.button(5,0).get_center(),1)
   check(not g.build_open and g.sim.u[1].weapon==5 and g.sim.u[1].tuning[5]==1,"Armory buys, tunes and equips one weapon")
   key(KEY_K)
   key(KEY_5)
   shooter.p=shooter.home
   shooter.ammo[4]=0
   var balance=shooter.gold
   key(KEY_R)
   check(shooter.ammo[4]==g.sim.Gear.CAPACITY[4] and shooter.gold==balance,"R refills inspected pistol for free at home")
   key(KEY_3)
   key(KEY_ENTER)
   check(g.build_open and g.sim.Gear.owned(shooter,2) and shooter.weapon==5,"Enter purchases without swapping")
   key(KEY_U)
   shooter.gold=400
   for j in [1,2,3,4,1]:
    mouse(corner+market.button(9,j).get_center(),1)
   check(shooter.items==g.sim.Armor.NAMES and shooter.gold==120,"Four armor cards equip once without spending gold on duplicates")
   mouse(corner+market.button(9,0).get_center(),1)
   check(shooter.boots==1 and shooter.gold==20,"Boot upgrades remain independent of equipped armor")
   check(shooter.tuning[2]==1 and shooter.tuning[5]==1,"U upgrades only the inspected item")
   key(KEY_ENTER)
   check(not g.build_open and shooter.weapon==2,"Enter equips and closes")
   key(KEY_1)
  if role==g.Roster.WIZARD:
   var hero=g.sim.u[g.me]
   var same_view=cam.projection==Camera3D.PROJECTION_PERSPECTIVE and cam.basis.is_equal_approx(orientation) and cam.fov==fov
   check(same_view and (cam.position-g.world.pos(hero.p)).is_equal_approx(offset),"Wizard and Warrior use the same follow camera")
   check(absf(cam.rotation.x)<atan2(39.,29.),"Hero angle is lower than the King camera")
   var spell_point=hero.p+Vector2(5.8,-1.6)
   var original=cam.position
   var edge=cam.unproject_position(g.world.pos(spell_point)).x
   hero.spell={q=spell_point}
   for frame in 30: g.camera(1./60.)
   var impact=cam.unproject_position(g.world.pos(spell_point))
   print("Cast screen fraction ",edge/size.x," to ",impact.x/size.x)
   check(impact.x<edge-.09*size.x and impact.x<.9*size.x,"The committed spell moves inside the close camera")
   check(g.world.point(impact).distance_to(spell_point)<.01 and g.focus==hero.p,"Cast framing preserves targeting and party focus")
   hero.spell={}
   g.camera(.16)
   check(cam.position.x>original.x+1.,"The camera holds the landing after release")
   for frame in 90: g.camera(1./60.)
   check(cam.position.distance_to(original)<.01,"Cast framing settles without residual drift")
   hero.spell={q=hero.p+Vector2(14.,9.)}
   g.camera(.8)
   check(g.lens.cast_offset.length()<1.92 and g.lens.cast_pullback<=4.5,"Long casts have a bounded camera lead and pullback")
   check(cam.position.distance_to(original)<6.42,"Long casts stay close to the original view")
   hero.spell={}
   var party_goal=hero.goal
   mouse(portraits.ally_box(g.hud,2,1).get_center(),1)
   check(g.focus==g.sim.u[1].p and hero.goal==party_goal,"Wizard party row inspects Shooter without moving")
   key(KEY_SPACE)
   g.camera(.05)
   var goal=hero.p+Vector2(2.,-2.)
   var screen=cam.unproject_position(g.world.pos(goal))
   mouse(screen,MOUSE_BUTTON_LEFT)
   check(hero.goal.distance_to(goal)<.01,"Wizard ground click projects through the angled camera")
   mouse(screen+Vector2(30,0),MOUSE_BUTTON_RIGHT)
   check(hero.goal.distance_to(goal)<.01,"Wall preview does not redirect movement")
   mouse(screen,MOUSE_BUTTON_WHEEL_UP)
   g.camera(.1)
   check(g.hero_distance<g.HERO_DISTANCE and g.world.point(cam.unproject_position(g.world.pos(goal))).distance_to(goal)<.01,"Zoom preserves ground targeting")
  key(KEY_L)
  check(atlas.expanded and atlas.water_view and not g.wants_fire(),"Water map suppresses combat for role %d"%role)
  key(KEY_L)
  check(atlas.expanded and not atlas.water_view,"L restores battlefield without returning to combat")
  var goal_before=g.sim.u[role].goal
  var press=InputEventMouseButton.new()
  press.button_index=1
  press.pressed=true
  press.position=root.get_final_transform()*atlas.bounds.get_center()
  press.global_position=press.position
  Input.parse_input_event(press)
  Input.flush_buffered_events()
  if role==g.Roster.WIZARD:
   check(not atlas.expanded and not g.following and g.sim.u[role].goal==goal_before,"Full map inspects a location and returns to the field")
   key(KEY_M)
  check(not g.wants_fire(),"Fire disabled on expanded map")
  press=press.duplicate()
  press.pressed=false
  Input.parse_input_event(press)
  Input.flush_buffered_events()
  var pointer=InputEventMouseMotion.new()
  pointer.position=root.get_final_transform()*atlas.project(target)
  pointer.global_position=pointer.position
  Input.parse_input_event(pointer)
  Input.flush_buffered_events()
  key(KEY_V)
  check(g.sim.rallies[0].has(role) and g.sim.rallies[0][role].p.distance_to(target)<.1,"V rallies at cursor for role %d"%role)
  var yaw=g.yaw
  e.relative=Vector2(25,25)
  g._unhandled_input(e)
  key(KEY_Q)
  check(atlas.expanded and g.yaw==yaw and g.sim.u[role].cd[0]==0,"Map suppresses aiming and abilities")
  key(KEY_M)
  check(not atlas.expanded,"Return to combat")
  g.sim.u[role].call_ready=0.
  var aim=g.sim.clamp_map(g.aim_point())
  key(KEY_Z,role==g.Roster.SHOOTER)
  check(g.sim.rallies[0][role].p.is_equal_approx(aim),"Z rallies at ground aim for role %d"%role)
 var mage=g.sim.u[2]
 var ally=g.sim.u[0]
 mage.p=Vector2(-31,0)
 ally.p=mage.p+Vector2.RIGHT
 g.sim.hurt(g.sim.u[4],ally,ally.hp)
 key(KEY_G)
 check(ally.get("carrier")==2,"G picks up a nearby teammate for the Wizard")
 key(KEY_G)
 check(not ally.has("carrier") and ally.p==mage.p,"G drops the teammate at the current position")
 g.sim.Rescue.revive(g.sim,ally)
 mage.p=mage.home
 g.preview_spell()
 check(g.world.spell_preview.is_empty(),"Fresh wizard has no targeting rings")
 g.sim.reward(mage,0,500)
 for slot in 4: g.issue(g.Cmd.TRAIN_SKILL+slot)
 check(mage.ranks==[1,1,1,1],"All four spells can be learned by level six")
 mage.hp=80
 var heal=InputEventKey.new()
 heal.keycode=KEY_Q
 heal.shift_pressed=true
 heal.pressed=true
 g._unhandled_input(heal)
 g.sim.clock=mage.spell.ends
 g.sim.resolve_strikes()
 check(mage.hp==165 and mage.mana==80,"Shift Q heals the Wizard while aiming away")
 var foe=g.sim.u[4]
 var original=foe.p
 foe.p=mage.p+Vector2.RIGHT*3
 heal.keycode=KEY_E
 g._unhandled_input(heal)
 g.sim.clock=mage.spell.ends
 g.sim.resolve_strikes()
 check(foe.get("slow_until",0)>g.sim.clock and mage.mana==60,"Shift E triggers Frost pulse")
 foe.p=original
 var target_point=g.sim.Wizard.aim(g.sim,mage,g.aim_point())
 ally.p=target_point
 ally.blind=2.
 heal.keycode=KEY_F
 g._unhandled_input(heal)
 g.sim.clock=mage.spell.ends
 g.sim.resolve_strikes()
 check(ally.blind==0 and mage.mana==40,"Shift F purifies the aimed ally")
 var section=g.sim.spawn("wall",1,target_point)
 section.summoner=6
 heal.keycode=KEY_R
 g._unhandled_input(heal)
 g.sim.clock=mage.spell.ends
 g.sim.resolve_strikes()
 check(section.hp==0 and mage.mana==20,"Shift R shatters the aimed wall")
 var modifier=InputEventKey.new()
 modifier.keycode=KEY_SHIFT
 modifier.pressed=true
 Input.parse_input_event(modifier)
 Input.flush_buffered_events()
 await process_frame
 await process_frame
 check(g.world.spell_preview.get("shift",false),"Holding Shift previews alternate spell radii")
 modifier=modifier.duplicate()
 modifier.pressed=false
 Input.parse_input_event(modifier)
 Input.flush_buffered_events()
 var preview=InputEventMouseButton.new()
 preview.button_index=MOUSE_BUTTON_RIGHT
 preview.pressed=true
 Input.parse_input_event(preview)
 Input.flush_buffered_events()
 await process_frame
 await process_frame
 check(g.world.spell_preview.raising and g.world.spell_preview.arcana,"Right button previews mountain")
 key(KEY_M)
 await process_frame
 await process_frame
 check(g.world.spell_preview.is_empty(),"Expanded map hides mountain preview")
 preview.pressed=false
 Input.parse_input_event(preview)
 Input.flush_buffered_events()
 key(KEY_M)
 g.reset()
 g.pick=2
 g.side=1
 g.choose_lineage(2)
 g.start("solo")
 g.sim.reward(g.sim.u[g.me],0,500)
 g.issue(g.Cmd.TRAIN_SKILL+3)
 g.issue(3,Vector2(24,0))
 g.sim.clock=g.sim.u[g.me].spell.ends
 g.sim.resolve_strikes()
 await process_frame
 await process_frame
 var wall=g.sim.u[g.sim.serial-1]
 check(wall.k=="wall" and g.world.models.has(wall.id) and g.world.models[wall.id].mesh!=null,"Ember Wizard walls have a mesh")
 quit(errors)
