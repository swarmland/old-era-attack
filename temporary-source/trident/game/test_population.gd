extends SceneTree
const Match=preload("res://match.gd")
const P=preload("res://population.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func springs(m):
 var sites=[]
 for b in m.u.values():
  if b.k=="water" and b.rich: sites.append(b)
 return sites

func supply():
 var m=Match.new()
 var town=m.crowns[0].town
 m.humans[3]=true
 check(P.census(m,0)==6 and P.capacity(m,0)==15,"Only deployed residents count at the start")
 var sites=springs(m)
 m.banks[0][3]=1000
 for i in 3:
  var site=sites[i]
  var first=m.spawn("villager",0,site.p)
  var second=m.spawn("villager",0,site.p+Vector2.LEFT*10)
  for worker in [first,second]:
   worker.job=site.id
   worker.manual=true
  m.Fort.harvest(m,first,site,12)
  P.update(m,0)
  check(P.capacity(m,0)==[15,60,90][i] and town.staffing[site.id]==1,"Distant workers do not count until arrival")
  second.p=site.p
  P.update(m,0)
  check(P.capacity(m,0)==[60,90,90][i],"Pair of villagers supplies spring %d"%(i+1))
 var site=sites[0]
 var crew=m.u.values().filter(func(b):return b.k=="villager" and b.job==site.id)
 crew[0].hp=0
 P.update(m,0)
 check(P.capacity(m,0)==90 and P.spring_bonus(m,0)==0,"A third spring covers a missing worker")
 m.Fort.harvest(m,{t=1},sites[2],12)
 P.update(m,0)
 check(P.capacity(m,0)==60 and P.spring_bonus(m,0)==30,"One remaining spring supports 60 residents")
 var replacement=m.spawn("villager",0,site.p)
 replacement.job=site.id
 replacement.manual=true
 P.update(m,0)
 check(P.capacity(m,0)==90,"A replacement restores the supply")
 while P.census(m,0)<89: m.spawn("soldier",0,Vector2.ZERO)
 check(m.Production.recruitment_error(m,0,2)=="Population full","Reserve guards cannot exceed the last slot")
 check(m.command(3,20,Vector2.ZERO) and P.census(m,0)==90,"Recruit the ninetieth resident")
 check(not m.command(3,20,Vector2.ZERO) and town.food==50,"No purchases beyond 90")
 m.Fort.harvest(m,{t=1},site,12)
 P.update(m,0)
 check(P.capacity(m,0)==60 and P.census(m,0)==90 and not m.command(3,20,Vector2.ZERO),"Claim loss pauses recruitment and preserves troops")
 m.clock=m.Fort.LEASE+1.
 P.update(m,0)
 check(P.capacity(m,0)==15,"Expired claims reduce population capacity")

func live_supply(t):
 var m=Match.new()
 var king=m.Roster.king(t)
 var site=springs(m)[0]
 var worker
 for i in P.SPRING_CREW:
  worker=m.spawn("villager",t,site.p)
  worker.job=site.id
  worker.manual=true
 m.Fort.harvest(m,worker,site,12)
 m.banks[t]=[500,500,500,500]
 var fort=m.crowns[t].fort
 fort.age=2
 fort.naval=true
 var town=m.crowns[t].town
 while P.census(m,t)<P.BASE_CAP: m.spawn("soldier",t,Vector2.ZERO)
 for order in [m.Cmd.TRAIN,m.Cmd.TRANSPORT,m.Cmd.REINFORCE]:
  worker.job=site.id
  worker.manual=true
  worker.erase("directive")
  P.update(m,t)
  check(P.capacity(m,t)==60 and m.RTS.order(m,king,[worker.id],m.RTS.HOLD,worker.p),"Reassign one spring worker before recruitment")
  var before=m.banks[t].duplicate()
  m.command(king,order,Vector2.ZERO)
  check(P.census(m,t)==15 and P.capacity(m,t)==15 and m.banks[t]==before and town.food==60,"No stale water capacity or charge for order "+str(order))
 worker.erase("directive")
 worker.job=site.id
 check(m.command(king,m.Cmd.TRAIN,Vector2.ZERO) and P.census(m,t)==16,"Returning workers restore capacity immediately")

func delivery(t):
 var m=Match.new()
 var k=4*t+3
 m.humans[k]=true
 var town=m.crowns[t].town
 var field=P.field_at(m,t,m.Fort.point(t,67.,17.*(1-2*t)))
 var p=m.Fort.point(t,72.,-21.*(1-2*t))
 m.command(k,P.BUILD,m.u[k].p)
 check(m.banks[t][1]==100,"Invalid farm placement is free")
 m.banks[t]=[0,45,0,0]
 town.food=0
 m.command(k,P.BUILD,p)
 var builder=m.u.values().filter(func(b):return b.t==t and b.k=="villager" and b.has("directive"))[0]
 check(not P.field_at(m,t,p) and m.banks[t]==[0,0,0,0],"Farm payment reserves a site before harvest")
 for step in 300:
  m.navigation.begin_turn()
  m.tick_unit(builder,.05)
  if not builder.has("directive"): break
 var other=P.field_at(m,t,p)
 check(other and m.banks[t]==[0,0,0,0],"Farm costs 45 wood")
 m.command(k,m.Cmd.GATHER,field.p)
 var workers=[]
 for b in m.u.values():
  if b.t==t and b.k=="villager" and b.job==field.id: workers.append(b)
 check(workers.size()==1,"Farm order assigns one carrier")
 var a=workers[0]
 m.clock=P.PERIOD
 P.update(m,t)
 check(field.crop==20 and other.crop==20 and m.banks[t][3]==0,"Both farms grow with zero water and no springs")
 var food=town.food
 for step in 250:
  m.Vale.work(m,a,.05,4.)
  if a.cargo>0: break
 check(a.cargo==20 and town.food==food and field.crop==0,"Collected grain stays in transit")
 var state=bytes_to_var(var_to_bytes([m.u,m.crowns]))
 check(state[0][a.id].cargo==20 and state[1][t].town.food==food,"Snapshots preserve cargo separately from castle reserves")
 for step in 250:
  m.Vale.work(m,a,.05,4.)
  if a.cargo==0: break
 check(town.food==food+20 and town.delivered==20 and a.p.distance_to(a.drop)<=1.65,"Delivery at castle wall credits food once")
 m.clock+=P.PERIOD
 P.update(m,t)
 check(field.crop==20 and other.crop==20,"Empty fields replenish without a spring")
 a.p=field.p
 m.Vale.work(m,a,.05,4.)
 food=town.food
 m.hurt(m.u[(1-t)*4],a,1000.)
 m.tick(.05)
 check(not m.u.has(a.id) and town.food==food and town.delivered==20,"A lost carrier never delivers its cargo")
 m.banks[t][3]=3
 m.clock=town.harvest_at
 P.update(m,t)
 check(m.banks[t][3]==3 and field.crop==20 and other.crop==20,"Harvest never spends stored water")

func recruitment():
 var m=Match.new()
 var town=m.crowns[0].town
 var n=P.census(m,0)
 var worker=m.u[10]
 worker.cargo=20
 m.spawn("armory",0,m.Fort.point(0,82,-18))
 check(m.command(3,21,Vector2.ZERO) and P.census(m,0)==n+1 and town.food==50,"Recruit soldier from castle food")
 check(worker.hp>0 and worker.cargo==20 and m.u[13].hp>0,"No villager is converted")
 town.food=0
 for i in 10:
  m.clock=town.harvest_at
  P.update(m,0)
 check(P.census(m,0)==n+1 and town.food==0,"Empty granary stops purchases without famine")
 check(not m.command(3,20,Vector2.ZERO),"Grain in transit cannot be spent")
 worker.hp=0
 m.u[13].hp=0
 m.clock=town.harvest_at
 P.update(m,0)
 check(not m.command(3,21,Vector2.ZERO) and town.food==10,"Emergency reserve can only restart the workforce")
 check(m.command(3,20,Vector2.ZERO) and town.food==0 and not town.relief,"Recovery reserve restarts the last farmer")

func special_recruits():
 var m=Match.new()
 var t=0
 var f=m.crowns[t].fort
 var town=m.crowns[t].town
 var n=P.census(m,t)
 f.age=2
 f.naval=true
 m.banks[t]=[500,500,500,500]
 town.food=9
 m.command(3,m.Cmd.TRANSPORT,Vector2.ZERO)
 check(not m.has(t,"transport") and m.banks[t][0]==500,"A ship needs food before launch")
 town.food=30
 m.command(3,m.Cmd.WARSHIP,Vector2.ZERO)
 m.command(3,m.Cmd.TRANSPORT,Vector2.ZERO)
 check(town.food==10 and P.census(m,t)==n+2,"Each launch consumes one slot and ten food")
 m.command(3,m.Cmd.REINFORCE,Vector2.ZERO)
 check(not f.reinforced and town.food==10,"Guards require both food payments together")
 town.food=20
 while P.census(m,t)<14: m.spawn("soldier",t,Vector2.ZERO)
 m.command(3,m.Cmd.REINFORCE,Vector2.ZERO)
 check(not f.reinforced and town.food==20,"Guards require two free slots")
 var b=m.u[m.serial-1]
 b.hp=0
 m.command(3,m.Cmd.REINFORCE,Vector2.ZERO)
 check(f.reinforced and town.food==0 and P.census(m,t)==15,"Guard recruitment fills the last two slots")

func automatic_jobs():
 var m=Match.new()
 var home=P.field_at(m,0,m.Fort.point(0,67,17))
 m.humans[3]=true
 P.update(m,0)
 var a=m.u[10]
 var b=m.u[13]
 check([a.job,b.job].has(home.id) and [a.job,b.job].has(-1),"Automatic staffing needs only one farmer")
 m.command(3,m.Cmd.GATHER,Vector2(-35,-15))
 P.update(m,0)
 check(a.manual and b.manual and a.job==b.job and m.u[a.job].k=="gold","Explicit resource assignment overrides automatic farm jobs")
 m.command(3,13,Vector2.ZERO)
 P.update(m,0)
 check([a.job,b.job].has(home.id),"G restores a farmer")
 var carrier=a if a.job==home.id else b
 carrier.p=home.p
 home.crop=20
 m.Vale.work(m,carrier,.05,4.)
 m.command(3,m.Cmd.GATHER,Vector2(-35,-15))
 home.hp=0.
 for i in 200:
  m.Vale.work(m,carrier,.05,4.)
  if carrier.cargo==0: break
 check(carrier.cargo==0 and m.crowns[0].town.delivered==20 and m.u[carrier.job].k=="gold","Loaded workers finish a delivery even after farm loss and reassignment")
 m=Match.new()
 m.banks[0][3]=0
 var spring=springs(m)[0]
 var worker=m.u[10]
 worker.job=spring.id
 worker.manual=true
 P.update(m,0)
 check(worker.job==spring.id and P.farming(m,m.u[13]),"Farming leaves the spring crew in place")

func full_city():
 var m=Match.new()
 var town=m.crowns[0].town
 m.humans[3]=true
 for b in m.u.values():
  if b.k=="water" and b.rich:
   m.Fort.harvest(m,{t=0},b,12)
   for i in 2:
    var worker=m.spawn("villager",0,b.p)
    worker.manual=true
    worker.job=b.id
 m.banks[0]=[3000,5000,600,0]
 while P.census(m,0)<P.LIMIT-5: m.spawn("soldier",0,Vector2.ZERO)
 m.Pop.update(m,0)
 for i in 9:
  if not m.Pop.govern(m,0): break
  var field=m.u[m.serial-1]
  for step in 600:
   m.navigation.begin_turn()
   for worker in [m.u[10],m.u[13]]:
    if worker.has("directive"): m.tick_unit(worker,.05)
   if field.hp<=0: break
 var fields=[]
 for b in m.u.values():
  if b.k=="farm" and b.t==0: fields.append(b)
 check(fields.size()==5,"Five harvest routes cover 90 residents and a surplus")
 var workers=[]
 for field in fields:
  var a=m.spawn("villager",0,m.Fort.point(0,68,0))
  a.job=field.id
  a.manual=true
  workers.append(a)
 town.food=600
 for step in 1800:
  m.clock+=.05
  if step%20==0: m.Pop.update(m,0)
  for a in workers: m.Vale.work(m,a,.05,4.)
 check(m.banks[0][3]==0,"Five farms operate without stored water")
 check(town.delivered>=fields.size()*120 and town.food==600+town.delivered and P.census(m,0)==P.LIMIT,"Staffed farms store every delivery without automatic spending")

func farm_routes(t):
 var m=Match.new()
 var king=m.Roster.king(t)
 m.humans[king]=true
 var home=P.field_at(m,t,m.Fort.point(t,67,17*(1-2*t)))
 var workers=m.u.values().filter(func(b):return b.t==t and b.k=="villager")
 var ids=workers.map(func(b):return b.id)
 var tow=m.crowns[t].town
 check(m.RTS.order(m,king,ids,m.RTS.WORK,home.p,home.id),"Group can tend a farm")
 m.command(king,m.Cmd.GATHER,home.p)
 check(workers.filter(func(b):return b.job==home.id).size()==1,"Group and repeated farm clicks keep one carrier")
 var p=m.Fort.point(t,82,-18*(1-2*t))
 m.banks[t]=[0,45,0,0]
 check(m.RTS.order(m,king,ids,m.RTS.BUILD,p,-1,P.FIELD),"Multiple builders start one field")
 for worker in workers: worker.p=p+Vector2(3,0)
 for i in 80:
  for worker in workers:
   if worker.has("directive"): m.tick_unit(worker,.05)
 var field=P.field_at(m,t,p)
 check(field and workers.filter(func(b):return b.job==field.id).size()==1,"Only one builder stays on the farm")
 P.update(m,t)
 check(field.staffed and home.staffed and m.banks[t]==[0,0,0,0],"Both farms staffed with wood as the sole build cost")
 var spring=springs(m)[0]
 m.Fort.harvest(m,workers[0],spring,10)
 m.clock=tow.harvest_at
 P.update(m,t)
 spring.claim_end=m.clock
 var carrier=workers.filter(func(b):return b.job==field.id)[0]
 carrier.p=field.p
 m.Vale.work(m,carrier,.05,4.)
 m.clock=tow.harvest_at
 P.update(m,t)
 check(tow.claims==0 and field.crop==20 and home.crop==20 and carrier.cargo==20,"Losing a spring keeps farms growing and cargo intact")
 carrier.p=carrier.drop
 m.Vale.work(m,carrier,.05,4.)
 check(tow.delivered==20,"Harvest reaches the granary without water")
 carrier.hp=0
 P.update(m,t)
 check(not field.staffed and home.staffed,"Only the lost carrier needs replacement")
 var replacement=m.spawn("villager",t,p)
 P.update(m,t)
 check(field.staffed and replacement.job==field.id,"Automatic replacement after a lost farmer")

func _initialize():
 for t in 2:
  live_supply(t)
  farm_routes(t)
 automatic_jobs()
 special_recruits()
 full_city()
 supply()
 for t in 2: delivery(t)
 recruitment()
 quit(failures)
