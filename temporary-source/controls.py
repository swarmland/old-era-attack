from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change('game',('var hero_zoom=HERO_DISTANCE','''var hero_zoom=HERO_DISTANCE
var following=true
var panning=false
var build_open=false
var last_reward=-1.
var last_level=1
var level_flash=-10.'''),('func set_map(open):','''func look_at_map(p):
 focus=sim.clamp_map(p)
 following=false

func set_map(open):
 panning=false
 build_open=false'''),('func set_roster(open):','func set_roster(open):\n build_open=false\n panning=false'),('func set_options(open):','func set_options(open):\n build_open=false\n panning=false'),
(' hero_zoom=HERO_DISTANCE\n if not lobby',''' hero_zoom=HERO_DISTANCE
 following=true
 last_reward=-1.
 last_level=sim.u[slot].level
 level_flash=-10.
 if not lobby'''),
('   focus=sim.clamp_map(atlas.unproject(e.position))','   look_at_map(atlas.unproject(e.position))'),
('     if e.button_index==1 and player_role==Roster.KING:\n      focus=spring.p','     if e.button_index==1 and not Roster.mouse_look(player_role):\n      look_at_map(spring.p)'),
('    elif not Roster.mouse_look(player_role) and e.button_index in [1,2]:','''    elif Roster.click_hero(player_role) and e.button_index==1:
     look_at_map(p)
     if atlas.expanded: set_map(false)
     else: dragging_map=true
    elif Roster.click_hero(player_role) and e.button_index==2:'''),
('  if confirm_leave: confirm_leave=false','  if build_open: build_open=false\n  elif confirm_leave: confirm_leave=false'),
('  if e.keycode==KEY_T:\n   set_roster','  if e.keycode==KEY_TAB:\n   set_roster'),('  if e.keycode==KEY_TAB:\n   army=', '  if e.keycode==KEY_T:\n   army='),
('  if e.keycode==KEY_Z and not roster', '''  if e.keycode==KEY_K and Roster.click_hero(player_role) and not roster and not tutorial_paused():
   if hud.atlas.expanded: set_map(false)
   build_open=not build_open
   return
  if e.keycode==KEY_Z and not roster'''),
(' if map_input(e): return',''' if build_open:
  if e is InputEventMouseButton and e.pressed and e.button_index==1: hud.Build.click(hud,e.position)
  return
 if Roster.click_hero(player_role) and not atlas.expanded:
  if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_MIDDLE:
   panning=e.pressed
   return
  if panning and e is InputEventMouseMotion:
   look_at_map(focus+world.point(e.position-e.relative)-world.point(e.position))
   return
 if map_input(e): return'''),
('hero_zoom=maxf(10.,hero_zoom-1.5)','hero_zoom=maxf(9.,hero_zoom-2.)'),('hero_zoom=minf(23.,hero_zoom+1.5)','hero_zoom=minf(36.,hero_zoom+2.)'),
(' var trace_blade=', ''' if i>=0 and e.ctrl_pressed:
  issue(Cmd.TRAIN_SKILL+i)
  return
 var trace_blade='''),
('  if player_role==Roster.WIZARD: issue(Cmd.CANCEL_CAST)\n  else: focus=sim.u[me].p','''  if player_role==Roster.WIZARD and sim.u[me].spell: issue(Cmd.CANCEL_CAST)
  else:
   following=true
   panning=false
   dragging_map=false
   focus=sim.u[me].p'''),
(' # Both follow views look down at most 60 m of terrain.', ' # Both hero views look down at the terrain.'),
('  focus=a.p\n  cam.fov=46.', '''  var pan=input_dir() if not tutorial_paused() and not build_open else Vector2.ZERO
  if pan!=Vector2.ZERO: look_at_map(focus+pan*dt*hero_distance*2.)
  if following: focus=a.p
  else: base=Vector3(focus.x,sim.Arcana.elevation(sim.crowns,focus),focus.y)
  world.following=following
  cam.fov=46.'''),
('func play_effects():','''func play_effects():
 var hero=sim.u[me]
 var receipt=hero.get("receipt",{})
 if hero.level>last_level:
  level_flash=elapsed
  sound.cue(6,-6)
 elif receipt and receipt.at>last_reward and sim.clock-receipt.at<1.:
  sound.cue(5 if receipt.hero else 3,-7 if receipt.hero else -15)
 last_level=hero.level
 if receipt: last_reward=receipt.at'''))
change('world',('var preview_race=', 'var following=true\nvar preview_race='),(' var follow=Roster.click_hero(role) and not menu',' var follow=Roster.click_hero(role) and not menu and following'),('var cutaway=(overhead or follow) and not menu','var cutaway=overhead and not menu'),('  if follow and b.k!="tree" and sim.solid(b):','  if follow and b.k in sim.BASES+["wall"]:'),('   # The lower hero view projects the canopy farther behind its trunk.','   # Keep full-size trees in hero views. Only the strategy camera compresses them.'),('obscures(b.p,hero_points,2.9 if follow else 2.5,8. if follow else 4.2)','obscures(b.p,hero_points,2.5,4.2)'))
p=Path('canopy.gdshader')
s=p.read_text().replace('if(hero_depth>0.', 'if(UV.x>=0. && hero_depth>0.').replace('if(grain>visibility)', 'if(grain>mix(.32,1.,visibility))')
p.write_text(s)
change('sound',(' for j in 5:', ' for j in 7:'),('[.14,.34,.25,.18,.8]', '[.14,.34,.25,.18,.8,.58,1.25]'),('   data.encode_s16','''    5,6:
     var notes=[392.,587.,784.] if j==5 else [330.,415.,494.,660.,988.]
     for k in notes.size():
      var age=t-k*(.062 if j==5 else .105)
      if age<0: break
      var phase=TAU*notes[k]*age
      wave+=(.44*sin(phase)+.13*sin(phase*2.01))*minf(age*160.,1.)*exp(-6.*age)
     if j==5: wave+=.44*sin(TAU*t*(130.-80.*q))*exp(-18.*t)
   data.encode_s16'''))
for n in ['test_map','test_menu','test_comms']:
 p=Path(n+'.gd')
 p.write_text(p.read_text().replace('key(KEY_T)','key(KEY_TAB)').replace('"T shows the live','"Tab shows the live').replace('mouse(atlas.project(target),1)\n check(g.sim.u[0].goal','''mouse(atlas.project(target),1)
 g.camera(.05)
 check(not g.following and g.focus.distance_to(target)<.01 and g.sim.u[0].goal==before,"Inspect without moving")
 key(KEY_SPACE)
 check(g.following,"Space recenters")
 mouse(atlas.project(target),2)
 check(g.sim.u[0].goal'''))
change('king_hud',('"Tab"','"T"'),('Tab cycles','T cycles'))
change('test_balance',('for i in 30: m.reward','for i in 56: m.reward'),('a.level==10 and a.points==8 and a.xp==0 and a.cap==5750,"Levels and talents stop at ten"', 'a.level==30 and a.points==28 and a.xp==0 and a.cap==8450,"Levels and talents stop at thirty"'),('a.cap==6010 and a.points==7','a.cap==8710 and a.points==27'),('a.level==10,"Level cap','a.level==30,"Level cap'),('enemy.xp==50','enemy.xp==74'))
