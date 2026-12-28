extends SceneTree
const Match=preload("res://match.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func barrier(m,pocket=false):
 var sections=[]
 for j in range(-2,3): sections.append(m.spawn("wall",1,Vector2(0,3.3*j)))
 if pocket:
  for j in range(1,3):
   for side in [-1,1]: sections.append(m.spawn("wall",1,Vector2(-3.3*j,6.6*side)))
 return sections

func travel(m,a,goal,ticks):
 for i in ticks:
  m.clock+=.05
  m.walk(a,goal,.05,6.)
  if a.p.distance_to(goal)<.3: return true
 return false

func detours():
 for pocket in [false,true]:
  var m=Match.new()
  var a=m.u[0]
  a.p=Vector2(-10,0)
  barrier(m,pocket)
  check(travel(m,a,Vector2(10,0),180),"Walk around a %s"%("U-shaped enclosure" if pocket else "five-section wall"))
  check(m.navigation.searches==1,"Reuse the same path around connected sections")
  check(not a.has("route"),"Waypoints stay out of replicated unit data")
 var m=Match.new()
 var a=m.u[0]
 a.p=Vector2(-20,-55)
 check(travel(m,a,Vector2(-8,-55),75) and not m.navigation.searches,"Slide along the north ridge without a search")
 a.p=m.Fort.point(0,65,6)
 check(travel(m,a,m.Fort.point(0,81,2),100),"An angled friendly order finds the castle door")
 a.p=m.Fort.point(1,65,6)
 var destination=m.Fort.point(1,81,2)
 check(not travel(m,a,destination,100) and not m.Fort.inside(1,a.p),"Pathfinding cannot grant castle access")
 var waiting=a.p
 var planned=m.navigation.searches
 travel(m,a,destination,40)
 check(a.p==waiting and m.navigation.searches==planned,"Sealed castle order waits without oscillation or repeated searches")
 m.crowns[0].fort.ready=true
 m.u[m.crowns[1].fort.gate].hp=0
 check(travel(m,a,destination,120),"A previously blocked hero can use the breached door")

func changes():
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
 check(hero.p.x>9.5 and human.navigation.searches==1,"Repeated clicks preserve the detour")
 var m=Match.new()
 var a=m.u[0]
 a.p=Vector2(-6,0)
 var sections=barrier(m)
 travel(m,a,Vector2(10,0),16)
 check(m.navigation.routes.has(0),"Blocked move creates a route")
 m.move_order(a,Vector2(-10,0))
 check(not m.navigation.routes.has(0) and travel(m,a,a.goal,36),"New order cancels a detour")
 travel(m,a,Vector2(10,0),30)
 for wall in sections:
  wall.life=.01
  m.tick_unit(wall,.05)
 check(m.navigation.routes.is_empty() and m.navigation.grids.is_empty(),"Expired walls reopen the lane")
 check(travel(m,a,Vector2(10,0),50),"Use the reopened shortcut")
 m=Match.new()
 a=m.u[0]
 a.p=Vector2(-4,0)
 barrier(m)
 m.Warrior.claim(a,1)
 m.command(0,m.Cmd.TRAIN_SKILL+2,a.p)
 m.command(0,2,Vector2.RIGHT*10)
 check(a.p.x<0 and m.navigation.searches==0,"Poof still collides without automatic detours")
 for i in 40: m.direct_step(a,a.p+Vector2.RIGHT,.05,6.)
 check(m.navigation.searches==0,"Directional control never creates a route")

func groups():
 var m=Match.new()
 var group=[]
 barrier(m)
 for j in 12: group.append(m.spawn("soldier",0,Vector2(-9-j/4,(j%4-1.5)*1.1)))
 var goal=Vector2(10,0)
 for i in 260:
  m.navigation.begin_turn()
  m.clock+=.05
  for unit in group: m.walk(unit,goal,.05,4.)
 var arrived=0
 for unit in group:
  if unit.p.distance_to(goal)<2.: arrived+=1
 check(arrived==group.size(),"Entire infantry group clears the wall")
 check(m.navigation.grids.size()==1 and m.navigation.searches<=24,"Infantry share one clearance grid")
 var engine=m.spawn("siege",0,Vector2(-10,0))
 check(travel(m,engine,Vector2(12,4),180) and m.navigation.grids.size()==2,"Large units route with wider clearance")
 var worker=m.spawn("villager",0,Vector2(-10,0))
 var mine=m.spawn("gold",2,Vector2(10,-4))
 worker.job=mine.id
 worker.manual=true
 for i in 250:
  m.clock+=.05
  m.Vale.work(m,worker,.05,4.)
  if mine.stock<mine.capacity: break
 check(mine.stock<mine.capacity,"Villager can reach and gather a solid destination behind a wall")

func budget():
 var m=Match.new()
 barrier(m)
 var units=[]
 for i in m.navigation.SEARCH_BUDGET+2:
  units.append(m.spawn("soldier",0,Vector2(-10,i*.5)))
 m.indexing=true
 for b in m.u.values(): m.index_unit(b)
 var goal=Vector2(10,0)
 m.navigation.begin_turn()
 for unit in units: m.navigation.plan(m,unit,goal)
 check(m.navigation.routes.size()==m.navigation.SEARCH_BUDGET,"Simultaneous requests respect the tick budget")
 m.navigation.begin_turn()
 for unit in units:
  if not m.navigation.routes.has(unit.id): m.navigation.plan(m,unit,goal)
 check(m.navigation.routes.size()==units.size(),"Deferred units can plan on the next tick")
 m.spawn("wall",1,Vector2(5,0))
 check(m.navigation.routes.is_empty() and m.navigation.grids.is_empty(),"A new obstacle invalidates cached routes")
 m.reset_index()

func workers():
 for team in 2:
  var m=Match.new()
  var worker=m.spawn("villager",team,m.Fort.point(team,80))
  check(travel(m,worker,m.Fort.point(team,68),120),"Villager can leave through the friendly gate")
  var side=1-2*team
  worker.p=m.Fort.point(team,86,-9.84*side)
  check(travel(m,worker,m.Fort.point(team,86,14*side),600),"Villager routes between opposite construction sites")
  worker.p=m.Fort.point(1-team,65)
  check(not travel(m,worker,m.Fort.point(1-team,81),120) and not m.Fort.inside(1-team,worker.p),"Villager cannot pass an enemy gate")

func enclosed_goal(nav):
 var grid=AStarGrid2D.new()
 grid.region=Rect2i(-12,-12,25,25)
 grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 grid.update()
 var goal=Vector2i.ZERO
 var start=Vector2i(10,0)
 for i in range(-2,3):
  for sign_dir in [-2,2]:
   grid.set_point_solid(Vector2i(i,sign_dir))
   grid.set_point_solid(Vector2i(sign_dir,i))
 check(nav.isolated_goal(grid,start,goal) and grid.get_id_path(start,goal).is_empty(),"Enclosed camp rejects outside routes")
 check(not nav.isolated_goal(grid,Vector2i.RIGHT,goal),"A unit inside the pocket can still move")
 grid.set_point_solid(Vector2i(2,2),false)
 check(nav.isolated_goal(grid,start,goal),"Diagonal gap cannot cut wall corners")
 grid.set_point_solid(Vector2i(2,0),false)
 check(not nav.isolated_goal(grid,start,goal) and grid.get_id_path(start,goal).size()>0,"An open route through a breach reaches A*")

func occupied_waypoint():
 # The mountain guard stands on the grid waypoint next to the mine.
 for team in 2:
  var m=Match.new()
  var start=[Vector2(-22.61229,30.987),Vector2(22.00132,-34.79029)][team]
  var goal=Vector2(-23,-14)*(1-2*team)
  var worker=m.spawn("villager",team,start)
  m.indexing=true
  for b in m.u.values():
   if b.id!=worker.id: m.index_unit(b)
  for step in 400:
   m.clock+=.05
   m.navigation.begin_turn()
   m.walk(worker,goal,.05,4.)
   if worker.p.distance_to(goal)<m.Vale.GATHER_RANGE: break
  check(worker.p.distance_to(goal)<m.Vale.GATHER_RANGE and m.navigation.searches<4,"Pass an occupied mountain waypoint on team "+str(team))
  m.reset_index()

# Optional exhaustive walk with stationary camp guards and no combat.
# A detour can take a unit away from its goal for several minutes.
# Detect local stalls by displacement instead of straight-line distance.
func route_trial(m,worker,start,goal,speed):
 worker.p=start
 m.navigation.routes.clear()
 var anchor=start
 var last=0
 for step in 13000:
  m.clock+=.05
  m.navigation.begin_turn()
  m.walk(worker,goal,.05,speed)
  if worker.p.distance_to(goal)<m.Vale.GATHER_RANGE: return true
  if worker.p.distance_to(anchor)>3.:
   anchor=worker.p
   last=step
  if step-last>400: break
 return false

func site_matrix():
 var speeds=[4.,5.5,3.,4.5,6.,7.5,8.,10.]
 for trial in speeds.size():
  var team=trial%2
  var speed=speeds[trial]
  var m=Match.new()
  var worker=m.spawn("villager",team,m.Fort.point(team,67.))
  var sites=[]
  m.indexing=true
  for b in m.u.values():
   if b.id!=worker.id: m.index_unit(b)
   if b.k in m.SITES and b.rich: sites.append(b)
  var total=0
  var failed=0
  for origin in sites:
   var radius=origin.r+worker.r+.2
   var start=origin.p+Vector2.from_angle(float(origin.id))*radius
   if m.overlaps_solid(worker,start) or not m.Vale.Isles.walkable(start): start=origin.p+Vector2.DOWN*radius
   for dest in sites:
    if dest.id==origin.id: continue
    total+=1
    if route_trial(m,worker,start,dest.p,speed): continue
    failed+=1
    print("Stalled from ",origin.id," at ",start," toward ",dest.id," at ",dest.p," reached ",worker.p)
  m.reset_index()
  check(total>0 and failed==0,"Team %d at %.1f m/s, %d of %d routes failed"%[team,speed,failed,total])

func _initialize():
 if "matrix" in OS.get_cmdline_user_args(): site_matrix()
 occupied_waypoint()
 var m=Match.new()
 enclosed_goal(m.navigation)
 var masks=m.Vale.Isles.masks
 check(masks.has(Vector2(m.navigation.CELL,0)) and masks.has(Vector2(m.navy.CELL,1)),"Land and sea masks are ready before the first tick")
 check(m.navigation.grids.is_empty() and not m.navy.sea,"Loading masks does not allocate full route grids")
 workers()
 budget()
 detours()
 changes()
 groups()
 quit(failures)
