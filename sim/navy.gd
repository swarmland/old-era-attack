extends RefCounted
const Isles=preload("res://sim/archipelago.gd")
const Cmd=preload("res://sim/commands.gd")
const COST=[[120,160],[100,120],[50,90]]
const LIMIT=6
const BERTHS=6
const CELL=3
const BERTH_GAP_SQUARED=42.
const REACH=12.
var sea:AStarGrid2D
var coast=PackedVector2Array()
var routes={}
var passengers={}

func chart():
 if sea: return
 sea=AStarGrid2D.new()
 sea.region=Isles.grid_bounds(CELL)
 var bounds=-sea.region.position
 sea.cell_size=Vector2.ONE*CELL
 sea.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 sea.jumping_enabled=true
 sea.update()
 Isles.block_water(sea,CELL,true)
 for y in range(-bounds.y+1,bounds.y):
  for x in range(-bounds.x+1,bounds.x):
   var cell=Vector2i(x,y)
   if sea.is_point_solid(cell): continue
   for step in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.UP]:
    if sea.is_point_solid(cell+step):
     coast.append(Vector2(cell)*CELL)
     break

func harbor(p,occupied=[]):
 chart()
 var best=INF
 var anchor=Vector2.ZERO
 for q in coast:
  var d=q.distance_squared_to(p)
  if d<best and not Isles.bridge(q):
   if occupied.any(func(at):return at.distance_squared_to(q)<BERTH_GAP_SQUARED): continue
   best=d
   anchor=q
 return anchor

func fleet(sim,t):
 var ships=[]
 for b in sim.u.values():
  if b.t==t and b.hp>0 and b.k in ["warship","transport"]: ships.append(b)
 return ships

func restriction(sim,t,action,ships):
 var f=sim.crowns[t].fort
 if f.age<2: return "Requires Steel age"
 if action==Cmd.SHIPBUILDING:
  if f.get("naval",false): return "Shipbuilding learned"
  if not sim.has(t,"academy"): return "Build a university first"
 elif not f.get("naval",false): return "Research shipbuilding first"
 if action==Cmd.SAIL: return "Build a ship first" if ships.is_empty() else ""
 if action==Cmd.BOARD: return "" if ships.any(func(b):return b.k=="transport") else "Build a transport first"
 if action!=Cmd.SHIPBUILDING:
  if ships.size()>=LIMIT: return "Fleet limit reached"
  var error=sim.Production.recruitment_error(sim,t)
  if error!="": return error
 var cost=COST[action-Cmd.SHIPBUILDING]
 var bank=sim.banks[t]
 if bank[0]<cost[0] or bank[1]<cost[1]: return "Need %d gold and %d wood"%cost
 return ""

func order(sim,king,action,p):
 var t=king.t
 var f=sim.crowns[t].fort
 var ships=fleet(sim,t)
 if action in [Cmd.WARSHIP,Cmd.TRANSPORT]: sim.Pop.refresh_supply(sim,t)
 var reason=restriction(sim,t,action,ships)
 if reason!="": return sim.note(king,reason)
 if action==Cmd.SAIL:
  var anchors=[]
  for ship in ships:
   if sail(ship,p,anchors): anchors.append(ship.goal)
  return
 if action==Cmd.BOARD:
  var count=0
  # Load first so a single fleet order cannot reboard the landing party.
  var arriving=[]
  for ship in ships:
   if ship.k!="transport": continue
   if ship.get("aboard",0)>0: arriving.append(ship)
   else: count+=transfer(sim,ship)
  for ship in arriving: count+=transfer(sim,ship)
  return sim.note(king,"%d transferred   ·   Bring troops within 12 m of transports"%count)
 var cost=COST[action-Cmd.SHIPBUILDING]
 var bank=sim.banks[t]
 bank[0]-=cost[0]
 bank[1]-=cost[1]
 if action==Cmd.SHIPBUILDING:
  f.naval=true
  return sim.note(king,"Shipbuilding learned   ·   Fleet ready for orders")
 sim.crowns[t].town.food-=sim.Production.FOOD
 var dock=harbor(sim.Fort.point(t,49.,-12.*(1-2*t)),ships.map(func(b):return b.p))
 var ship=sim.spawn("warship" if action==Cmd.WARSHIP else "transport",t,dock)
 ship.aboard=0
 ship.heavy=false
 ship.face=.55 if t==0 else PI+.55
 sim.note(king,ship.k.capitalize()+" launched   ·   J to sail")
 return ship

func destination(p,anchors=[]):
 chart()
 var cell=Vector2i((p/CELL).round())
 if not sea.is_in_boundsv(cell) or sea.is_point_solid(cell):
  # Use one beach for the order. Offsetting the inland click can put
  # following ships on the opposite side of an island.
  return Vector2i(harbor(p if anchors.is_empty() else anchors[0],anchors)/CELL)
 if anchors.is_empty(): return cell
 # At map edges a formation offset can fall outside the grid. Choose
 # the closest free water around the flagship instead of a distant port.
 var preferred=p+Vector2.from_angle(anchors.size()*2.4)*sqrt(anchors.size())*6.
 var best=INF
 var chosen=cell
 for y in range(-7,8):
  for x in range(-7,8):
   var candidate=cell+Vector2i(x,y)
   if not sea.is_in_boundsv(candidate) or sea.is_point_solid(candidate): continue
   var q=Vector2(candidate)*CELL
   var cost=q.distance_squared_to(preferred)
   if cost>=best or anchors.any(func(at):return at.distance_squared_to(q)<BERTH_GAP_SQUARED): continue
   chosen=candidate
   best=cost
 return chosen if best<INF else Vector2i(harbor(p,anchors)/CELL)

func passage(ship,cell):
 chart()
 return sea.get_point_path(Vector2i((ship.p/CELL).round()),cell)

func sail(ship,p,anchors):
 var path=passage(ship,destination(p,anchors))
 if path.is_empty(): return false
 ship.goal=path[-1]
 routes[ship.id]={path=path,index=0}
 return true

func transfer(sim,ship):
 if not passengers.has(ship.id): passengers[ship.id]=[]
 var hold=passengers[ship.id]
 var before=hold.size()
 if before==0:
  # A player-trained engine needs the whole deck. Reserve it before
  # loading infantry so the embarkation order never depends on unit IDs.
  for b in sim.u.values():
   if b.t!=ship.t or b.hp<=0 or b.has("royal") or b.life>=0.: continue
   if ship.p.distance_squared_to(b.p)>REACH*REACH: continue
   if b.k=="siege":
    hold.assign([b])
    break
   if hold.size()<BERTHS and b.k in ["soldier","archer","scout","cavalry"]: hold.append(b)
  # Only embark villagers deliberately parked on the beach.
  for b in sim.u.values():
   if hold.size()>=BERTHS or (hold.size() and hold[0].k=="siege"): break
   if not sim.RTS.controls(b,ship.t) or b.k!="villager" or b.cargo>0: continue
   if b.get("directive",{}).get("verb",-1)==sim.RTS.HOLD and ship.p.distance_squared_to(b.p)<=REACH*REACH: hold.append(b)
  for b in hold:
   sim.navigation.routes.erase(b.id)
   sim.u.erase(b.id)
 else:
  for i in range(3,int(REACH)+1):
   for j in 24:
    if hold.is_empty(): break
    var p=ship.p+Vector2.from_angle(j*TAU/24.)*i
    if Isles.region(p)<0 or Isles.bridge(p) or not sim.open_space(p,1.): continue
    if sim.Fort.inside(0,p) or sim.Fort.inside(1,p): continue
    var b=hold.pop_back()
    b.p=p
    b.home=p
    b.goal=p
    b.target=-1
    # Replace personal orders to the old shore. Automatic troops keep their AI.
    if b.has("directive"): b.directive={verb=sim.RTS.HOLD,p=p,target=-1}
    sim.u[b.id]=b
 sync_manifest(ship,hold)
 return absi(before-ship.aboard)

# Population counts people. Fleet UI counts deck space.
static func sync_manifest(ship,hold):
 ship.aboard=hold.size()
 ship.heavy=not hold.is_empty() and hold[0].k=="siege"

static func occupied_seats(ship):
 return BERTHS if ship.get("heavy",false) else ship.aboard

func tick(sim,ship,dt):
 var route=routes.get(ship.id)
 if route:
  var p=route.path[route.index]
  var dir=ship.p.direction_to(p)
  if dir!=Vector2.ZERO: ship.face=atan2(dir.x,dir.y)
  ship.p=ship.p.move_toward(p,dt*sim.STATS[ship.k][1])
  if ship.p==p:
   route.index+=1
   if route.index==route.path.size(): routes.erase(ship.id)
 if ship.k!="warship" or ship.wait>0: return
 var stats=sim.STATS.warship
 var target=null
 var best=stats[2]
 for b in sim.opponents_of(ship.t,ship.p,best):
  if b.t!=1-ship.t or not sim.active(b) or not sim.Fort.permitted(sim,ship,b): continue
  var d=ship.p.distance_to(b.p)
  if d<best and sim.visible_to(b,ship.t):
   best=d
   target=b
 if target:
  ship.wait=stats[4]
  sim.fx(ship.p,target.p,Color("ffd483"))
  sim.hurt(ship,target,stats[3])
