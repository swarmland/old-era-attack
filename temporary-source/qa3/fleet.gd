extends SceneTree
const M=preload("res://match.gd")
func _initialize():
 var m=M.new()
 var navy=m.navy
 navy.chart()
 var A=m.Vale.Isles
 var t=0
 var k=m.u[3]
 m.crowns[t].fort.age=2
 m.crowns[t].fort.naval=true
 m.crowns[t].town.food=100
 m.banks[t]=[1500,1500,1500,1500]
 for i in 6: m.command(3,m.Cmd.TRANSPORT,Vector2.ZERO)
 var ships=navy.fleet(m,0)
 var total=0
 var bad=0
 var overlaps=0
 var landings=0
 var dry=0
 for y in range(-390,395,50):
  for x in range(-550,555,50):
   var p=Vector2(x,y)
   m.command(3,m.Cmd.SAIL,p)
   var goals=[]
   var region=A.region(p)
   for ship in ships:
    var q=ship.goal
    if not navy.routes.has(ship.id): bad+=1
    if goals.any(func(r):return r.distance_to(q)<5.9):
     overlaps+=1
     if overlaps<4: print("Overlap ",p," ",q," ",goals)
    goals.append(q)
    total+=1
    if region>=0:
     var reachable=false
     for length in range(3,13):
      for j in 24:
       var landing=q+Vector2.from_angle(j*TAU/24.)*length
       if A.region(landing)==region and not A.bridge(landing): reachable=true
     landings+=1
     if not reachable:
      dry+=1
      if dry<5: print("No landing ",p," region ",region," ",q)
 print("total ",total," bad ",bad," overlaps ",overlaps," dry ",dry," of ",landings)
 quit()
