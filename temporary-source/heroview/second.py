from pathlib import Path
def edit(file,*pairs):
 p=Path(file)
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
edit('world.gd',('func obscures(p:Vector2,points:Array[Vector2],radius:float)','func obscures(p:Vector2,points:Array[Vector2],radius:float,span=4.2)'),('p.y-4.2,p.y','p.y-span,p.y'),
(' var cutaway=overhead and not menu',' var follow=Roster.click_hero(role) and not menu\n var cutaway=(overhead or follow) and not menu'),
(' var follow=Roster.click_hero(role) and not menu\n var eye',' var eye'),
('  if follow and sim.solid(b):','  if follow and b.k!="tree" and sim.solid(b):'),
('   # Orthographic projection puts the canopy about 3 m behind the trunk.','   # The lower hero view projects the canopy farther behind its trunk.'),
('obscures(b.p,hero_points,2.5)','obscures(b.p,hero_points,2.9 if follow else 2.5,8. if follow else 4.2)'))
edit('game.gd',('func field_click(e:InputEventMouseButton) -> bool:','''# Resolve a click on a visible figure to its feet. Only the destination
# crosses the network. The simulation validates visibility and target locks.
func hero_destination(pixel:Vector2) -> Vector2:
 var point=world.point(pixel)
 var best=INF
 var cam=world.cam
 for b in sim.u.values():
  if b.t==side or not sim.active(b) or sim.solid(b): continue
  if b.p.distance_squared_to(point)>100. or not world.in_sight(b.p): continue
  var model=world.models.get(b.id)
  if not model or not model.visible or cam.is_position_behind(model.position): continue
  var base=model.position
  var height=2.6 if b.id<Roster.SIZE else 1.65
  var feet=cam.unproject_position(base)
  var top=cam.unproject_position(base+Vector3.UP*height)
  var nearest=Geometry2D.get_closest_point_to_segment(pixel,feet,top)
  var distance=nearest.distance_squared_to(pixel)
  var radius=feet.distance_to(cam.unproject_position(base+Vector3.RIGHT*b.r))
  if distance<best and distance<=radius*radius:
   best=distance
   point=b.p
 return point

func field_click(e:InputEventMouseButton) -> bool:'''),('issue(Cmd.MOVE,world.point(e.position))','issue(Cmd.MOVE,hero_destination(e.position))'),
(' var point=world.point(pixel)\n var best',' var ground=world.point(pixel)\n var point=ground\n var best'),('b.p.distance_squared_to(point)>100.', 'b.p.distance_squared_to(ground)>100.'))
edit('test_authority.gd',(' check(not stream.allow_controls(Roster.WIZARD,Vector2.ONE,Vector3.RIGHT,1.),"Reject excess movement")',''' check(not stream.allow_controls(Roster.SHOOTER,Vector2.ONE,Vector3.RIGHT,1.),"Reject excess movement")
 for role in [Roster.WARRIOR,Roster.WIZARD]:
  check(not stream.allow_controls(role,Vector2.RIGHT,Vector3.RIGHT,1.),"Click heroes reject continuous movement")
  check(stream.allow_action(role,Cmd.MOVE,Vector2.RIGHT,1.),"Click heroes accept map destinations")'''))
edit('test_map.gd',(' for role in [1,2]:',''' var cam=g.world.cam
 g.camera(.1)
 var offset=cam.position-g.world.pos(g.sim.u[0].p)
 var orientation=cam.basis
 var fov=cam.fov
 for role in [1,2]:'''),('  key(KEY_L)\n  check(atlas.expanded and atlas.water_view and not g.wants_fire()', '''  if role==g.Roster.WIZARD:
   g.camera(.1)
   var hero=g.sim.u[g.me]
   check(cam.projection==Camera3D.PROJECTION_PERSPECTIVE and cam.basis.is_equal_approx(orientation) and cam.fov==fov and (cam.position-g.world.pos(hero.p)).is_equal_approx(offset),"Wizard and Warrior use the same follow camera")
   check(absf(cam.rotation.x)<atan2(39.,29.),"Hero angle is lower than the King camera")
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
  check(atlas.expanded and atlas.water_view and not g.wants_fire()'''))
edit('test_wizard.gd',('func _initialize():\n check_channel()', '''func check_click_orders():
 var m=arena(0)
 var a=m.u[2]
 var enemy=m.u[4]
 enemy.p=Vector2(17,0)
 enemy.goal=enemy.p
 m.command(2,Cmd.MOVE,enemy.p)
 check(a.target==enemy.id,"Clicking a visible enemy locks the Wizard target")
 for i in 12: m.tick(.05)
 check(a.p.x>0. and a.p.x<3. and enemy.hp<enemy.cap,"Wizard approaches and attacks at spell range")
 m.command(2,Cmd.MOVE,Vector2(-4,0))
 check(a.target==-1 and a.goal==Vector2(-4,0),"Ground order clears the Wizard lock")

func _initialize():
 check_click_orders()
 check_channel()'''),(' a.fire=true\n a.aim=Vector3.RIGHT\n a.move=Vector2.RIGHT',' m.command(2,Cmd.MOVE,Vector2.LEFT*6)'),(' a.fire=true\n a.aim=Vector3(1,-2,0).normalized()\n',''),('Basic hit restores mana even while looking down','Automatic basic hit restores mana'))
