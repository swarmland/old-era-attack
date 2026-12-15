extends SceneTree
const Match=preload("res://match.gd")
const Isles=preload("res://archipelago.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func _initialize():
 crossings()
 combat()
 arrivals()
 production()
 for t in 2: voyage(t)
 quit(failures)

func crossings():
 var m=Match.new()
 var a=m.u[2]
 a.p=Vector2(-434.27246,92.048)
 var target=Vector2(-436.5,91.5)
 for i in 100: m.walk(a,target,.05,5.6)
 check(a.p.is_equal_approx(target),"Westwatch Wizard clears the recorded stall")
 for span in Isles.SPANS:
  var start=Vector2(span[2],span[3])
  var end=Vector2(span[4],span[5])
  var along=start.direction_to(end)
  for side in [-1,1]:
   var normal=along.orthogonal()*side
   var edge=start+normal*(Isles.HALF_DECK-.01)
   a.p=edge+along*19.
   var clear=true
   for i in 100:
    m.walk(a,edge+along*51.,.05,5.6)
    if not Isles.bridge(a.p) or Isles.bridge(a.p+normal*.05): clear=false
   check(clear and a.p.distance_to(edge+along*47.)<.01,"Continuous deck edge %s to %s side %d"%[start,end,side])

func combat():
 var m=Match.new()
 var a=m.u[1]
 var b=m.u[5]
 a.p=Vector2(-8,0)
 b.p=Vector2(8,0)
 a.ammo[m.Gear.PISTOL]=1
 m.clock=15.
 var hp=b.hp
 m.tick_unit(a,.05)
 check(a.ammo[m.Gear.PISTOL]==0 and a.shot_at==m.clock and b.hp<hp,"Bot spends its last round through the normal hit path")
 a.wait=0.
 m.tick_unit(a,.05)
 check(a.loading>0. and a.ammo[m.Gear.PISTOL]==0,"Bot starts a reload when empty")
 for i in 60:
  m.clock+=.05
  m.tick_unit(a,.05)
 check(a.shot_at>15. and a.ammo[m.Gear.PISTOL]>0,"Bot finishes reloading and resumes play")
 var plan=Match.TurnPlan.new()
 plan.hunting=true
 check(m.select_target(a,m.STATS.shooter,plan,true,false)==null,"A dragon call breaks a lane duel")
 for id in [4,5,6]: m.u[id].p=Vector2(-24,0)
 for i in 20: m.tick(.05)
 for pair in [[4,5],[5,6],[4,6]]:
  a=m.u[pair[0]]
  b=m.u[pair[1]]
  check(a.p.distance_to(b.p)>=a.r+b.r,"Rally separation %s"%[pair])

func arrivals():
 var m=Match.new()
 var a=m.u[1]
 var cart=m.spawn("siege",1,a.home+Vector2(-.538,-.982))
 a.p=Vector2.ZERO
 a.recall=.01
 m.channel(a,.05)
 check(a.p.distance_to(cart.p)>a.r+m.body_clearance(cart) and a.p.distance_to(a.home)<4.,"Recall finds an unoccupied shrine slot")
 a.hp=0
 m.Rescue.revive(m,a)
 check(a.p.distance_to(cart.p)>a.r+m.body_clearance(cart) and a.p.distance_to(a.home)<4.,"Revival avoids occupied home")
 a.p=a.home
 m.index_unit(cart)
 m.separate_hero(a)
 check(a.p.distance_to(cart.p)>=a.r+m.body_clearance(cart),"Stationary Shooter clears an overlapping cart")

func production():
 var m=Match.new()
 m.crowns[1].race=m.Roster.Race.DWARF
 m.spawn("armory",1,m.Fort.point(1,82.,18.))
 for i in 6: m.spawn("villager",1,m.Fort.point(1,54.,i))
 for wave in [4,5,8]:
  m.banks[1]=[200,0,0,0]
  m.clock=wave*8.
  m.govern(1)
 check(m.has(1,"soldier") and m.has(1,"archer") and not m.fallback_archer[1],"Fallback alternates on successful eligible waves")

func voyage(t):
 var m=Match.new()
 var f=m.crowns[t].fort
 f.age=2
 f.ready=true
 m.clock=48.
 m.banks[t]=[999,999,999,999]
 for k in ["academy","armory"]: m.spawn(k,t,m.Fort.point(t,86.,14. if k=="academy" else -14.))
 for i in 6: m.spawn("villager",t,m.Fort.point(t,54.,i))
 m.govern(t)
 var trip=m.expeditions[t]
 check(trip.has("ship") and f.naval,"Steel bot pays for a transport in team %d"%t)
 if not trip.has("ship"): return
 var engine=m.u[trip.engine]
 var ship=m.u[trip.ship]
 for i in 4000:
  m.clock+=.05
  if m.u.has(engine.id): m.tick_unit(engine,.05)
  m.navy.tick(m,ship,.05)
  if i%160==159: m.Bots.advance_fleet(m,t)
  if m.expeditions[t].has("done"): break
 check(m.u.has(engine.id) and Isles.region(engine.p)==2-t and ship.aboard==0,"Bot completes a paid naval landing from team %d"%t)
