from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change('match',('func move_order(a,p):\n navigation.routes.erase(a.id)','''func move_order(a,p):
 var route=navigation.routes.get(a.id)
 if route and route.goal.distance_squared_to(p)>1.: navigation.routes.erase(a.id)'''),(' else: q+=n*(radius-q.distance_to(b.p))*.33',''' else:
  # Give click movement a consistent tangent past a body directly on the path.
  if a.id in humans and Roster.click_hero(a.role) and (b.id<Roster.SIZE or b.k=="siege") and dir.dot(n)<-.55:
   var tangent=n.orthogonal()
   q+=tangent*step*(1 if dir.dot(tangent)>=0 else -1)
   q=a.p+(q-a.p).limit_length(step)
  q+=n*maxf(0.,radius-q.distance_to(b.p))*.33'''))
change('navigation',('last=a.p,mask=mask','last=a.p,best=INF,mask=mask'),(''' if route.last.distance_squared_to(a.p)>.16:
  route.last=a.p
  route.until=sim.clock+.75
 elif sim.clock>=route.until:
  routes.erase(a.id)
  return goal''',''' route.last=a.p'''),('''  if a.p.distance_squared_to(point)>.09: return point
  route.next+=1''','''  var gap=a.p.distance_to(point)
  if gap>.3:
   # Circling a corner counts as stalled even if the unit keeps moving.
   if gap<route.best-.18:
    route.best=gap
    route.until=sim.clock+.75
   elif sim.clock>=route.until:
    routes.erase(a.id)
    return goal
   return point
  route.next+=1
  route.best=INF'''))
change('test_navigation',('func changes():','''func changes():
 var human=Match.new()
 human.humans[0]=true
 var hero=human.u[0]
 hero.p=Vector2(-6,0)
 human.u[1].p=Vector2.ZERO
 human.hero_contacts=[hero,human.u[1]]
 for i in 60:
  human.walk(hero,Vector2(6,0),.05,6.)
  human.separate_hero(hero)
 check(hero.p.x>5.5,"Pass a stationary hero on the centerline")
 hero.p=Vector2(-10,0)
 barrier(human,true)
 for i in 160:
  human.move_order(hero,Vector2(10,0))
  human.clock+=.05
  human.walk(hero,hero.goal,.05,6.)
 check(hero.p.x>9.5 and human.navigation.searches==1,"Repeated clicks preserve the detour")'''))
change('test_map',('  check(not g.wants_fire(),"Fire disabled on expanded map")','''  if role==g.Roster.WIZARD:
   check(not atlas.expanded and not g.following and hero_goal(g)==goal_before,"Full map inspects a location and returns to the field")
   key(KEY_M)
  check(not g.wants_fire(),"Fire disabled on expanded map")'''.replace('hero_goal(g)','g.sim.u[role].goal')),('  var press=InputEventMouseButton.new()', '  var goal_before=g.sim.u[role].goal\n  var press=InputEventMouseButton.new()'),(' var cam=g.world.cam',''' g.sim.reward(g.sim.u[0],500,100)
 key(KEY_K)
 var ui=g.hud.Build
 var origin=ui.bounds(g.hud).position
 await process_frame
 mouse(origin+ui.tile(0).get_center(),1)
 mouse(origin+ui.tile(9).get_center(),1)
 mouse(origin+ui.tile(16).get_center(),1)
 check(g.build_open and g.sim.u[0].ranks[0]==1 and g.sim.u[0].items[1]=="Striders" and g.sim.u[0].forged==2,"Train, purchase and forge through the build panel")
 key(KEY_ESCAPE)
 check(not g.build_open and not g.options,"Close build without leaving play")
 var cam=g.world.cam'''))
change("world",(" var tree_range=",''' var tree_focus=pos(sim.u[me].p) if follow else cam.position
 var tree_range='''),('cam.position.distance_squared_to(n.position)>tree_range','tree_focus.distance_squared_to(n.position)>tree_range'))
