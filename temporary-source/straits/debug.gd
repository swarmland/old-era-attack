extends SceneTree
const M=preload("res://match.gd")
const A=preload("res://archipelago.gd")
const C=preload("res://commands.gd")
var failed=false

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failed=true
  push_error(label)

func _initialize():
 var m=M.new()
 check(A.dry_cells>=240720 and A.dry_cells<243128 and A.polygons.size()==6,"Tenfold land area within one percent")
 check(A.region(m.Dragon.DEN)==0 and A.region(Vector2(-462,-306))==5,"Continental dragon and northwest island")
 for p in [Vector2(-218,53),Vector2(-25,-81),Vector2(-108,-88),Vector2(120,-104)]:
  check(not A.walkable(p),"Removed span is open sea at "+str(p))
 var links=[[],[],[],[],[],[]]
 for s in A.SPANS:
  var p=Vector2(s[2],s[3])
  var q=Vector2(s[4],s[5])
  check(m.Vale.speed(p)==1.12 and m.Vale.speed(q)==1.12,"Both abutments connect to fast trails")
  links[s[0]].append(s[1])
  var valid=A.region(p)==s[0] and A.region(q)==s[1]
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
 var path=grid.get_id_path(start,target)
 for i in range(0,path.size(),maxi(1,path.size()/55)):
  var v=Vector2(path[i])*nav.CELL
  print(v," ",A.region(v)," ",A.bridge(v))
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
 m.command(king,C.BOARD,p)
 check(wet and m.u.has(troop.id) and A.region(troop.p)==5 and ship.aboard==0,"Sea-only voyage and landing on Eldergold")
