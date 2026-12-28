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
 var mirrored=true
 var clear=true
 var rich=[0,0,0,0]
 for b in m.u.values():
  if b.k=="villager": workers.append(b)
  if b.k not in m.SITES: continue
  sites.append(b)
  var other=Vale.closest(m,-b.p,.01)
  if not other or other.k!=b.k or other.rich!=b.rich or other.stock!=b.stock: mirrored=false
  if absf(b.p.y)<3.: clear=false
  if b.rich: rich[m.SITES.find(b.k)]+=1
 for i in 4:
  check(m.u[i].home==-m.u[i+4].home,"Equal approach to paired camps for "+m.ROLES[i])
 check(workers[0].home==-workers[2].home and workers[1].home==-workers[3].home,"Starting carriers mirror in assignment order")
 check(mirrored and clear,"Mirrored deposits keep the siege road clear")
 check(rich==[4,4,4,4],"Each half holds two rich deposits of each type")
 for worker in workers:
  var reachable=true
  for site in sites:
   if site.p.x*worker.home.x<0: continue
   worker.p=worker.home
   worker.job=site.id
   worker.manual=true
   worker.wait=999.
   for step in 700:
    Vale.work(m,worker,.05,4*Vale.speed(worker.p))
    if worker.p.distance_to(site.p)<Vale.GATHER_RANGE: break
   if worker.p.distance_to(site.p)>=Vale.GATHER_RANGE:
    reachable=false
    print("Blocked ",worker.home," to ",site.p)
  worker.p=worker.home
  check(reachable,"Worker %d can reach every home-side site on the opening map"%worker.id)
 check(Vale.speed(Vector2.ZERO)==1.,"Bridge keeps lane speed")
 for side in [-1,1]:
  check(Vale.speed(Vector2(0,15*side))==1.12,"Shrine trail crossing")
  check(Vale.speed(Vector2(Vale.river_x(8*side),8*side))==.62,"River slows wading")
  check(Vale.speed(Vector2(25,Vale.trail_z(25)*side))==1.12,"Side trail bonus")

func economy():
 var m=Match.new()
 var king=m.u[3]
 var worker=m.u[10]
 var site=Vale.closest(m,Vector2(-23,-14))
 var gold=m.banks[0][0]
 m.command(3,0,site.p)
 check(worker.job==-1 and king.cd[0]==0,"Guarded orders are free and preserve jobs")
 worker.p=site.p+Vector2.RIGHT*2
 worker.job=site.id
 worker.manual=true
 Vale.work(m,worker,.05,4.)
 check(m.banks[0][0]==gold and site.stock==300,"Cannot harvest through living guards")
 m.hurt(m.u[0],m.u[site.guards[0]],1000)
 gold=m.banks[0][0] # Guardian defeat also awards city gold.
 check(not Vale.guarded(m,site) and Vale.payout(m,site,0)==15 and Vale.payout(m,site,1)==12,"Cleared site combines regional and kingdom bonuses")
 m.command(3,0,site.p)
 check(m.u[13].job==site.id and m.u[13].manual,"Manual group assignment")
 Vale.work(m,worker,.05,4.)
 Vale.work(m,worker,.05,4.)
 check(m.banks[0][0]==gold+15 and site.stock==285,"Harvest cooldown applies")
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
 check(site.stock==300 and not Vale.guarded(m,site),"Reserves refill without resurrecting guards")
 check("300/300" in Vale.description(m,site,0,1,true),"Visible site reports reserves")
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

func _initialize():
 routes()
 economy()
 quit(1 if failures else 0)
