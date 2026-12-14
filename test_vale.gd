extends SceneTree
const Match=preload("res://match.gd")
const Vale=preload("res://vale.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func routes():
 var m=Match.new()
 var sites=[]
 var workers=[]
 var totals=[0,0,0,0,0,0]
 var clear=true
 for b in m.u.values():
  if b.k=="villager": workers.append(b)
  if b.k not in m.SITES: continue
  sites.append(b)
  var region=Vale.Isles.region(b.p)
  if region<0 or Vale.Isles.bridge(b.p): clear=false
  totals[region]+=b.capacity
 for i in 4:
  check(m.u[i].home==-m.u[i+4].home,"Equal approach to paired camps for "+m.ROLES[i])
 check(workers[0].home==-workers[2].home and workers[1].home==-workers[3].home,"Starting carriers mirror in assignment order")
 check(clear and totals==Vale.BUDGET,"All sites on land off crossings with regional stock budgets")
 check(totals[0]*10==totals.reduce(func(a,b):return a+b)*7,"Continent supplies exactly 70 percent")
 var grid=m.navigation.make_grid(m,.6,1,false)
 # Compare the shortest navigable approach from each muster point.
 for mainland in [false,true]:
  var approaches=[INF,INF]
  for t in 2:
   var region=Vale.Isles.MAIN if mainland else (Vale.Isles.WEST if t==0 else Vale.Isles.NORTH)
   var origin=m.Fort.point(t,m.Fort.MUSTER)
   for site in sites:
    if site.k!="water" or not site.rich or Vale.Isles.region(site.p)!=region: continue
    var path=grid.get_id_path(m.navigation.nearest(grid,origin,site.p),m.navigation.nearest(grid,site.p,origin))
    if path.is_empty(): continue
    var length=0.
    for i in range(1,path.size()): length+=Vector2(path[i]-path[i-1]).length()*m.navigation.CELL
    approaches[t]=minf(approaches[t],length)
  var area="Mainland" if mainland else "Island"
  check(approaches.min()>0 and approaches.max()/approaches.min()<1.05,"%s spring approaches within 5 percent: %s"%[area,approaches])
 for worker in workers:
  var reachable=true
  var start=m.navigation.nearest(grid,worker.home,Vector2.ZERO)
  for site in sites:
   var end=m.navigation.nearest(grid,site.p,worker.home)
   if end==null or grid.get_id_path(start,end).is_empty(): reachable=false
  check(reachable,"Worker %d can route to every island and mainland deposit"%worker.id)
 check(Vale.speed(Vector2.ZERO)==1.,"Bridge keeps lane speed")
 for side in [-1,1]:
  check(Vale.speed(Vector2(0,15*side))==1.12,"Shrine trail crossing")
  check(Vale.speed(Vector2(Vale.river_x(8*side),8*side))==.62,"River slows wading")
  check(Vale.speed(Vector2(25,Vale.trail_z(25)*side))==1.12,"Side trail bonus")

func shared_spring():
 for t in 2:
  var m=Match.new()
  var site=m.spawn("water",2,Vector2(100,100))
  var side=Vector2.UP if t else Vector2.DOWN
  var first=m.spawn("villager",t,site.p+side*3.45)
  var second=m.spawn("villager",t,site.p+side*6.)
  for worker in [first,second]:
   worker.job=site.id
   worker.manual=true
  for step in 40:
   Vale.work(m,first,.05,4.)
   Vale.work(m,second,.05,4.)
  check(first.wait>0 and second.wait>0,"Both workers collect at a shared spring on team %d"%t)

func economy():
 var m=Match.new()
 var king=m.u[3]
 var worker=m.u[10]
 var site=Vale.closest(m,Vector2(-23,-14))
 var gold=m.banks[0][0]
 m.command(3,m.Cmd.GATHER,site.p)
 check(worker.job==-1 and king.cd[0]==0,"Guarded orders are free and preserve jobs")
 worker.p=site.p+Vector2.RIGHT*2
 worker.job=site.id
 worker.manual=true
 Vale.work(m,worker,.05,4.)
 check(m.banks[0][0]==gold and site.stock==site.capacity,"Cannot harvest through living guards")
 m.hurt(m.u[0],m.u[site.guards[0]],1000)
 gold=m.banks[0][0] # Guardian defeat also awards city gold.
 check(not Vale.guarded(m,site) and Vale.payout(m,site,0)==15 and Vale.payout(m,site,1)==12,"Cleared site combines regional and kingdom bonuses")
 m.command(3,m.Cmd.GATHER,site.p)
 check(m.u[13].job==site.id and m.u[13].manual,"Manual group assignment")
 Vale.work(m,worker,.05,4.)
 Vale.work(m,worker,.05,4.)
 check(m.banks[0][0]==gold+15 and site.stock==site.capacity-15,"Harvest cooldown applies")
 site.stock=4
 worker.wait=0.
 Vale.work(m,worker,.05,4.)
 check(m.banks[0][0]==gold+19 and site.stock==0 and site.ready_at==24.,"Last harvest pays only remaining stock")
 worker.wait=0.
 m.clock=23.
 Vale.refresh(m,site)
 Vale.work(m,worker,.05,4.)
 check(worker.job==site.id and site.stock==0,"Assigned worker waits for replenishment")
 worker.manual=false
 Vale.work(m,worker,.05,4.)
 check(worker.job!=site.id and not Vale.guarded(m,m.u[worker.job]),"Auto worker switches to available reserves")
 m.clock=24.
 Vale.refresh(m,site)
 check(site.stock==site.capacity and not Vale.guarded(m,site),"Reserves refill without resurrecting guards")
 check(("%d/%d"%[site.capacity,site.capacity]) in Vale.description(m,site,0,1,true),"Visible site reports reserves")
 king.cd[0]=0.
 m.command(3,13,Vector2.ZERO)
 check(not m.u[13].manual and not worker.manual,"King can restore automatic work")
 var tree=Vale.closest(m,Vector2(-39,16))
 worker.job=tree.id
 worker.manual=true
 tree.hp=0
 Vale.work(m,worker,.05,4.)
 check(worker.job!=tree.id and not worker.manual,"Awakened trees release workers")
 check("Outside sight" in Vale.description(m,site,1,0,false),"Unseen sites conceal live reserves")

func spring_crews():
 for p in Vale.EXTRA_SPRINGS:
  var m=Match.new()
  var t=int(p.x>0)
  var site=m.Vale.closest(m,p)
  var crew=m.u.values().filter(func(a):return a.k=="villager" and a.t==t)
  check(site.rich and site.k=="water" and site.guards.size()==2 and Vale.guarded(m,site),"Guarded rich spring at %s"%p)
  for id in site.guards: m.u[id].hp=0
  m.humans[m.Roster.king(t)]=true
  m.command(m.Roster.king(t),m.Cmd.GATHER,p)
  for i in 2800:
   m.navigation.begin_turn()
   m.clock+=.05
   m.Vale.refresh(m,site)
   for b in crew: m.tick_unit(b,.05)
   if i%20==0:
    m.Pop.update(m,t)
    if m.Pop.capacity(m,t)==60: break
  check(m.Pop.capacity(m,t)==60 and site.owner==t,"Two villagers reach and supply %s in %.1fs"%[p,m.clock])

func _initialize():
 spring_crews()
 shared_spring()
 routes()
 economy()
 quit(1 if failures else 0)
