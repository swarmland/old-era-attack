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

func growth():
 var m=Match.new()
 var town=m.crowns[0].town
 var n=P.census(m,0)
 check(n==10 and P.capacity(m,0)==15,"Two villagers, four troops and four idle residents share water")
 m.banks[0][3]=3*n
 town.progress=.9999
 town.food=10000
 P.update(m,0)
 check(town.births==0,"A full granary never bypasses water")
 m.banks[0][3]+=3
 P.update(m,0)
 check(town.births==1 and town.idle==5 and P.census(m,0)==11,"Three more water sustain a new idle resident")
 var sites=springs(m)
 m.banks[0][3]=1000
 for i in 3:
  m.Fort.harvest(m,m.u[10],sites[i],12)
  P.update(m,0)
  check(P.capacity(m,0)==[60,105,120][i] and P.plots(town)==4+3*i,"Spring %d expands housing and irrigation"%(i+1))
 m.banks[0][3]=359
 check(P.capacity(m,0)==119,"A third spring still requires three water per resident")
 m.banks[0][3]=360
 check(P.capacity(m,0)==120,"Three springs and 360 water reach the population cap")
 town.idle=P.LIMIT-6
 town.progress=.99999
 P.update(m,0)
 check(P.census(m,0)==120 and town.births==1,"Hard limit of 120 even with surplus")
 m.Fort.harvest(m,{t=1},sites[0],12)
 P.update(m,0)
 P.update(m,1)
 check(P.capacity(m,0)==105 and m.crowns[1].town.claims==1 and P.census(m,0)==120,"Stolen water halts births without instantly killing residents")
 m.clock=m.Fort.LEASE+1.
 P.update(m,0)
 check(P.capacity(m,0)==15 and P.plots(town)==1,"Expired claims lose irrigation and housing")
 var rates=[]
 for stock in [0,10,15,50,150]:
  town.food=stock
  rates.append(P.rate(town,10))
 check(rates[0]==0. and rates[1]==0. and rates[2]>0 and rates[3]>rates[2] and rates[4]>rates[3],"Growth increases with actual food surplus")

func delivery(t):
 var m=Match.new()
 var k=4*t+3
 m.humans[k]=true
 var town=m.crowns[t].town
 var field=P.field_at(m,t,m.Fort.point(t,67.,17.*(1-2*t)))
 var p=m.Fort.point(t,72.,-21.*(1-2*t))
 m.command(k,P.BUILD,m.u[k].p)
 check(m.banks[t][1]==100,"Invalid farm placement is free")
 m.command(k,P.BUILD,p)
 var builder=m.u.values().filter(func(b):return b.t==t and b.k=="villager" and b.has("directive"))[0]
 check(not P.field_at(m,t,p) and m.banks[t][1]==55,"Farm payment reserves a site before harvest")
 for step in 300:
  m.navigation.begin_turn()
  m.tick_unit(builder,.05)
  if not builder.has("directive"): break
 var other=P.field_at(m,t,p)
 check(other and m.banks[t][1]==55,"Farm costs 45 wood")
 m.command(k,m.Cmd.GATHER,field.p)
 var workers=[]
 for b in m.u.values():
  if b.t==t and b.k=="villager" and b.job==field.id: workers.append(b)
 check(workers.size()==1,"Farm order assigns one carrier")
 var a=workers[0]
 m.clock=P.PERIOD
 P.update(m,t)
 check(field.crop==20 and other.crop==0 and m.banks[t][3]==51,"Water pays for drinking and one irrigated plot")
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
 m.Fort.harvest(m,a,springs(m)[0],12)
 m.clock+=P.PERIOD
 P.update(m,t)
 check(field.crop==20 and other.crop==20,"A held rich spring irrigates additional farms")
 a.p=field.p
 m.Vale.work(m,a,.05,4.)
 food=town.food
 m.hurt(m.u[(1-t)*4],a,1000.)
 m.tick(.05)
 check(not m.u.has(a.id) and town.food==food and town.delivered==20,"A lost carrier never delivers its cargo")
 m.banks[t][3]=3
 m.clock=town.meal
 P.update(m,t)
 check(not other.wet and other.crop==20,"Drinking takes priority over irrigation")

func famine():
 var m=Match.new()
 var town=m.crowns[0].town
 var n=P.census(m,0)
 var bank=m.banks[1].duplicate()
 var summon=m.spawn("soldier",0,Vector2.ZERO)
 summon.life=12.
 check(P.census(m,0)==n,"Temporary troops are not permanent residents")
 town.food=n-1
 m.clock=town.meal
 P.update(m,0)
 check(P.census(m,0)==n-1 and town.losses==1 and town.food==0,"A one-ration deficit costs one random resident")
 P.update(m,0)
 check(town.losses==1,"No repeat deaths between meals")
 town.food=50
 m.clock=town.meal
 P.update(m,0)
 check(not town.hungry and town.losses==1,"Deliveries stop starvation")
 for i in 12:
  town.food=0
  m.clock=town.meal
  P.update(m,0)
 check(town.losses==n and P.census(m,0)==0 and m.u[3].hp>0 and m.u[0].hp>0 and summon.hp>0,"Famine can exhaust residents but cannot kill player characters")
 check(m.banks[1]==bank and m.u[4].kills==0,"Famine grants no opponent rewards")
 m.banks[0][3]=3
 m.command(3,20,Vector2.ZERO)
 check(P.census(m,0)==1 and m.has(0,"villager"),"A depopulated city can resettle a worker with water")

func recruitment():
 var m=Match.new()
 var town=m.crowns[0].town
 var n=P.census(m,0)
 m.command(3,20,Vector2.ZERO)
 check(P.census(m,0)==n and town.idle==3,"Recruitment deploys an idle resident")
 m.spawn("armory",0,m.Fort.point(0,82,-18))
 var converted=m.command(3,21,Vector2.ZERO)
 check(converted and P.census(m,0)==n and town.idle==3,"Worker conversion preserves population")
 town.idle=0
 var gold=m.banks[0][0]
 m.command(3,20,Vector2.ZERO)
 check(m.banks[0][0]==gold,"Gold cannot purchase unlimited population")

func automatic_jobs():
 var m=Match.new()
 var home=P.field_at(m,0,m.Fort.point(0,67,17))
 m.humans[3]=true
 P.update(m,0)
 var a=m.u[10]
 var b=m.u[13]
 check([a.job,b.job].has(home.id) and (m.u[a.job].k=="water" or m.u[b.job].k=="water"),"Automatic workers cover food and local water")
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
 P.update(m,0)
 for worker in [m.u[10],m.u[13]]:
  if m.u[worker.job].k!="water": continue
  worker.manual=true
  worker.job=springs(m)[0].id
  m.banks[0][3]=2
  P.update(m,0)
  check(m.u[worker.job].k=="water" and not m.u[worker.job].rich,"A bot saves its water carrier during drought")
  break

func full_city():
 var m=Match.new()
 var town=m.crowns[0].town
 m.humans[3]=true
 for b in m.u.values():
  if b.k=="water" and b.rich: m.Fort.harvest(m,{t=0},b,12)
 m.banks[0]=[3000,5000,600,3000]
 town.idle=P.LIMIT-6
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
 check(fields.size()==7,"Seven harvest routes cover 120 residents and a surplus")
 var workers=[]
 for field in fields:
  var a=m.spawn("villager",0,m.Fort.point(0,68,0))
  town.idle-=1
  a.job=field.id
  a.manual=true
  workers.append(a)
 town.food=600
 for step in 1800:
  m.clock+=.05
  if step%20==0: m.Pop.update(m,0)
  for a in workers: m.Vale.work(m,a,.05,4.)
 check(town.delivered>=7*120 and town.losses==0 and P.census(m,0)==120,"Staffed farms sustain 120 people for seven meals")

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
 check(P.next_farm(m,t)=="Claim a spring","Placement warns before building beyond irrigation")
 check(m.RTS.order(m,king,ids,m.RTS.BUILD,p,-1,P.FIELD),"Multiple builders start one field")
 for worker in workers: worker.p=p+Vector2(3,0)
 for i in 80:
  for worker in workers:
   if worker.has("directive"): m.tick_unit(worker,.05)
 var field=P.field_at(m,t,p)
 check(field and workers.filter(func(b):return b.job==field.id).size()==1,"Only one builder stays on the farm")
 P.update(m,t)
 check(not field.staffed and field.pause=="Claim a spring" and home.staffed,"Surplus field releases its worker")
 check(not m.command(king,m.Cmd.GATHER,field.p) and home.staffed,"Dry field cannot steal a farmer")
 m.banks[t][3]=180
 var spring=springs(m)[0]
 m.Fort.harvest(m,workers[0],spring,10)
 P.update(m,t)
 check(field.staffed and field.wet and home.staffed,"Captured spring resumes the paused field automatically")
 m.clock=tow.meal
 P.update(m,t)
 var water=m.banks[t][3]
 m.clock=tow.meal
 P.update(m,t)
 check(field.crop==P.HARVEST and home.crop==P.HARVEST and m.banks[t][3]==water-1,"Uncollected loads never spend irrigation twice")
 spring.claim_end=m.clock
 P.update(m,t)
 check(field.staffed and not field.wet,"Losing a spring preserves the last harvest")
 var carrier=workers.filter(func(b):return b.job==field.id)[0]
 carrier.p=field.p
 m.Vale.work(m,carrier,.05,4.)
 P.update(m,t)
 check(not field.staffed and carrier.cargo==20,"Last paid load continues home after the farm pauses")
 carrier.p=carrier.drop
 m.Vale.work(m,carrier,.05,4.)
 check(tow.delivered==20,"Last harvest reaches the granary")
 m.banks[t][3]=0
 home.crop=0
 P.update(m,t)
 check(home.pause=="Gather water" and not home.staffed,"Water shortage releases the last farmer")
 m.banks[t][3]=50
 P.update(m,t)
 check(home.staffed and home.pause=="","Refilling water restores staffing")
 m.Fort.harvest(m,workers[0],spring,10)
 P.update(m,t)
 check(not field.staffed and workers.any(func(a):return m.u.has(a.job) and m.u[a.job].k=="water"),"Keep the local water carrier when supplies are low")
 var spare=m.spawn("villager",t,p)
 P.update(m,t)
 check(field.staffed and spare.job==field.id,"New workers fill open farm jobs")
 spare.hp=0
 var replacement=m.spawn("villager",t,p)
 P.update(m,t)
 check(field.staffed and replacement.job==field.id,"Automatic replacement after a lost farmer")

func _initialize():
 for t in 2: farm_routes(t)
 automatic_jobs()
 full_city()
 growth()
 for t in 2: delivery(t)
 famine()
 recruitment()
 quit(failures)
