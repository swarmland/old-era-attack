from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change("game",('var build_open=false','var build_open=false\nvar eagle=false'),('func set_map(open):','''func set_eagle(open):
 eagle=open
 world.eagle=open
 panning=false
 dragging_map=false
 tap_fire=false
 suppress_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
 focus=sim.u[me].p
 following=false
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED

func set_build(open):
 build_open=open
 panning=false
 dragging_map=false
 if player_role==Roster.SHOOTER:
  tap_fire=false
  suppress_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if open or eagle else Input.MOUSE_MODE_CAPTURED

func set_map(open):'''),('Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED','Input.MOUSE_MODE_VISIBLE if open or eagle else Input.MOUSE_MODE_CAPTURED'),('elif me>=0 and Roster.mouse_look(player_role):\n  Input.mouse_mode=Input.MOUSE_MODE_CAPTURED','elif me>=0 and Roster.mouse_look(player_role):\n  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if eagle else Input.MOUSE_MODE_CAPTURED'),('func reset(msg=""):\n stroke.clear()', 'func reset(msg=""):\n eagle=false\n if world: world.eagle=false\n stroke.clear()'),(' hero_zoom=HERO_DISTANCE\n following=true',' hero_zoom=HERO_DISTANCE\n eagle=false\n if world: world.eagle=false\n following=true'),(' if atlas.expanded or not Roster.mouse_look(player_role):',' if atlas.expanded or eagle or not Roster.mouse_look(player_role):'),('if e.button_index==1 and not Roster.mouse_look(player_role):','if e.button_index==1 and (eagle or not Roster.mouse_look(player_role)):'),('elif Roster.click_hero(player_role) and e.button_index==1:', 'elif (eagle or Roster.click_hero(player_role)) and e.button_index==1:'),(' if Roster.click_hero(player_role) and not hud.atlas.expanded:', ' if (eagle or Roster.click_hero(player_role)) and not hud.atlas.expanded:'),('  if build_open: build_open=false','  if build_open: set_build(false)'),('  elif placement>=0: placement=-1\n  elif me>=0','  elif eagle: set_eagle(false)\n  elif placement>=0: placement=-1\n  elif me>=0'),('  if e is InputEventMouseButton and e.pressed and e.button_index==1: hud.Build.click(hud,e.position)','''  if e is InputEventMouseButton and e.pressed and e.button_index==1:
   if player_role==Roster.SHOOTER: hud.ShooterHUD.click(hud,e.position)
   else: hud.Build.click(hud,e.position)'''),('  if e.keycode==KEY_K and Roster.click_hero(player_role)','  if e.keycode==KEY_K and player_role!=Roster.KING'),('   panning=false\n   dragging_map=false\n   build_open=not build_open','   set_build(not build_open)'),('  if e.keycode==KEY_Z and not roster','''  if e.keycode==KEY_F and player_role==Roster.SHOOTER and not roster and not tutorial_paused():
   if hud.atlas.expanded: set_map(false)
   set_eagle(not eagle)
   return
  if e.keycode==KEY_Z and (player_role!=Roster.SHOOTER or e.shift_pressed) and not roster'''),(' if atlas.expanded: return\n if not Roster.mouse_look', ''' if atlas.expanded: return
 if eagle:
  if e is InputEventMouseButton and e.pressed:
   if e.button_index==4: hero_zoom=maxf(9.,hero_zoom-2.)
   if e.button_index==5: hero_zoom=minf(36.,hero_zoom+2.)
  if e is InputEventKey and e.pressed and e.keycode==KEY_SPACE: focus=sim.u[me].p
  return
 if not Roster.mouse_look'''),(' var follows=me>=0 and Roster.click_hero(sim.u[me].role)',' var follows=me>=0 and (eagle or Roster.click_hero(sim.u[me].role))'),(' if a.role==Roster.SHOOTER:\n  cam.fov',' if a.role==Roster.SHOOTER and not eagle:\n  cam.fov'),(' elif Roster.click_hero(a.role):\n  # North',' elif follows:\n  # North'),(' return not build_open and not comms.busy()', ' return not eagle and not build_open and not comms.busy()'),(' var movement=input_dir().rotated(-yaw)',' var movement=input_dir().rotated(-yaw) if active_input() else Vector2.ZERO'))
change("comms",('if active() and Roster.mouse_look(game.player_role)','if active() and not game.eagle and Roster.mouse_look(game.player_role)'))
change('world',('var following=true','var following=true\nvar eagle=false\nvar supplies=preload("res://supply_art.gd").new()'),(' view_model.visible=not menu and role==Roster.SHOOTER',' supplies.draw(self,sim,me)\n view_model.visible=not menu and not eagle and role==Roster.SHOOTER'),('or b.k=="palace" or in_sight(b.p)','or b.k=="palace" or sight.detects(b)'),('if b.id==me and b.k=="shooter": shown=false','if b.id==me and b.k=="shooter" and not eagle: shown=false'),('if shown and role==Roster.SHOOTER and b.t==t:', 'if shown and not eagle and role==Roster.SHOOTER and b.t==t:'),('   var ally=sim.strike_team(strike)==team','   if strike.get("cloud",false): continue\n   var ally=sim.strike_team(strike)==team'))
change('gait',('duck,air,settle,seated)','duck,air,settle,seated,unit.get("crawl",0.))'))
change('champion',('settle=0.,seated=false):','settle=0.,seated=false,crawl=0.):'),(' var weight=actor.pace*(1.-tuck)*(1.-duck)',' var weight=actor.pace*(1.-tuck)*(1.-duck)*(1.-crawl)'),(' rotate_joint("Spine",Vector3(lean*.6',''' if role=="shooter":
  var pivot=rig.get_bone_pose_position(bones.Hips)
  rotation.x=1.44*crawl
  position=Vector3.UP*lerpf(pivot.y,.22,crawl)-basis*pivot
  lean-=crawl*.38
  if crawl>0.:
   for side in ["Left","Right"]:
    var step=sin(actor.phase)*(1. if side=="Left" else -1.)
    rotate_joint(side+"UpLeg",Vector3(-.12*actor.pace*(1.+step),0.,(.2 if side=="Left" else -.2))*crawl)
    rotate_joint(side+"Leg",Vector3(.16+.3*actor.pace*(1.+step),0,0)*crawl)
 rotate_joint("Spine",Vector3(lean*.6'''),('Vector3(-lean*.64,actor.turn','Vector3(-lean*.64-crawl*.9,actor.turn'))
change('tactical_map',(' if Roster.click_hero(a.role):',' if game.eagle or Roster.click_hero(a.role):'),(' var picked=site_at(hud.pointer)', ''' if expanded and a.role==Roster.SHOOTER:
  for site in sites:
   if sim.Gear.cache(site) and a.get("caches",{}).get(site.id,0.)<=sim.clock:
    var point=project(site.p)+Vector2(12,-11)
    hud.draw_circle(point,8,hud.BASE)
    hud.glyph("bag",point.x,point.y,hud.TEAMS[0],.57)
 var picked=site_at(hud.pointer)'''))
change('hud',('  Build.draw(self,a)','  if a.role==Roster.SHOOTER: ShooterHUD.market(self,a)\n  else: Build.draw(self,a)'),('  draw_shop(a)','  if a.role==Roster.SHOOTER: ShooterHUD.summary(self,a)\n  else: draw_shop(a)'),(' if Roster.mouse_look(r):\n  if a.scope',' if Roster.mouse_look(r) and not game.eagle:\n  if a.scope'),('1–4   Equipment     Q   Swap     R   Reload     Ctrl   Crouch     Space   Jump     5–8   Shop','1–9   Equip     Q   Swap     R   Reload     Z   Prone     F   Eagle     K   Armory'),('Shift walk','Shift sprint'),('5–8   Shop','K   Armory'),('p.y+=b.lift-.53*b.duck','p.y+=b.lift-.53*b.duck-1.65*b.get("crawl",0.)'))
change('test_map',('  key(KEY_Z)\n  check(g.sim.rallies','  key(KEY_Z,role==g.Roster.SHOOTER)\n  check(g.sim.rallies'))
