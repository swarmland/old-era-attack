extends RefCounted
const Isles=preload("res://archipelago.gd")

# Match-local only. Most steps never need a search. Static geometry is shared
# across movers with the same clearance and gate permissions.
const Roster=preload("res://roster.gd")
const Fort=preload("res://stronghold.gd")
const SEARCH_BUDGET=6
const CELL=1.5
const PAD=.09
var grids={}
var routes={}
var remaining=SEARCH_BUDGET
var searches=0

func invalidate():
 grids.clear()
 routes.clear()

func begin_turn():
 remaining=SEARCH_BUDGET

func access(sim,a):
 var mask=0
 for team in 2:
  if Fort.can_enter(sim,a,team): mask|=1<<team
 return mask

func cell(p):
 return Vector2i((p/CELL).round())

func terrain_grid(sim,radius,mask):
 var start_us=Time.get_ticks_usec()
 var _result=prof_terrain_grid(sim,radius,mask)
 perf["terrain_grid"]=perf.get("terrain_grid",0)+(Time.get_ticks_usec()-start_us)
 return _result

func prof_terrain_grid(sim,radius,mask):
 var grid=AStarGrid2D.new()
 grid.region=Isles.grid_bounds(CELL)
 grid.cell_size=Vector2.ONE*CELL
 grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
 grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
 grid.update()
 grid.jumping_enabled=true
 Isles.block_water(grid,CELL)
 # The two north spurs and castle curtains aren't unit colliders.
 for x in range(-30,31):
  for y in range(-55,-31):
   var p=Vector2(x,y)*CELL
   if sim.clamp_map(p)!=p: grid.set_point_solid(Vector2i(x,y))
 var edge=radius+.44
 for team in 2:
  var open=mask & (1<<team)
  for x in range(floori((Fort.FRONT-edge)/CELL),ceili((Fort.REAR+edge)/CELL)+1):
   for y in range(-ceili((Fort.WIDTH+edge)/CELL),ceili((Fort.WIDTH+edge)/CELL)+1):
    var p=Vector2(x,y)*CELL
    if open and p.x<Fort.REAR-edge:
     if absf(p.y)<Fort.DOOR-edge: continue
     if p.x>Fort.FRONT+edge and absf(p.y)<Fort.WIDTH-edge: continue
    grid.set_point_solid(Vector2i(x*(2*team-1),y)+cell(Isles.offset(team)))
 return grid

func make_grid(sim,radius,mask,uses_gate):
 var start_us=Time.get_ticks_usec()
 var _result=prof_make_grid(sim,radius,mask,uses_gate)
 perf["make_grid"]=perf.get("make_grid",0)+(Time.get_ticks_usec()-start_us)
 return _result

func prof_make_grid(sim,radius,mask,uses_gate):
 var grid=terrain_grid(sim,radius,mask)
 var limit=-grid.region.position
 for b in (sim.obstacles if sim.indexing else sim.u.values()):
  if not sim.solid(b): continue
  if b.has("gate") and uses_gate and (mask & (1<<b.t)): continue
  var reach=radius+b.r+PAD
  var low=cell(b.p-Vector2.ONE*reach).max(-limit)
  var high=cell(b.p+Vector2.ONE*reach).min(limit)
  for x in range(low.x,high.x+1):
   for y in range(low.y,high.y+1):
    if b.p.distance_squared_to(Vector2(x,y)*CELL)<reach*reach:
     grid.set_point_solid(Vector2i(x,y))
 return grid

# A worker's destination can be inside a mine, and a unit can already
# touch a wall. Snap each endpoint to open ground on the approach side.
func nearest(grid,p,other):
 var center=cell(p).clamp(grid.region.position,grid.region.end-Vector2i.ONE)
 if not grid.is_point_solid(center): return center
 # A grid cell just inside the curtain can be closer than the first
 # exterior cell. Never snap an exterior approach through the wall.
 var side=int(p.x>0)
 var near_keep=p.distance_squared_to(Fort.point(side,Fort.KEEP))<32.*32.
 var inside=near_keep and Fort.inside(side,p)
 var best=null
 var score=INF
 for x in range(center.x-7,center.x+8):
  for y in range(center.y-7,center.y+8):
   var at=Vector2i(x,y)
   if not grid.is_in_boundsv(at) or grid.is_point_solid(at): continue
   var q=Vector2(at)*CELL
   if near_keep and Fort.inside(side,q)!=inside: continue
   var cost=q.distance_squared_to(p)+.3*q.distance_to(other)
   if cost<score:
    score=cost
    best=at
 return best

# Visit every cell touched by a proposed shortcut, including both sides
# of exact diagonal crossings. Keep the same corner rule as the search.
func clear_line(grid,at,end):
 var delta=end-at
 var step=delta.sign()
 var span=delta.abs()
 var crossed=Vector2i.ZERO
 while at!=end:
  var x=(2*crossed.x+1)*span.y
  var y=(2*crossed.y+1)*span.x
  if x==y:
   if grid.is_point_solid(at+Vector2i(step.x,0)) or grid.is_point_solid(at+Vector2i(0,step.y)): return false
  if x<=y:
   at.x+=step.x
   crossed.x+=1
  if y<=x:
   at.y+=step.y
   crossed.y+=1
  if grid.is_point_solid(at): return false
 return true

func corners(grid,path):
 var points=PackedVector2Array()
 if path.is_empty(): return points
 var start=0
 points.append(Vector2(path[0])*CELL)
 while start<path.size()-1:
  var end=start+1
  while end+1<path.size():
   if path[end]-path[end-1]!=path[end+1]-path[end] and not clear_line(grid,path[start],path[end+1]): break
   end+=1
  while end>start+1 and not clear_line(grid,path[start],path[end]): end-=1
  points.append(Vector2(path[end])*CELL)
  start=end
 return points

# A blocked camp can leave the nearest free goal in a tiny enclosed pocket.
# Starting A* outside would exhaust the entire continent for each retry.
# With corner cutting disabled every legal diagonal also has a cardinal path.
# Only reject a fully explored component. Larger regions go to A* as usual.
func isolated_goal(grid,start,finish):
 if start==finish: return false
 var seen={finish:true}
 var queue:Array[Vector2i]=[finish]
 var index=0
 while index<queue.size():
  if queue.size()>=64: return false
  var point=queue[index]
  index+=1
  for offset in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   var neighbor=point+offset
   if neighbor==start: return false
   if neighbor in seen or not grid.is_in_boundsv(neighbor) or grid.is_point_solid(neighbor): continue
   seen[neighbor]=true
   queue.append(neighbor)
 return true

func plan(sim,a,goal):
 var start_us=Time.get_ticks_usec()
 var _result=prof_plan(sim,a,goal)
 perf["plan"]=perf.get("plan",0)+(Time.get_ticks_usec()-start_us)
 return _result

func prof_plan(sim,a,goal):
 if remaining<=0 and sim.indexing: return
 remaining-=1
 searches+=1
 var mask=access(sim,a)
 var uses_gate=a.id<Roster.SIZE or a.k=="villager"
 var large=a.r>.6
 var key=mask+(4 if uses_gate else 0)+(8 if large else 0)
 if not grids.has(key): grids[key]=make_grid(sim,.9 if large else .6,mask,uses_gate)
 var grid=grids[key]
 var target=goal
 for team in 2:
  if Fort.inside(team,target) and not (mask & (1<<team)):
   target=Fort.point(team,Fort.FRONT-3.)
 var start=nearest(grid,a.p,target)
 var finish=nearest(grid,target,a.p)
 var points=PackedVector2Array()
 if start!=null and finish!=null and (start!=finish or target!=goal):
  if not isolated_goal(grid,start,finish): points=corners(grid,grid.get_id_path(start,finish))
 routes[a.id]={goal=goal,points=points,next=0,hold=target!=goal,last=a.p,best=INF,mask=mask,until=sim.clock+.75}

func waypoint(sim,a,goal):
 var start_us=Time.get_ticks_usec()
 var _result=prof_waypoint(sim,a,goal)
 perf["waypoint"]=perf.get("waypoint",0)+(Time.get_ticks_usec()-start_us)
 return _result

func prof_waypoint(sim,a,goal):
 var route=routes.get(a.id)
 # Route a long march toward the right bridge from the start instead
 # of turning around at the shoreline. Local moves retain direct steering.
 if not route and remaining>0 and a.p.distance_squared_to(goal)>80.*80.:
  var origin=Isles.region(a.p)
  if origin>=0 and origin!=Isles.region(goal) and Isles.walkable(goal):
   plan(sim,a,goal)
   route=routes.get(a.id)
   # The snapped origin may be behind the mover by half a cell.
   if route and route.points.size()>1 and route.points[0].distance_squared_to(a.p)<=CELL*CELL*.5:
    route.next=1
 if not route: return goal
 if route.goal.distance_squared_to(goal)>1. or access(sim,a)!=route.mask or route.last.distance_squared_to(a.p)>4.:
  routes.erase(a.id)
  return goal
 if route.points.is_empty():
  if sim.clock>=route.until: routes.erase(a.id)
  return goal
 # Don't oscillate between the staging point and an inaccessible keep.
 # A breach, new order or geometry change releases the waiting unit.
 if route.hold and route.next==route.points.size(): return a.p
 route.last=a.p
 while route.next<route.points.size():
  var point=route.points[route.next]
  var gap=a.p.distance_to(point)
  if gap>.3:
   # Circling a corner counts as stalled even if the unit keeps moving.
   if gap<route.best-.18:
    route.best=gap
    route.until=sim.clock+.75
   elif sim.clock>=route.until:
    # Another moving body may occupy the exact corner. Try the next
    # segment before rebuilding the same path. Collision still applies.
    if gap<CELL and route.next+1<route.points.size():
     route.next+=1
     route.best=INF
     continue
    routes.erase(a.id)
    return goal
   return point
  route.next+=1
  route.best=INF
 if route.hold: return a.p
 routes.erase(a.id)
 return goal

static var perf={}
