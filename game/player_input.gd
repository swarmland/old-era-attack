extends RefCounted
const Roster=preload("res://sim/roster.gd")
const Cmd=preload("res://sim/commands.gd")
const Match=preload("res://sim/match.gd")
const FPS=preload("res://sim/shooter.gd")
const Tutorial=preload("res://game/tutorial.gd")

# Local keyboard and mouse routing for game.gd. Every action still leaves
# through g.issue or the King's squad controls, so remote play, bots and the
# tutorial observe the same command IDs as before.

static func handle(g,e):
 if g.leaving: return
 var hud=g.hud
 if g.away_slot>=0 or g.remove_peer!=0 or (g.lobby.staging and g.confirm_leave):
  if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT: hud.click(e.position)
  elif e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE:
   g.remove_peer=0
   g.confirm_leave=false
   hud.buttons.clear()
  return
 if g.lobby.staging or g.matcher.visible():
  if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT: hud.click(e.position)
  elif e is InputEventKey and e.pressed and not e.echo:
   if e.keycode==KEY_ESCAPE: g.leave_match(true)
   elif g.matcher.visible(): hud.LobbyHUD.picker_key(g,e.keycode)
  return
 var sim=g.sim
 var role=g.player_role
 # Packed arrays are values. Mutate a local copy and assign it back.
 var stroke:PackedVector2Array=g.stroke
 if stroke.size():
  if g.me<0 or not g.active_input() or sim.u[g.me].hp<=0 or (e is InputEventKey and e.keycode==KEY_ESCAPE):
   g.stroke=PackedVector2Array()
  elif e is InputEventMouseMotion:
   var point=sim.clamp_map(g.world.point(e.position))
   if stroke[-1].distance_to(point)>=.55:
    if role==Roster.WIZARD and stroke.size()==Match.Warrior.SAMPLES:
     # Preserve the whole boundary during long, high-frequency mouse strokes.
     var compact=PackedVector2Array()
     for i in range(0,stroke.size(),2): compact.append(stroke[i])
     stroke=compact
    if stroke.size()<Match.Warrior.SAMPLES: stroke.append(point)
    g.stroke=stroke
  elif e is InputEventKey and e.keycode==KEY_E and not e.pressed:
   var path=g.stroke
   g.stroke=PackedVector2Array()
   g.issue(Cmd.SECONDARY,path[-1],path)
   return
 if g.tutorial and tutorial_input(g,e): return
 if g.comms.handle(e) or g.votes.key(e): return
 if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_F8:
  g.toggle_graphics()
  return
 if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_ESCAPE:
  if g.build_open: g.set_build(false)
  elif g.confirm_leave: g.confirm_leave=false
  elif g.options: g.set_options(false)
  elif g.roster: g.set_roster(false)
  elif hud.atlas.expanded: g.set_map(false)
  elif hud.city.opened: hud.city.opened=false
  elif hud.tools.page!=hud.tools.CLOSED: hud.tools.page=hud.tools.CLOSED
  elif g.eagle: g.set_eagle(false)
  elif g.placement>=0: g.placement=-1
  elif role==Roster.KING and g.squad_ui.ids.size(): g.squad_ui.clear()
  elif g.me>=0 and sim.winner<0: g.set_options(true)
  elif g.mode!="menu": g.leave_match()
  elif hud.customizing: hud.customizing=false
  return
 if g.me<0 or g.options:
  if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT: hud.click(e.position)
  elif e is InputEventKey and e.pressed and not e.echo and g.mode=="menu" and not g.address.has_focus():
   hud.Welcome.key(hud,e.keycode)
  return
 if sim.winner>=0:
  if e is InputEventMouseButton and e.pressed and e.button_index==1: hud.click(e.position)
  return
 if g.build_open and not (e is InputEventKey and e.keycode in [KEY_K,KEY_TAB,KEY_M]):
  if e is InputEventKey and e.pressed and not e.echo:
   if role==Roster.SHOOTER: hud.ShooterHUD.key(hud,e.keycode)
   elif Roster.click_hero(role): hud.Build.key(hud,e)
  if e is InputEventMouseButton and e.pressed and e.button_index==1:
   if role==Roster.SHOOTER: hud.ShooterHUD.click(hud,e.position)
   else: hud.Build.click(hud,e.position)
  return
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_F7:
   hud.compact=not hud.compact
   return
  if e.keycode==KEY_TAB:
   g.set_roster(not g.roster)
   return
  if e.keycode==KEY_K and role!=Roster.KING and not g.roster and not g.tutorial_paused():
   if hud.atlas.expanded: g.set_map(false)
   g.set_build(not g.build_open)
   return
  if e.keycode==KEY_F and role==Roster.SHOOTER and not g.roster and not g.tutorial_paused():
   if hud.atlas.expanded: g.set_map(false)
   g.set_eagle(not g.eagle)
   return
  if e.keycode==KEY_Z and (role!=Roster.SHOOTER or e.shift_pressed or hud.atlas.expanded) and not g.roster and not g.tutorial_paused():
   if hud.atlas.expanded: g.rally_at(hud.get_local_mouse_position())
   elif g.placement<0: g.issue(Cmd.RALLY,g.aim_point())
   return
  if e.keycode==KEY_V:
   if hud.atlas.expanded:
    g.rally_at(hud.get_local_mouse_position())
   else: g.issue(Cmd.BACKUP,Vector2.ZERO)
   return
  if e.keycode==KEY_M: g.roster=false
 if g.roster:
  if e is InputEventMouseButton and e.pressed and e.button_index==1: hud.click(e.position)
  return
 if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_M:
  g.set_map(not hud.atlas.expanded)
  return
 if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_L and (not g.tutorial_paused() or g.tutorial.step==Tutorial.WATER):
  g.toggle_water()
  return
 if g.tutorial_paused():
  if e is InputEventMouseButton and e.pressed and e.button_index==1:
   if hud.atlas.expanded and hud.atlas.switch_rect().has_point(e.position): g.toggle_water()
   elif hud.atlas.panel.has_point(e.position) and hud.atlas.dismiss_at(e.position): g.set_map(not hud.atlas.expanded)
  return
 if (not hud.atlas.expanded and not hud.focused() and not Roster.mouse_look(role)
  and e is InputEventMouseButton and e.button_index==1 and e.pressed and hud.SHORTCUTS.has_point(e.position)):
  if hud.CHAT_BUTTON.has_point(e.position): g.comms.open_chat(e.shift_pressed)
  elif e.position.x>=hud.CHAT_BUTTON.end.x: g.set_options(true)
  else: g.set_roster(true)
  return
 if e is InputEventMouseButton and not e.pressed and e.button_index==1:
  g.dragging_map=false
  g.suppress_fire=false
 if role==Roster.KING and g.squad_ui.input(g,e): return
 if pan_input(g,e) or map_input(g,e): return
 var atlas=hud.atlas
 if role==Roster.KING and e is InputEventKey and e.pressed and not e.echo:
  if king_shortcut(g,e,atlas): return
 if atlas.expanded: return
 if g.eagle:
  if e is InputEventMouseButton and e.pressed:
   if e.button_index==4: g.hero_zoom=maxf(9.,g.hero_zoom-2.)
   if e.button_index==5: g.hero_zoom=minf(36.,g.hero_zoom+2.)
  if e is InputEventKey and e.pressed and e.keycode==KEY_SPACE: g.focus=sim.u[g.me].p
  return
 if not Roster.mouse_look(role) and e is InputEventMouseButton and e.pressed:
  if field_click(g,e): return
 if e is InputEventMouseMotion and Roster.mouse_look(role):
  var rate = .00082 if sim.u[g.me].scope else .0026
  g.yaw-=e.relative.x*rate
  g.pitch=clampf(g.pitch-e.relative.y*rate,-1.25,1.18)
 if e is InputEventMouseButton and e.pressed:
  if Roster.click_hero(role):
   match e.button_index:
    MOUSE_BUTTON_LEFT: g.issue(Cmd.MOVE,hero_destination(g,e.position))
    MOUSE_BUTTON_RIGHT:
     if role==Roster.WARRIOR: g.issue(Cmd.MOVE,hero_destination(g,e.position))
    MOUSE_BUTTON_WHEEL_UP: g.hero_zoom=maxf(9.,g.hero_zoom-2.)
    MOUSE_BUTTON_WHEEL_DOWN: g.hero_zoom=minf(36.,g.hero_zoom+2.)
  if role==Roster.SHOOTER:
   match e.button_index:
    MOUSE_BUTTON_LEFT: g.tap_fire=true
    MOUSE_BUTTON_RIGHT: g.issue(Cmd.THIRD)
    MOUSE_BUTTON_WHEEL_DOWN: g.issue(Cmd.NEXT_WEAPON)
    MOUSE_BUTTON_WHEEL_UP: g.issue(Cmd.PREV_WEAPON)
  if role==Roster.KING and e.button_index in [4,5]:
   # Keep the tile beneath the pointer stationary while zooming on the field.
   g.lens.scroll_map(g.zoom,e.button_index,(g.world.point(e.position)-g.focus)/g.zoom)
 if e is InputEventKey and e.pressed and not e.echo:
  if role==Roster.SHOOTER:
   var action=FPS.binding(e.keycode)
   if action>=0: g.issue(action)
  elif role==Roster.KING:
   if e.keycode==KEY_SPACE: g.focus=sim.u[g.me].p
   if e.keycode>=KEY_0 and e.keycode<=KEY_9:
    hud.production_click(posmod(e.keycode-KEY_1,10))
  else: hero_key(g,e)

# Resolve a click on a visible figure to its feet. Only the destination
# crosses the network. The simulation validates visibility and target locks.
static func hero_destination(g,pixel:Vector2) -> Vector2:
 var world=g.world
 var ground=world.point(pixel)
 var point=ground
 var best=INF
 var cam=world.cam
 for b in g.sim.u.values():
  if b.t==g.side or not g.sim.active(b) or g.sim.solid(b): continue
  if b.p.distance_squared_to(ground)>100. or not world.sight.detects(b): continue
  var model=world.models.get(b.id)
  if not model or not model.visible or cam.is_position_behind(model.position): continue
  var base=model.position
  var height=1.82*model.scale.y if b.id<Roster.SIZE else 1.65
  var feet=cam.unproject_position(base)
  var top=cam.unproject_position(base+Vector3.UP*height)
  var nearest=Geometry2D.get_closest_point_to_segment(pixel,feet,top)
  var distance=nearest.distance_squared_to(pixel)
  var radius=feet.distance_to(cam.unproject_position(base+Vector3.RIGHT*b.r))
  if distance<best and distance<=radius*radius:
   best=distance
   point=b.p
 return point

static func field_click(g,e:InputEventMouseButton) -> bool:
 var hud=g.hud
 var squad_ui=g.squad_ui
 if g.player_role==Roster.KING:
  if e.button_index==2 and hud.tools.page!=hud.tools.CLOSED:
   hud.tools.page=hud.tools.CLOSED
   return true
  if e.button_index==2 and g.placement>=0:
   g.placement=-1
   return true
  if not g.tutorial and hud.city.contains(hud,e.position):
   if e.button_index==1: hud.city.click(hud,e.position)
   return true
  if e.button_index==1 and hud.focused() and hud.Field.Command.click(hud,e):
   hud.tools.page=hud.tools.CLOSED
   return true
  if e.button_index==1 and hud.sidebar_click(e.position,g.player_role): return true
  if hud.king_panel_at(e.position): return true
  hud.tools.page=hud.tools.CLOSED
  var p=g.world.point(e.position)
  var pin=hud.pinned_resource(e.position)
  if pin and g.placement==Cmd.GATHER: p=pin.p
  if g.placement>=0 and e.button_index==1:
   squad_ui.place(g,p)
   return true
  if e.button_index==2:
   if pin and squad_ui.worker(g): squad_ui.context(g,pin.p)
   elif squad_ui.ids.size(): squad_ui.context(g,p,e.shift_pressed)
   elif pin: g.issue(Cmd.GATHER_ONE,pin.p)
   else: g.issue(Cmd.march(g.army,e.shift_pressed),p)
   return true
  if e.button_index==1:
   squad_ui.pick(g,e)
   return true
  return false
 if hud.action_bounds().has_point(e.position):
  if e.button_index==1 and Roster.click_hero(g.player_role):
   for slot in 4:
    if hud.skill_box(slot).has_point(e.position) and Match.Progress.can_train(g.sim.u[g.me],slot):
     g.issue(Cmd.TRAIN_SKILL+slot)
     return true
  if e.button_index==1 and hud.layout_button().has_point(e.position): hud.compact=not hud.compact
  return true
 if e.button_index==1 and hud.sidebar_click(e.position,g.player_role): return true
 if g.placement>=0 and e.button_index in [1,2]:
  if e.button_index==1: g.issue(g.placement,g.world.point(e.position))
  g.placement=-1
  return true
 return false

static func tutorial_input(g,e):
 var tutorial=g.tutorial
 var hud=g.hud
 if g.options or g.roster or g.sim.winner>=0: return false
 if g.comms.inspecting:
  if e is InputEventMouseMotion: tutorial.inspect(hud,e.position)
  if e is InputEventKey and e.keycode==KEY_ESCAPE: tutorial.inspected=false
  if e is InputEventKey and e.keycode==KEY_F1 and not e.pressed and tutorial.step==Tutorial.INSPECT and tutorial.inspected:
   tutorial.step=Tutorial.MOVE
  return false
 if g.comms.busy(): return false
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_H or (tutorial.step==Tutorial.DONE and e.keycode in [KEY_ENTER,KEY_KP_ENTER]):
   g.tutorial=null
   if hud.atlas.expanded: g.set_map(false)
   return true
  if e.keycode==KEY_N and tutorial.step<Tutorial.DONE:
   tutorial.skipped+=1
   if tutorial.step<=Tutorial.WATER: tutorial.step=Tutorial.INSPECT
   else: tutorial.step+=1
   if hud.atlas.expanded: g.set_map(false)
   g.focus_lesson()
   return true
  if e.keycode==KEY_SPACE and tutorial.step==Tutorial.SPECIAL and g.player_role==Roster.KING:
   g.focus_lesson()
   return true
 return false

static func map_input(g,e):
 var hud=g.hud
 var sim=g.sim
 var atlas=hud.atlas
 var role=g.player_role
 if atlas.expanded or g.eagle or not Roster.mouse_look(role):
  if e is InputEventMouseMotion and g.dragging_map:
   g.look_at_map(atlas.unproject(e.position))
   return true
  if e is InputEventMouseButton and e.pressed:
   if g.eagle and not atlas.expanded and e.button_index==MOUSE_BUTTON_LEFT:
    if hud.objective_rect.has_point(e.position): return hud.sidebar_click(e.position,role)
    var shop=hud.Field.SHOP if hud.focused() else hud.ShooterHUD.SHOP
    if shop.has_point(e.position):
     g.set_build(true)
     return true
   var ally=hud.Field.ally_at(hud,e.position)
   if ally>=0:
    if e.button_index==1 and sim.u.has(ally): g.look_at_map(sim.u[ally].p)
    return true
   if atlas.expanded:
    if e.button_index==1 and atlas.toggle_filter(e.position): return true
    if e.button_index==1 and atlas.switch_rect().has_point(e.position):
     g.toggle_water()
     return true
    var spring=atlas.spring_at(e.position)
    if spring:
     if e.button_index==1 and (g.eagle or not Roster.mouse_look(role)):
      g.look_at_map(spring.p)
      g.set_map(false)
     elif e.button_index==2 and role==Roster.KING:
      if g.squad_ui.ids.size(): g.squad_ui.context(g,spring.p)
      else: g.issue(Cmd.GATHER_ONE,spring.p)
     elif e.button_index==MOUSE_BUTTON_MIDDLE: g.rally_at(e.position)
     return true
   if atlas.bounds.has_point(e.position):
    var p=sim.clamp_map(atlas.unproject(e.position))
    if g.placement==Cmd.SAIL and e.button_index==2:
     g.placement=-1
    elif g.placement==Cmd.SAIL and e.button_index==1:
     g.issue(Cmd.SAIL,p)
     g.placement=-1
    elif atlas.expanded and e.button_index==MOUSE_BUTTON_MIDDLE:
     g.rally_at(e.position)
    elif role==Roster.KING and e.button_index==2:
     var site=atlas.site_at(e.position) if atlas.expanded else null
     if g.squad_ui.ids.size(): g.squad_ui.context(g,site.p if site else p,e.shift_pressed)
     elif site: g.issue(Cmd.GATHER_ONE,site.p)
     elif (not atlas.expanded or atlas.filter_index<0) and sim.Vale.Isles.walkable(p): g.issue(Cmd.march(g.army,e.shift_pressed),p)
    elif role==Roster.KING and e.button_index==1:
     if atlas.expanded and not atlas.water_view: atlas.pin_site(e.position)
     g.focus=p
     g.dragging_map=true
    elif (g.eagle or Roster.click_hero(role)) and e.button_index==1:
     g.look_at_map(p)
     if atlas.expanded: g.set_map(false)
     else: g.dragging_map=true
    elif Roster.click_hero(role) and e.button_index==2:
     g.issue(Cmd.MOVE,p)
    elif role==Roster.KING and e.button_index in [4,5]:
     g.lens.scroll_map(g.zoom,e.button_index,Vector2.ZERO)
    return true
   if atlas.panel.has_point(e.position) or atlas.expanded:
    if e.button_index==1 and atlas.dismiss_at(e.position): g.set_map(not atlas.expanded)
    return true
 return false

static func pan_input(g,e):
 if (g.eagle or not Roster.mouse_look(g.player_role)) and not g.hud.atlas.expanded:
  if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_MIDDLE:
   g.panning=e.pressed
   return true
  if g.panning and e is InputEventMouseMotion:
   g.look_at_map(g.focus+g.world.point(e.position-e.relative)-g.world.point(e.position))
   return true
 return false

static func king_shortcut(g,e,atlas):
 var hud=g.hud
 if e.keycode in [KEY_T,KEY_N,KEY_Q,KEY_E,KEY_F,KEY_G,KEY_H] or e.alt_pressed: hud.tools.page=hud.tools.CLOSED
 if e.keycode==KEY_R and not atlas.expanded and not g.tutorial:
  g.squad_ui.start_wall(g)
  return true
 if e.keycode==KEY_F2 and not atlas.expanded and not g.tutorial:
  hud.city.toggle(g)
  return true
 if g.squad_ui.shortcut(g,e): return true
 if e.keycode==KEY_Y and not atlas.expanded:
  g.placement=Cmd.FARM
  return true
 var fleet_keys=[KEY_I,KEY_O,KEY_P,KEY_J,KEY_K,KEY_U]
 if e.keycode in fleet_keys:
  if e.keycode==KEY_J and e.shift_pressed: return true
  if e.keycode==KEY_U: g.issue(Cmd.REINFORCE,Vector2.ZERO)
  else: g.issue(Cmd.SHIPBUILDING+fleet_keys.find(e.keycode))
  return true
 if e.keycode==KEY_G:
  g.issue(Cmd.AUTO_GATHER,Vector2.ZERO)
  return true
 if e.keycode==KEY_F:
  g.placement=-1
  g.issue(Cmd.HOME_GUARD,Vector2.ZERO)
  return true
 if e.keycode==KEY_Q and not atlas.expanded:
  var pin=hud.pinned_resource(g.get_viewport().get_mouse_position())
  g.issue(Cmd.GATHER_ONE if e.shift_pressed else Cmd.GATHER,pin.p if pin else g.aim_point())
  return true
 if e.keycode==KEY_Q and atlas.expanded:
  var cursor=g.get_viewport().get_mouse_position()
  var spring=atlas.spring_at(cursor)
  if spring: g.issue(Cmd.GATHER_ONE if e.shift_pressed else Cmd.GATHER,spring.p)
  elif atlas.bounds.has_point(cursor):
   var site=atlas.site_at(cursor)
   if site: g.issue(Cmd.GATHER_ONE if e.shift_pressed else Cmd.GATHER,site.p)
   elif atlas.filter_index<0: g.issue(Cmd.GATHER_ONE if e.shift_pressed else Cmd.GATHER,atlas.unproject(cursor))
  return true
 if e.keycode==KEY_T:
  g.army=(g.army+1)%4
  return true
 if e.keycode==KEY_E:
  if not atlas.expanded or atlas.bounds.has_point(g.get_viewport().get_mouse_position()):
   g.issue(Cmd.march(g.army,e.shift_pressed))
  return true
 return false

static func hero_key(g,e):
 var sim=g.sim
 var role=g.player_role
 var a=sim.u[g.me]
 var i = [KEY_Q,KEY_E,KEY_F,KEY_R].find(e.keycode)
 if i>=0 and e.ctrl_pressed:
  g.issue(Cmd.TRAIN_SKILL+i)
  return
 if i>=0 and Roster.click_hero(role) and not Match.Progress.rank(a,i):
  var tip="Ultimate requires level 6" if i==3 and a.level<6 else ("Ctrl + "+g.hud.KEYS[i]+" to learn" if a.points else "Skill not learned   ·   K")
  sim.note(a,tip)
  return
 var trace_blade=role==Roster.WARRIOR and not Match.Warrior.front(a)
 var trace_roots=role==Roster.WIZARD and not e.shift_pressed and sim.Wizard.Forest.elf(a)
 if i==Cmd.SECONDARY and (trace_blade or trace_roots):
  g.stroke=PackedVector2Array([sim.clamp_map(g.aim_point())])
  return
 if i>=0 and e.shift_pressed and role==Roster.WIZARD:
  if i==0: g.issue(Cmd.MEND if sim.Arcana.human(a) else 0,a.p)
  else: g.issue(Cmd.FROST+i-1)
 elif i>=0: g.issue(i)
 var j = [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0].find(e.keycode)
 if j>=0 and j<5:
  g.placement=-1
  g.issue(Cmd.POWER+j)
 if e.keycode==KEY_G and role!=Roster.KING: g.issue(Cmd.RESCUE,Vector2.ZERO)
 if e.keycode==KEY_B: g.issue(Cmd.RECALL)
 if e.keycode==KEY_SPACE:
  if role==Roster.WIZARD and a.spell: g.issue(Cmd.CANCEL_CAST)
  else:
   g.following=true
   g.panning=false
   g.dragging_map=false
   g.focus=a.p
