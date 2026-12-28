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
 var across=forward.orthogonal()
 var columns=mini(count,ceili(sqrt(count*1.6)))
 var rows=ceili(float(count)/columns)
 var step_x=across*width
 var step_y=-forward*depth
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
   if sim.clamp_map(point)==point and sim.Vale.Isles.walkable(point):
    slots[line[i].id]=point
    reserved[cell]=true
   else: displaced.append([line[i].id,cell])
 # Fill free positions toward the bank before falling back to the click.
 # Test only public terrain, never units outside the player's sight.
 for item in displaced:
  slots[item[0]]=fallback(sim,goal,item[1],step_x,step_y,reserved)
 return slots

static func fallback(sim,goal,cell,step_x,step_y,reserved):
 for radius in range(1,13):
  for delta in [Vector2.DOWN,Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2(1,1),Vector2(-1,1),Vector2(1,-1),Vector2(-1,-1)]:
   var candidate=cell+delta*radius
   if reserved.has(candidate) or reserved.has(candidate+Vector2(.5,0)) or reserved.has(candidate-Vector2(.5,0)): continue
   var at=goal+candidate.x*step_x+candidate.y*step_y
   if sim.clamp_map(at)!=at or not sim.Vale.Isles.walkable(at): continue
   reserved[candidate]=true
   return at
 return goal
