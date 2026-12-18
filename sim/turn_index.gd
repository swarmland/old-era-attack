extends RefCounted
const Roster=preload("res://sim/roster.gd")
const SITES = ["gold","tree","mountain","water"]
const BASES = ["rampart","palace","tower","armory","stable","academy","farm","settlement","foundation"]
var u = {}
# The turn index is private to the simulation. Keep spawn order throughout:
# each contact moves the point used for the next test and target ties go to
# the first candidate. Health always comes from the live dictionaries.
var indexing=false
var retained=false
var teams:Array[int]=[]
var kinds:Array[String]=[]
var ids:Array[int]=[]
var obstacles=[]
# Static blockers cannot change cells during a turn. Build on first query,
# then include new foundations and walls created later in the same turn.
const BLOCK_CELL=20.
var blocker_cells={}
var indexed_blockers=0
var bodies=[]
var hero_contacts=[]
# Compact broad phase. Keep exact radii and positions in spawn order so each
# collision can adjust the point tested against the next body.
var positions:Array[Vector2]=[]
var radii:Array[float]=[]
var body_index={}
# A moving point reads just one bucket. Pad each body by the largest
# ordinary walker. Larger movers use the exact full scan below.
const CELL=5.
const WALKER=.95
var contacts={}
var enemy_indices:Array[Array]=[[],[],[]]
var sectors={}
const SECTOR=32.

func _register_contact(i:int,p:Vector2,r:float,move=false):
 var reach=Vector2.ONE*(r+WALKER+.001)
 var low=Vector2i(((p-reach)/CELL).floor())
 var high=Vector2i(((p+reach)/CELL).floor())
 for y in range(low.y,high.y+1):
  for x in range(low.x,high.x+1):
   var key=Vector2i(x,y)
   var bucket=contacts.get(key)
   if bucket==null:
    contacts[key]=[i]
   elif move: bucket.insert(bucket.bsearch(i),i)
   else: bucket.append(i)

func _relocate(i:int,p:Vector2):
 var old=positions[i]
 var reach=Vector2.ONE*(radii[i]+WALKER+.001)
 var low=Vector2i(((old-reach)/CELL).floor())
 var high=Vector2i(((old+reach)/CELL).floor())
 if low!=Vector2i(((p-reach)/CELL).floor()) or high!=Vector2i(((p+reach)/CELL).floor()):
  for y in range(low.y,high.y+1):
   for x in range(low.x,high.x+1):
    contacts[Vector2i(x,y)].erase(i)
  _register_contact(i,p,radii[i],true)
 var prev=Vector2i((old/SECTOR).floor())
 var next=Vector2i((p/SECTOR).floor())
 if prev!=next and bodies[i].k not in SITES:
  sectors[prev].erase(i)
  if not sectors.has(next): sectors[next]=[]
  sectors[next].append(i)
 positions[i]=p

var max_radius:float=0.
var palaces=[null,null]

# Most turns only change positions. Reconcile external moves (recalls,
# commands, etc.) and rebuild only after a structural change. Opening an
# index manually still starts from an empty set, as used by route tests.
func begin_index(turns):
 if retained and _sync_positions(turns):
  retained=false
  indexing=true
  return
 reset_index()
 indexing=true
 for unit in turns: index_unit(unit)

func _sync_positions(turns):
 var i=0
 for unit in turns:
  if unit.k=="water": continue
  if i>=bodies.size() or not is_same(bodies[i],unit): return false
  if ids[i]!=unit.id or teams[i]!=unit.t or kinds[i]!=unit.k or radii[i]!=unit.r: return false
  if positions[i]!=unit.p:
   _relocate(i,unit.p)
   blocker_cells.clear()
   indexed_blockers=0
  i+=1
 return i==bodies.size()

func index_unit(b):
 if retained:
  reset_index()
  indexing=true
 if b.k=="water": return
 var index=bodies.size()
 body_index[b.id]=index
 _register_contact(index,b.p,b.r)
 ids.append(b.id)
 teams.append(b.t)
 kinds.append(b.k)
 positions.append(b.p)
 radii.append(b.r)
 max_radius=maxf(max_radius,b.r)
 bodies.append(b)
 if b.id<Roster.SIZE or b.k=="siege": hero_contacts.append(b)
 if b.k in BASES or b.k in ["wall","tree","mountain","gold"]: obstacles.append(b)
 if b.k=="palace": palaces[b.t]=b
 if b.k in SITES: return
 var key=Vector2i((b.p/SECTOR).floor())
 if not sectors.has(key): sectors[key]=[]
 sectors[key].append(index)
 for team in 3:
  if team!=b.t:
   enemy_indices[team].append(index)

func opponents_of(team:int,origin:Vector2=Vector2.ZERO,reach:float=INF) -> Array:
 if not indexing: return u.values().filter(func(b):return b.t!=team and b.k not in SITES)
 var result=[]
 var limit=reach*reach
 if reach>SECTOR or enemy_indices[team].size()<60:
  for i:int in enemy_indices[team]:
   if origin.distance_squared_to(positions[i])<=limit: result.append(bodies[i])
  return result
 var low=Vector2i(((origin-Vector2.ONE*reach)/SECTOR).floor())
 var high=Vector2i(((origin+Vector2.ONE*reach)/SECTOR).floor())
 var hits=[]
 for y in range(low.y,high.y+1):
  for x in range(low.x,high.x+1):
   var bucket=sectors.get(Vector2i(x,y))
   if not bucket: continue
   for i:int in bucket:
    if origin.distance_squared_to(positions[i])<=limit and teams[i]!=team: hits.append(i)
 hits.sort()
 for i in hits: result.append(bodies[i])
 return result

func reset_index():
 indexing=false
 for group in enemy_indices: group.clear()
 body_index.clear()
 contacts.clear()
 sectors.clear()
 retained=false
 ids.clear()
 teams.clear()
 kinds.clear()
 positions.clear()
 radii.clear()
 max_radius=0.
 bodies.clear()
 hero_contacts.clear()
 obstacles.clear()
 blocker_cells.clear()
 indexed_blockers=0
 palaces.fill(null)

func blockers_in(start:Vector2,end:Vector2,padding:float):
 if not indexing: return u.values()
 while indexed_blockers<obstacles.size():
  var body=obstacles[indexed_blockers]
  var cell=Vector2i((body.p/BLOCK_CELL).floor())
  if not blocker_cells.has(cell): blocker_cells[cell]=[]
  blocker_cells[cell].append(body)
  indexed_blockers+=1
 var margin=Vector2.ONE*(max_radius+padding+.001)
 var lo=Vector2i(((start.min(end)-margin)/BLOCK_CELL).floor())
 var hi=Vector2i(((start.max(end)+margin)/BLOCK_CELL).floor())
 var nearby=[]
 for y in range(lo.y,hi.y+1):
  for x in range(lo.x,hi.x+1):
   var group=blocker_cells.get(Vector2i(x,y))
   if group: nearby.append_array(group)
 return nearby
