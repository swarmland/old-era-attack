from pathlib import Path
def edit(file,*pairs):
 p=Path(file)
 s=p.read_text()
 (Path('.tmp/heroview')/file).write_text(s)
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
edit('roster.gd',(' return job==SHOOTER or job==WIZARD',''' return job==SHOOTER

static func click_hero(job:int) -> bool:
 return job==WARRIOR or job==WIZARD'''))
edit('game.gd',('var zoom = 33.', '''var zoom = 33.
const HERO_DISTANCE=16.
const HERO_ANGLE=deg_to_rad(37.)
var hero_distance=HERO_DISTANCE
var hero_zoom=HERO_DISTANCE'''),
(' # Shorten the initial follow distance so the camera clears the gate.\n if player_role==Roster.WIZARD: pitch=-.39',' hero_distance=HERO_DISTANCE\n hero_zoom=HERO_DISTANCE'),
('func wizard_offset():\n return clampf(1.88/maxf(.01,-tan(pitch)),1,6)\n\n',''),
(''' if a.role in [1,2]:
  var forward = Vector2(-sin(yaw),-cos(yaw))
  var distance = FPS.eye(a) if a.role==1 else 4.6
  var reach = distance/maxf(.01,-tan(pitch))-(0. if a.role==1 else wizard_offset())
  return a.p+forward*clampf(reach,0,18)+(forward.orthogonal()*-1.1 if a.role==2 else Vector2.ZERO)''',''' if a.role==Roster.SHOOTER:
  var forward = Vector2(-sin(yaw),-cos(yaw))
  return a.p+forward*clampf(FPS.eye(a)/maxf(.01,-tan(pitch)),0,18)'''),
('  if not Roster.mouse_look(player_role) and e.button_index in [1,2]: issue(Cmd.MOVE)','''  if Roster.click_hero(player_role):
   match e.button_index:
    MOUSE_BUTTON_LEFT: issue(Cmd.MOVE,world.point(e.position))
    MOUSE_BUTTON_RIGHT:
     if player_role==Roster.WARRIOR: issue(Cmd.MOVE,world.point(e.position))
    MOUSE_BUTTON_WHEEL_UP: hero_zoom=maxf(10.,hero_zoom-1.5)
    MOUSE_BUTTON_WHEEL_DOWN: hero_zoom=minf(23.,hero_zoom+1.5)'''),
('1.18 if player_role==Roster.SHOOTER else -.05','1.18'),
(' if a.role in [1,2]:\n  cam.fov',' if a.role==Roster.SHOOTER:\n  cam.fov'),
('''  cam.position=base+Vector3.UP*FPS.eye(a) if a.role==1 else base+Vector3.UP*4.6+Vector3(sin(yaw),0,cos(yaw))*wizard_offset()+cam.global_basis.x*1.1
 else:
  if a.role==3 and not tutorial_paused(): focus=sim.clamp_map(focus+input_dir()*dt*zoom*1.08)
  else: focus=focus.lerp(a.p,minf(1,dt*12))''','''  cam.position=base+Vector3.UP*FPS.eye(a)
 elif Roster.click_hero(a.role):
  # North stays up. All four screen corners hit the ground even at max zoom.
  hero_distance=lerpf(hero_distance,hero_zoom,1.-exp(-14.*dt))
  focus=a.p
  cam.fov=46.
  cam.rotation=Vector3(-HERO_ANGLE,0,0)
  cam.position=base+Vector3.UP*.85+cam.basis.z*hero_distance
 else:
  if not tutorial_paused(): focus=sim.clamp_map(focus+input_dir()*dt*zoom*1.08)
  else: focus=focus.lerp(a.p,minf(1,dt*12))'''),
('cam.size=zoom if a.role==3 else 22','cam.size=zoom'),
(' apply_controls(me,movement,aim,fire,stance)',' if Roster.mouse_look(player_role): apply_controls(me,movement,aim,fire,stance)'))
edit('match.gd',('a.role in [1,2]','Roster.mouse_look(a.role)'),('if a.role==0: a.target=Warrior.pick','if Roster.click_hero(a.role): a.target=Warrior.pick'),
('  if a.role==Roster.SHOOTER: speed*=Shooter.pace(a)','  speed*=Shooter.pace(a)'),
('  if a.role==1:\n   if a.fire: Shooter.trigger(self,a)\n   return','  if a.fire: Shooter.trigger(self,a)\n  return'),
('(a.role==0 and a.target==enemy.id)','(Roster.click_hero(a.role) and a.target==enemy.id)'),
('(not player or a.role in [0,3])','(not player or not Roster.mouse_look(a.role))'),
('  if player and a.role==2 and (not a.fire or a.p.direction_to(b.p).dot(Vector2(a.aim.x,a.aim.z).normalized())<.88): continue\n',''))
edit('world.gd',('var follow=role==Roster.WIZARD and not menu','var follow=Roster.click_hero(role) and not menu'),
('  if follow and sim.solid(b):\n   var nearest = Geometry2D.get_closest_point_to_segment(b.p,eye,sim.u[me].p)\n   if nearest.distance_to(b.p)<b.r+1.25: shown=false','''  if follow and sim.solid(b):
   # Only cut away scenery between the camera and the hero at blocking height.
   var offset=b.p-sim.u[me].p
   var top=7. if b.k=="palace" else 5.
   if offset.y>0. and offset.y<eye.y-sim.u[me].p.y and absf(offset.x)<b.r+1.:
    if (offset.y-b.r)*-tan(cam.rotation.x)<top: shown=false'''),
('the rendered wizard','the rendered hero'),('if b.id==me and b.k=="wizard" and not overhead:', 'if b.id==me and follow:'))
edit('hud.gd',(' if role==0:', ' if Roster.click_hero(role):'),('r in [1,2]','Roster.mouse_look(r)'),('r in [0,3]','not Roster.mouse_look(r)'),('b.id==a.target and r==0','b.id==a.target and Roster.click_hero(r)'),('var gap=4. if r!=1 else ShooterHUD.gap','var gap=ShooterHUD.gap'),('Shift for alternate spells. Space cancels a cast.','Click to move or chase. Aim spells with the cursor.'),('Click to chase. Nearby attacks are automatic.','Click to move or chase. Scroll to zoom.'))
edit('tactical_map.gd',(' if a.role in [0,3]:',''' if Roster.click_hero(a.role):
  var footprint=PackedVector2Array()
  for pixel in [Vector2.ZERO,Vector2(hud.size.x,0),hud.size,Vector2(0,hud.size.y)]:
   footprint.append(project(world.point(pixel)))
  var clip=PackedVector2Array([bounds.position,Vector2(bounds.end.x,bounds.position.y),bounds.end,Vector2(bounds.position.x,bounds.end.y)])
  for poly in Geometry2D.intersect_polygons(footprint,clip):
   hud.draw_colored_polygon(poly,Color("fff9db0d"))
   poly.append(poly[0])
   hud.draw_polyline(poly,Color("fffae2ad"),1.45,true)
 elif a.role==Roster.KING:'''),('a.role in [0,3]','not Roster.mouse_look(a.role)'))
edit('tutorial.gd',('Roster.WARRIOR: return ["Click","Click the gold ring to move","Click an enemy to chase. Close attacks are automatic."]','Roster.WARRIOR,Roster.WIZARD: return ["LMB","Left click the gold ring to move","Click an enemy to chase and attack. Scroll to zoom."]'))
edit('test_tutorial.gd',('if role==0: g.issue(g.Cmd.MOVE','if g.Roster.click_hero(role): g.issue(g.Cmd.MOVE'))
edit('test_menu.gd',(' check(g.wizard_offset()<g.sim.Fort.FRONT-g.sim.Fort.MUSTER-1.,"Wizard starts clear of the gate")',''' g.camera(.016)
 check(g.world.cam.projection==Camera3D.PROJECTION_PERSPECTIVE and not g.Roster.mouse_look(g.player_role),"Wizard follows with a visible pointer")'''),('Release F1 returns to mouse look','Release F1 returns to cursor targeting'))
edit('README.md',('WASD and mouse. Hold left click to attack in a forward cone. Aim at the ground for spells.','Left-click to move or chase. Basic attacks are automatic. Aim spells with the cursor.'),('The **King** manages','Warrior and Wizard share a lower, north-up perspective camera. Scroll to zoom, left-click terrain to move, or click an enemy’s feet to follow and attack in range.\n\nThe **King** manages'),('With the Warrior and King','With the Warrior, Wizard and King'),('Warrior and King can also','Warrior, Wizard and King can also'),('up to 18 m for Shooter and Wizard','up to 18 m for Shooter'),('The Warrior can click the gold strip to reopen the shop. The Warrior can click the HUD switch','The Warrior and Wizard can click the gold strip to reopen the shop or click the HUD switch'))
