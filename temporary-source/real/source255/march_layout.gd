extends RefCounted

# Build ranks in the direction of travel once per group order. Distance
# along the path chooses the row. Lateral order keeps neighbours in lane.
static func plan(sim,members,goal):
 var slots={}
 var count=members.size()
 if count<2: return slots
 var centre=Vector2.ZERO
 var depth=1.92
 var width=1.83
 var troops=members.duplicate()
 troops.sort_custom(func(a,b): return a.id<b.id)
 for b in troops:
  centre+=b.p
  if b.k in ["scout","cavalry","siege"]:
   depth=3.04
   width=2.06
 var forward=(centre/count).direction_to(goal)
 if forward.is_zero_approx(): forward=Vector2.RIGHT if troops[0].t==0 else Vector2.LEFT
 var columns=mini(count,ceili(sqrt(count*1.6)))
 # Face along the deck, including on diagonal crossings. Leave the
 # outermost shoulders inside the railings even with a full army.
 var isles=sim.Vale.Isles
 var deck=isles.bridge(goal)
 if deck:
  for span in isles.SPANS:
   var start=Vector2(span[2],span[3])
   var end=Vector2(span[4],span[5])
   var centreline=Geometry2D.get_closest_point_to_segment(goal,start,end)
   if goal.distance_to(centreline)>isles.HALF_DECK: continue
   var along=start.direction_to(end)
   forward=along if forward.dot(along)>=0. else -along
   columns=mini(columns,4)
   goal=centreline
   break
 var across=forward.orthogonal()
 var rows=ceili(float(count)/columns)
 var step_x=across*width
 var step_y=-forward*depth
 var heroes=[]
 for id in sim.Roster.members(troops[0].t):
  var ally=sim.u[id]
  if ally.hp>0 and ally.p.distance_to(goal)<(columns*width+rows*depth)*.5+5.:
   heroes.append(ally.p)
 # Nudge an open flank clear before breaking a file around an ally.
 if not deck:
  var edge=(columns-1)*width*.5
  for hero in heroes:
   var side=(hero-goal).dot(across)
   if absf(side)<edge or absf(side)>edge+2.8: continue
   if absf((hero-goal).dot(forward))>(rows-1)*depth*.5+2.5: continue
   goal-=across*signf(side)*minf(width,edge+2.8-absf(side))
   break
 var reserved={}
 var displaced=[]
 troops.sort_custom(func(a,b):
  var x=a.p.dot(forward)
  var y=b.p.dot(forward)
  return x>y if x!=y else a.id<b.id)
 for row in rows:
  var line=troops.slice(row*columns,mini(count,(row+1)*columns))
  line.sort_custom(func(a,b):
   var x=a.p.dot(across)
   var y=b.p.dot(across)
   return x<y if x!=y else a.id<b.id)
  for i in line.size():
   var cell=Vector2(i-(line.size()-1)*.5,row-(rows-1)*.5)
   var point=goal+step_x*cell.x+step_y*cell.y
   if available(sim,point,heroes):
    slots[line[i].id]=point
    reserved[cell]=true
   else: displaced.append([line[i].id,cell])
 if displaced:
  fill_bank(sim,slots,displaced,goal,step_x,step_y,reserved,heroes)
 elif not deck and count>=4:
  # Alternate the depth of adjacent files to leave a sightline between
  # riders. Carry the same displacement through each file to keep its
  # longitudinal clearance. Keep a straight formation near shore.
  var staggered={}
  var amplitude=.46 if depth>2. else .28
  for id in slots:
   var point=slots[id]
   var file=(point-goal).dot(across)/width
   var index=roundi(file+(columns-1)*.5)
   var shift=amplitude*(1. if index%2==0 else -1.)
   if columns%2==1: shift-=amplitude/columns
   var q=point+forward*shift
   # Give mounted pairs a wider field on the flanks. Spread outward
   # from the centre, so the inside files retain their clearance.
   if depth>2. and rows>=2:
    var row=(point-goal).dot(forward)/depth
    var flank=absf(file)*2./(columns-1)
    var spread=signf(row)*flank*(.79+.22*sin(id*1.77))
    q+=forward*spread+across*file*.24
   if not available(sim,q,heroes): return slots
   staggered[id]=q
  return staggered
 return slots

# Only allied positions may affect orders through fog of war.
static func available(sim,point,heroes):
 for hero in heroes:
  if point.distance_squared_to(hero)<4.: return false
 return sim.clamp_map(point)==point and sim.Vale.Isles.walkable(point)

# Scan expanding squares once for the entire group. Keep the same grid
# as the valid ranks and allow half-cell offsets on a short final row.
static func fill_bank(sim,slots,displaced,goal,step_x,step_y,reserved,heroes):
 var origin=displaced[0][1].posmod(1.)
 var index=0
 for radius in 17:
  for y in range(-radius,radius+1):
   var stride=1 if absi(y)==radius else 2*radius
   for x in range(-radius,radius+1,stride):
    var cell=origin+Vector2(x,y)
    if reserved.has(cell) or reserved.has(cell+Vector2(.5,0)) or reserved.has(cell-Vector2(.5,0)): continue
    var at=goal+step_x*cell.x+step_y*cell.y
    if not available(sim,at,heroes): continue
    slots[displaced[index][0]]=at
    index+=1
    if index==displaced.size(): return
 # Preserve an accepted order if the terrain genuinely has no more room.
 for i in range(index,displaced.size()): slots[displaced[i][0]]=goal
