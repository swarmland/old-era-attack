extends SceneTree
const Landscape=preload("res://render/landscape.gd")
const M=preload("res://sim/match.gd")
const A=preload("res://sim/archipelago.gd")
const C=preload("res://sim/commands.gd")
var failed=false

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failed=true
  push_error(label)

func surface_bounds():
 var land=Landscape.land_mesh()
 for mesh in [land,Landscape.sheet(A.EXTENT),Landscape.sheet(A.EXTENT+Vector2.ONE*720.)]:
  var faces=mesh.get_faces()
  var longest=0.
  var area=0.
  for i in range(0,faces.size(),3):
   var a=faces[i]
   var b=faces[i+1]
   var c=faces[i+2]
   longest=maxf(longest,maxf(a.distance_to(b),maxf(b.distance_to(c),c.distance_to(a))))
   if a.y==0 and b.y==0 and c.y==0: area+=absf((b-a).cross(c-a).y)*.5
  check(longest<=Landscape.MAX_EDGE,"Camera clipping spans at most 24 m per edge")
  if mesh==land:
   var expected=0.
   for poly in A.polygons:
    for i in poly.size(): expected+=poly[i-1].cross(poly[i])*.5
   check(absf(area-absf(expected))<.01,"Subdivided islands preserve the exact playable area")
  else:
   check(absf(area-mesh.size.x*mesh.size.y)<1.,"Continuous coverage across the sheet")

func fleet_destinations():
 var m=M.new()
 m.crowns[0].fort.age=2
 m.crowns[0].fort.naval=true
 m.banks[0]=[1500,1500,1500,1500]
 for i in m.navy.LIMIT: m.command(3,C.TRANSPORT,Vector2.ZERO)
 var ships=m.navy.fleet(m,0)
 check(ships.size()==6,"Six transports available for course checks")
 var orders=[Vector2(-500,-390),Vector2(-462,-306)]
 for x in [-1,1]:
  for y in [-1,1]: orders.append(A.LIMIT*Vector2(x,y))
 for target in orders:
  m.command(3,C.SAIL,target)
  var anchors=[]
  var lead=Vector2(m.navy.destination(target))*m.navy.CELL
  var valid=true
  for ship in ships:
   if not m.navy.routes.has(ship.id) or ship.goal.distance_to(lead)>32. or A.region(ship.goal)>=0: valid=false
   for anchor in anchors:
    if anchor.distance_squared_to(ship.goal)<42.: valid=false
   anchors.append(ship.goal)
  check(valid,"Separate berths near the selected fleet destination "+str(target))

func _initialize():
 fleet_destinations()
 var m=M.new()
 surface_bounds()
 check(abs(A.dry_cells-291034)<2911 and A.polygons.size()==6,"Six landmasses retain the expanded headlands within one percent")
 check(A.region(m.Dragon.DEN)==0 and A.region(Vector2(-462,-306))==5,"Continental dragon and northwest island")
 for p in [Vector2(-218,53),Vector2(-25,-81),Vector2(-108,-138),Vector2(120,-178)]:
  check(not A.walkable(p),"Open channel at "+str(p))
 for track in m.Vale.Roads.TRACKS:
  var dry=true
  for i in range(2,track.size(),2):
   var start=Vector2(track[i-2],track[i-1])
   var end=Vector2(track[i],track[i+1])
   for j in 101:
    if A.region(start.lerp(end,j*.01))<0: dry=false
  check(dry,"Trail stays on land from "+str(Vector2(track[0],track[1])))
 m.navy.chart()
 for i in A.polygons.size():
  var polygon=A.polygons[i]
  check(Geometry2D.triangulate_polygon(polygon).size()==3*(polygon.size()-2),"Renderable coastline for "+A.NAMES[i])
  for j in i:
   var gap=INF
   for pair in [[i,j],[j,i]]:
    var shore=A.polygons[pair[1]]
    for p in A.polygons[pair[0]]:
     for k in shore.size():
      gap=minf(gap,p.distance_to(Geometry2D.get_closest_point_to_segment(p,shore[k-1],shore[k])))
   var linked=A.SPANS.any(func(span): return i in [span[0],span[1]] and j in [span[0],span[1]])
   check(gap>=(50. if linked else 90.),"%s to %s has %.1f m of open water"%[A.NAMES[i],A.NAMES[j],gap])
 var links=[[],[],[],[],[],[]]
 for s in A.SPANS:
  var p=Vector2(s[2],s[3])
  var q=Vector2(s[4],s[5])
  check(m.Vale.speed(p)==1.12 and m.Vale.speed(q)==1.12,"Both abutments connect to fast trails")
  check(p.distance_to(q)>=60. and p.distance_to(q)<=80.,"Short defended crossing %d m"%roundi(p.distance_to(q)))
  var channel=true
  for step in range(-4,5):
   var point=p.lerp(q,.5)+p.direction_to(q).orthogonal()*step*m.navy.CELL
   var cell=Vector2i((point/m.navy.CELL).round())
   if m.navy.sea.is_point_solid(cell): channel=false
  check(channel,"Ships can sail across the centreline under each deck")
  links[s[0]].append(s[1])
  var valid=A.region(p)==s[0] and A.region(q)==s[1]
  for side in [-1,1]:
   var edge=p.direction_to(q).orthogonal()*side
   valid=valid and A.region(p+edge*5.9)==s[0] and A.region(q+edge*A.HALF_DECK)==s[1]
  for j in 201: valid=valid and A.walkable(p.lerp(q,j/200.))
  var n=0
  for b in m.u.values():
   if s[0]<=2:
    if b.t==s[0]-1 and b.k=="tower" and b.p.distance_to(p)<7.: n+=1
   elif b.k=="guard" and b.t==2 and b.p.distance_to(p)<4.: n+=1
  check(valid and n>=2,"Guarded continuous crossing %d to %d"%[s[0],s[1]])
 check(links==[[],[0,3],[0,4],[0],[0],[0]],"Each capital and each independent mainland route")
 for t in 2:
  mainland_detour(m,t)
  voyage(t)
  invasion(t)
 quit(int(failed))

func mainland_detour(m,t):
 var nav=m.navigation
 var grid=nav.terrain_grid(m,.6,0)
 var start=nav.cell(m.Fort.point(t,m.Fort.MUSTER))
 var target=nav.cell(Vector2(115,-315) if t==0 else Vector2(-426,-44))
 check(not grid.get_id_path(start,target).is_empty(),"Opposite resource island remains reachable for "+A.NAMES[t+1])
 # Isolate both capitals and their adjacent islands from the mainland.
 # Any remaining path would bypass the continent.
 for span in A.SPANS:
  if span[1]!=A.MAIN: continue
  var midpoint=Vector2(span[2],span[3]).lerp(Vector2(span[4],span[5]),.5)
  grid.fill_solid_region(Rect2i(nav.cell(midpoint)-Vector2i(6,6),Vector2i(13,13)),true)
 check(grid.get_id_path(start,target).is_empty(),"No direct land route from "+A.NAMES[t+1]+" to "+A.NAMES[4-t])

func voyage(t):
 var m=M.new()
 var king=m.Roster.king(t)
 var f=m.crowns[t].fort
 var p=m.Fort.point(t,86.,14.)
 m.spawn("academy",t,p)
 m.banks[t]=[999,999,999,999]
 f.age=1
 m.command(king,C.SHIPBUILDING,p)
 check(not f.has("naval") and m.banks[t][0]==999,"Level two cannot research shipbuilding")
 f.age=2
 m.command(king-1,C.SHIPBUILDING,p)
 check(not f.has("naval") and not C.allowed(0,C.SAIL),"Only the King can give naval orders")
 m.command(king,C.SHIPBUILDING,p)
 m.command(king,C.SHIPBUILDING,p)
 m.command(king,C.TRANSPORT,p)
 m.command(king,C.WARSHIP,p)
 check(m.banks[t]==[729,629,999,999],"Research and two hulls charged once")
 var fleet=m.navy.fleet(m,t)
 var ship=fleet[0]
 var war=fleet[1]
 check(A.region(ship.p)<0 and ship.p.distance_to(war.p)>5.,"Launch at separate sea berths")
 var troop=m.spawn("archer",t,ship.p+Vector2.LEFT*7*(1-2*t))
 check(A.region(troop.p)==t+1,"Embark troops on home soil")
 # Board a unit while it is still approaching its original rally point.
 m.RTS.assign(m,m.u[king],troop,m.RTS.MARCH,troop.p+Vector2.UP*4.,-1)
 var count=m.Pop.census(m,t)
 m.command(king,C.BOARD,p)
 check(ship.aboard>=1 and not m.u.has(troop.id) and m.Pop.census(m,t)==count,"Boarding preserves census and removes targets")
 var enemy=m.spawn("transport",1-t,war.p+Vector2.RIGHT*6)
 m.navy.tick(m,war,.05)
 check(enemy.hp<enemy.cap,"Warship targets enemy vessel")
 m.command(king,C.SAIL,Vector2(-462,-306))
 check(ship.goal.distance_to(war.goal)>6.,"Fleet splits along the landing shore")
 var wet=true
 for step in 3200:
  m.navy.tick(m,ship,.05)
  if A.region(ship.p)>=0: wet=false
  if not m.navy.routes.has(ship.id): break
 # Place an empty transport in reach of the same beach.
 var spare=m.spawn("transport",t,m.navy.harbor(ship.p,[ship.p]))
 spare.aboard=0
 m.command(king,C.BOARD,p)
 check(spare.aboard==0,"A second transport cannot reboard troops in the same order")
 check(wet and m.u.has(troop.id) and A.region(troop.p)==5 and ship.aboard==0,"Sea-only voyage and landing on Eldergold")
 check(troop.directive.verb==m.RTS.HOLD and troop.directive.p==troop.p,"Landed troops discard the march to their original dock")

func invasion(t):
 var m=M.new()
 var king=m.Roster.king(t)
 var f=m.crowns[t].fort
 f.age=2
 f.naval=true
 m.banks[t]=[999,999,999,999]
 m.command(king,C.TRANSPORT,Vector2.ZERO)
 var ship=m.navy.fleet(m,t)[0]
 var dock=ship.p+Vector2.LEFT*7*(1-2*t)
 var archer=m.spawn("archer",t,dock)
 var engine=m.spawn("siege",t,dock)
 var count=m.Pop.census(m,t)
 m.command(king,C.BOARD,dock)
 check(ship.heavy and ship.aboard==1 and m.navy.occupied_seats(ship)==6 and not m.u.has(engine.id),"Trained siege takes the whole deck")
 check(m.u.has(archer.id) and m.Pop.census(m,t)==count,"Archer stays ashore and crew counts once")
 var target=m.Fort.point(1-t,88.,-41.*(1-2*t))
 m.command(king,C.SAIL,target)
 var wet=true
 var elapsed=0.
 while m.navy.routes.has(ship.id) and elapsed<180.:
  m.navy.tick(m,ship,.05)
  elapsed+=.05
  if A.region(ship.p)>=0: wet=false
 check(wet and elapsed>0 and elapsed<180.,"Sea route to %s flank in %.1f s"%[A.NAMES[2-t],elapsed])
 m.command(king,C.BOARD,target)
 check(m.u.has(engine.id) and not ship.heavy and ship.aboard==0 and A.region(engine.p)==2-t,"Landing on hostile coast")
 var clear=true
 for b in m.u.values():
  if b.k=="tower" and b.t==1-t and b.p.distance_to(engine.p)<m.STATS.tower[2]+b.r+engine.r: clear=false
 check(clear and not m.Fort.inside(1-t,engine.p),"Landing bypasses towers outside the castle")
 var keep=m.u[m.crowns[1-t].fort.keep]
 check(not m.Fort.permitted(m,engine,keep),"Naval landing preserves development requirements")
 f.ready=true
 check(m.Fort.permitted(m,engine,keep),"Developed kingdoms can siege from a beachhead")
 # Run the landed engine in isolation so the test measures the approach
 # and the castle's gate absorption, independent of defender AI.
 m.humans[king]=true
 m.give_order(t,2,keep.p,false)
 m.indexing=true
 for b in m.u.values(): m.index_unit(b)
 for step in 900:
  m.clock+=.05
  m.navigation.begin_turn()
  m.tick_unit(engine,.05)
  m.positions[m.body_index[engine.id]]=engine.p
  if keep.hp<keep.cap: break
 check(keep.hp<keep.cap and m.u[m.crowns[1-t].fort.gate].hp<950.,"Landed siege reaches the keep and gate protection still applies")
