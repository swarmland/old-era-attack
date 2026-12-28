extends RefCounted

const Dragon=preload("res://dragon.gd")
var raid=Dragon.create()
const Pop=preload("res://population.gd")
const Fort=preload("res://stronghold.gd")
const Guardians=preload("res://guardians.gd")
const Bots=preload("res://bots.gd")
const Vale=preload("res://vale.gd")
const Wizard=preload("res://wizard.gd")
const Warrior=preload("res://warrior.gd")
const Shooter=preload("res://shooter.gd")
const Kingdoms=preload("res://kingdoms.gd")
var crowns=[Kingdoms.create(0),Kingdoms.create(1)]

func claim_crown(team,race):
 if team not in [0,1] or race not in [0,1,2] or crowns[team].locked: return false
 crowns[team].race=race
 crowns[team].locked=true
 return true

func troop_stats(a):
 if a.t>=2: return STATS[a.k]
 return Kingdoms.stats(a,crowns[a.t].race,STATS[a.k])

func open_space(p,radius):
 for b in u.values():
  if b.hp>0 and b.p.distance_to(p)<b.r+radius+.4: return false
 return true

func placement_error(t,i,p):
 if p.distance_to(Fort.point(t,Fort.KEEP))>27: return "Build within 27 m of your keep"
 if absf(p.x)>70. and absf(p.x)<102. and absf(p.y)<12.: return "Leave the castle and gate clear"
 if i==Pop.FIELD and absf(p.y)<13.: return "Farm beside the castle walls"
 if not open_space(p,STATS[ORDERS[i]][5]): return "Choose open ground"
 return ""

func give_order(t,index,p,defend):
 Kingdoms.set_order(crowns[t],index,p,defend)
 if index==0: march[t]=p

const ROLES = ["warrior","shooter","wizard","king"]
const SITES = ["gold","tree","mountain","water"]
const BASES = ["palace","tower","armory","stable","academy","farm"]
const ORDERS = ["villager","soldier","archer","scout","cavalry","siege","armory","stable","academy","tower","farm"]
const COST = [20,30,35,25,60,80,65,70,100,55,45]
const SKILLS = [
 Warrior.SKILLS[0],
 ["Grenade","Flash","Scope","Power"],
 Wizard.SKILLS[0],
 ["Gather","March","Return","Power"]]
const TIMES = [Warrior.TIMES[0],[6,9,0.3,7],Wizard.TIMES[0],[1,1,1,20]]
const STATS = { # hp, speed, reach, power, attack delay, radius
 "warrior":[340,6,2.6,33,.64,.6],"shooter":[175,6,36,21,.17,.48],
 "wizard":[220,5.6,15,24,.73,.5],"king":[310,4,5,22,1,.66],
 "palace":[3600,0,14,14,1,3.7],"tower":[380,0,13,23,1,1.2],
 "farm":[300,0,0,0,1,2.45],"armory":[380,0,0,0,1,2.3],"stable":[380,0,0,0,1,2.3],"academy":[380,0,0,0,1,2.3],
 "villager":[70,4,1,5,1,.4],"archer":[80,4,11,14,1,.4],"scout":[85,7,2,11,.7,.5],
 "cavalry":[170,6,2,23,.85,.52],"siege":[180,2,16,37,1.9,.86],
 "soldier":[135,4,1.8,17,.86,.45],"treant":[260,4,3,32,1,.8],
 "dragon":[5400,0,16,25,1.25,2.6],"whelp":[85,0,15,12,1.6,.69],
 "guard":[120,3,2,14,.9,.6],"wall":[270,0,0,0,1,1.84]}
var u = {}

# Per-turn lookup lists preserve spawn order, including ties for closest
# target. Store references so movement and deaths are immediately visible.
var indexing=false
var opponents=[[],[],[]]
var obstacles=[]
var bodies=[]
var palaces=[null,null]

func index_unit(b):
 if b.k=="water": return
 bodies.append(b)
 if b.k in BASES or b.k in ["wall","tree","mountain","gold"]: obstacles.append(b)
 if b.k=="palace": palaces[b.t]=b
 if b.k in SITES: return
 for team in 3:
  if team!=b.t: opponents[team].append(b)

func opponents_of(team):
 return opponents[team] if indexing else u.values()

func reset_index():
 indexing=false
 for group in opponents: group.clear()
 bodies.clear()
 obstacles.clear()
 palaces.fill(null)

var banks = [[140,100,85,55],[140,100,85,55]]
var clock = 0.0
const MAX_LEVEL=10
const STREAK_GOLD=15
var reverse_turn=false
var winner = -1
var serial = 0
var effects = []
var humans = {}
var march = [Fort.point(1,Fort.KEEP),Fort.point(0,Fort.KEEP)]
var next_wave = 8.0
var development=1.
var income = 2.0
var notices = {}
var rallies=[{},{}]

# Both teams can see the shrine. Only heroes count towards control.
const HOLD_SECONDS=4.
const SHRINE_RADIUS=4.5
const RECALL_SECONDS=3.
var shrine={p=Vector2(0,-15),opens=15.,closes=45.,progress=0.,contested=false,owner=-1,round=0}
var strikes=[]
var contributors={}
var support={}
var feed=[]

func announce(msg,t):
 feed.push_front([msg,t,clock+4.])
 if feed.size()>3: feed.pop_back()

func shrine_open():
 return clock>=shrine.opens and clock<shrine.closes and shrine.owner<0

func update_shrine(dt):
 if clock>=shrine.closes:
  shrine.round+=1
  shrine.opens=shrine.closes+20.
  shrine.closes=shrine.opens+30.
  shrine.p=-shrine.p
  shrine.progress=0.
  shrine.contested=false
  shrine.owner=-1
 if not shrine_open(): return
 var present=[false,false]
 for id in 8:
  var a=u[id]
  if a.hp>0 and a.p.distance_to(shrine.p)<=SHRINE_RADIUS:
   present[a.t]=true
 shrine.contested=present[0] and present[1]
 if shrine.contested: return
 if not present[0] and not present[1]:
  shrine.progress=move_toward(shrine.progress,0.,dt*.65)
  return
 var team=0 if present[0] else 1
 shrine.progress+=dt*(1 if team==0 else -1)
 if absf(shrine.progress)<HOLD_SECONDS-.0001: return
 shrine.owner=team
 u[team*4+3].captures+=1
 banks[team][0]+=50
 banks[team][3]+=15
 for id in range(team*4,team*4+3): u[id].gold+=20
 for side in [-1,1]:
  var ally=spawn("treant",team,shrine.p+Vector2(2*side,0))
  ally.life=40.
 fx(shrine.p,shrine.p,Color.GOLD,SHRINE_RADIUS)
 announce("Shrine secured   ·   Two treants join the march",team)

func reward(a,gold,xp):
 a.gold+=gold
 if a.role not in [0,2] or a.level>=MAX_LEVEL: return
 a.xp+=xp
 if a.xp<100: return
 a.xp-=100
 a.level+=1
 if a.level==MAX_LEVEL: a.xp=0
 a.cap+=20
 if a.hp>0: a.hp=minf(a.cap,a.hp+30)
 a.power+=.07
 a.points+=1
 fx(a.p,a.p,Color.GOLD,3)

func helped(a,b):
 if a.id>=8 or a.id==b.id or b.id>=8: return
 if not support.has(b.id): support[b.id]={}
 support[b.id][a.id]=clock+6.

func bounty(a):
 return clampi(a.streak-2,0,3)*STREAK_GOLD

func credit(a,b):
 if b.k=="wall": return
 var hero=b.id<8
 var bonus=bounty(b) if hero else 0
 if hero:
  b.streak=0
  b.deaths+=1
  if a.id<8: a.kills+=1
 # Temporary troops cost no training gold. Keep their bounty below a trained unit.
 var temporary=b.life>0
 var gold=45+bonus if hero else (11 if temporary else 22)
 if a.t in [0,1]: banks[a.t][0]+=4 if temporary else 8
 if a.id<8 and a.role!=3:
  if hero: a.streak+=1
  reward(a,gold,50 if hero else (10 if temporary else 20))
 elif a.k=="king": banks[a.t][0]+=gold
 if not hero: return
 if bonus>0 and a.id<8: note(a,"Shutdown   +%d bonus gold"%bonus)
 var team=1-b.t
 announce("%s %s defeated"%[["Tide","Ember"][b.t],b.k],team)
 var assists={}
 for id in contributors.get(b.id,{}):
  if contributors[b.id][id]>=clock:
   assists[id]=true
   for helper in support.get(id,{}):
    if support[id][helper]>=clock: assists[helper]=true
 for id in assists:
  if id==a.id or u[id].t!=team: continue
  u[id].assists+=1
  if u[id].role==3:
   banks[team][0]+=20
   note(u[id],"Assist   +20 city gold")
  else:
   reward(u[id],20,25)
   note(u[id],"Assist   +20 gold")
 contributors.erase(b.id)
 support.erase(b.id)

func windup(a,p,r,damage,delay):
 strikes.append({source=a.id,p=p,r=r,damage=damage*a.power,ends=clock+delay,duration=delay})

func resolve_strikes():
 if strikes.is_empty(): return
 # A resolving spell can kill a guardian and cancel another pending strike.
 var pending=strikes.duplicate()
 pending.reverse()
 for strike in pending:
  if clock+.00001<strike.ends or not strikes.has(strike): continue
  strikes.erase(strike)
  var caster=u[strike.source]
  if strike.has("dragon"):
   Dragon.impact(self,caster,strike)
   continue
  if strike.has("guardian"):
   Guardians.impact(self,caster,strike)
   continue
  if strike.has("school"):
   Wizard.resolve(self,caster,strike)
   continue
  if strike.has("slow"):
   Warrior.pulse(self,caster,strike.p,strike.r,strike.damage,strike.slow,strike.bonus)
   continue
  burst(caster,strike.p,strike.r,strike.damage,false,false,true)

func interrupt(a):
 if a.recall>0:
  a.recall=0.
  note(a,"Recall interrupted")

func channel(a,dt):
 if a.recall<=0: return false
 if clock-a.stamp>.45:
  a.move=Vector2.ZERO
  a.fire=false
 if not has(a.t,"palace") or a.blind>0 or (a.role in [1,2] and (a.move.length_squared()>.01 or a.fire)):
  interrupt(a)
  return false
 a.recall=maxf(0.,a.recall-dt)
 if a.recall<.0001:
  a.recall=0.
  fx(a.p,a.p,Color.AQUAMARINE,2.5)
  a.p=Fort.point(a.t,76.5,(a.role-1)*1.5) if crowns[a.t].fort.alarm>clock and a.role!=3 else a.home
  a.goal=a.p
  a.hp=minf(a.cap,a.hp+a.cap*.3)
  a.mana=100.
  a.return_cd=24.
  fx(a.p,a.p,Color.AQUAMARINE,2.5)
  note(a,"Back at the palace")
 return true

func spawn(k,t,p):
 var s = STATS.get(k,[9999,0,0,0,1,1.45])
 var a = {id=serial,k=k,t=t,p=p,home=p,goal=p,hp=float(s[0]),cap=float(s[0]),r=s[5],face=PI/2 if t==0 else -PI/2,
  wait=0.0,life=-1.0,shield=0.0,blind=0.0,boost=0.0,hit=0.0,target=-1,job=-1}
 if serial<8:
  a.merge({task=Bots.Task.GOVERN if serial%4==3 else Bots.Task.ADVANCE,escort=-1,escort_end=0.,call_ready=0.,role=serial%4,kills=0,deaths=0,assists=0,captures=0,streak=0,cd=[0.,0.,0.,0.],gold=80,xp=0,level=1,mana=100.,power=1.,items=[],scope=false,move=Vector2.ZERO,aim=Vector3.RIGHT,fire=false,stamp=0.,respawn=0.,points=0,recall=0.,return_cd=0.})
 if t in [0,1] and k in ["soldier","archer","scout","cavalry","siege"] and crowns[t].fort.age>=2:
  a.cap*=1.2
  a.hp=a.cap
 if k in SITES: Vale.setup(a)
 if k=="villager": a.merge({manual=false,cargo=0,drop=p})
 if k=="farm": a.merge({crop=0,wet=false})
 if k=="wizard": Wizard.setup(a)
 if k=="warrior": Warrior.setup(a)
 if k=="shooter": Shooter.setup(a)
 u[serial]=a
 if indexing: index_unit(a)
 serial+=1
 return a

func _init():
 for t in 2:
  var sign_x = 1-t*2
  for i in 4:
   spawn(ROLES[i],t,Vector2((-Fort.MUSTER if i!=3 else -81.)*sign_x,(i-1)*3 if i!=3 else 0))
 Vale.populate(self)
 for t in 2: Pop.install(self,t)

func active(a):
 return a.hp>0 and not a.k in SITES

func sight_radius(b):
 if b.k=="shooter": return 55 if b.scope else 38
 return 25 if b.k=="scout" else 18

func seen(p,t):
 for b in u.values():
  if b.t==t and b.hp>0 and b.p.distance_squared_to(p)<pow(sight_radius(b),2): return true
 return false

func fx(p,q,c,r=0.):
 effects.append([p,q,c,r])

func hurt(a,b,d):
 if winner>=0 or not active(b) or a.t==b.t: return
 if not Fort.permitted(self,a,b):
  if humans.has(a.id): note(a,"Castle sealed" if not crowns[a.t].fort.ready else ("Siege required" if b.k=="palace" else "Enter the gate and clear the guard"))
  return
 if b.k in ["king","palace"] or b.has("gate") or b.has("royal"): Fort.alarm(self,b.t)
 if b.k=="palace": d=Fort.intercept(self,a,b,d)
 if b.k in ["dragon","whelp"]:
  if a.t not in [0,1] or Dragon.DEN.distance_to(a.p)>Dragon.RADIUS: return
  Dragon.provoke(self)
  if b.k=="dragon": d*=1.-.12*raid.brood.size()
 if Dragon.protected_unit(self,b): d*=1.-Dragon.ARMOR
 if a.has("summoner"): a=u[a.summoner]
 if b.has("camp"):
  b.rest=clock+5.
  if a.p.distance_to(u[b.camp].p)>Guardians.LEASH: d*=.5
 if b.k in BASES and a.k=="shooter":
  d*=.3 if a.p.distance_to(b.p)>18.+b.r else .65
 if b.get("mark_end",0.)>clock and b.mark_team==a.t: d*=1.12
 d*=.32 if b.shield>0 else 1.
 if b.k=="shooter" and b.barrier_until>clock:
  var absorbed=minf(d,b.barrier)
  b.barrier-=absorbed
  d-=absorbed
 b.hp=maxf(0,b.hp-d)
 b.hit=.13
 if b.id<8:
  interrupt(b)
  if a.id<8:
   if not contributors.has(b.id): contributors[b.id]={}
   contributors[b.id][a.id]=clock+6.
 if b.hp>0: return
 fx(b.p,b.p,Color("ff754a"),2.)
 if b.id<8:
  b.respawn=8.+2.*mini(5,floori(clock/300.))
  b.respawn_time=b.respawn
  b.fire=false
  b.move=Vector2.ZERO
  b.target=-1
  b.scope=false
  b.mark_end=0.
  b.slow_until=0.
  if b.k=="warrior": Warrior.reset(b)
  if b.k=="shooter": Shooter.clear_streak(b)
  b.boost=0.
  b.blind=0.
 if b.has("camp"):
  Guardians.cancel(self,b)
  var site=u[b.camp]
  if not Vale.guarded(self,site) and a.t in [0,1]:
   note(u[4*a.t+3],"Rich "+Vale.RESOURCES[SITES.find(site.k)]+" cleared   ·   Q to gather")
 if b.k=="dragon": return Dragon.victory(self,a.t)
 if b.k=="whelp":
  raid.brood.erase(b.id)
  return
 if b.has("gate"): announce(["Tide","Ember"][b.t]+" gate breached",a.t)
 if b.k in ["palace","king"] and winner<0: winner=1-b.t
 credit(a,b)

func burst(a,p,r,d,heal=false,flash=false,scaled=false):
 fx(p,p,Color.AQUAMARINE if heal else (Color.WHITE if flash else Color.ORANGE),r)
 for b in u.values():
  if not active(b) or b.p.distance_to(p)>r+b.r: continue
  if heal and b.t==a.t:
   if b.hp<b.cap: helped(a,b)
   b.hp=minf(b.cap,b.hp+d)
  elif not heal and b.t!=a.t:
   if flash: b.blind=3
   else: hurt(a,b,d if scaled else d*a.power)

func solid(a):
 return a.hp>0 and (a.k in BASES or a.k in ["wall","tree","mountain","gold"])

func clamp_map(p):
 var q=p.clamp(-Vale.LIMIT,Vale.LIMIT)
 # The north ridge folds forward into two spurs behind the mines.
 if q.y< -48. and absf(q.x)<22.:
  var edge=-56.+8.*clampf(1.-absf(absf(q.x)-15.)/5.,0.,1.)
  q.y=maxf(q.y,edge)
 return q

func walk(a,p,dt,speed):
 var dir = a.p.direction_to(p)
 if dir==Vector2.ZERO: return
 var step = minf(speed*dt,a.p.distance_to(p))
 var q:Vector2 = clamp_map(a.p+dir*step)
 var own_radius:float=a.r
 for b in (bodies if indexing else u.values()):
  var radius:float=own_radius+b.r
  if q.distance_squared_to(b.p)>=radius*radius: continue
  if b.id==a.id or b.hp<=0 or b.k in ["water","whelp"]: continue
  if b.has("gate") and a.t==b.t and a.id<8: continue
  var n = b.p.direction_to(q)
  if n==Vector2.ZERO: n=Vector2.RIGHT
  if solid(b):
   if dir.dot(n)<-.45:
    var side = n.orthogonal()
    q+=side*step*(1 if dir.dot(side)>=0 else -1)
   q=b.p+b.p.direction_to(q)*radius
  else: q+=n*(radius-q.distance_to(b.p))*.33
 a.p=Fort.constrain(self,a,clamp_map(q))
 a.face=atan2(dir.x,dir.y)

func has(t,k):
 if indexing and k=="palace": return palaces[t]!=null and palaces[t].hp>0
 for b in u.values():
  if b.t==t and b.k==k and b.hp>0: return true
 return false

func note(a,msg):
 notices[a.id]=[msg,clock+2.5]

func order(a,i,p):
 if i<0 or i>=ORDERS.size(): return
 var t = a.t
 var k = ORDERS[i]
 var city = Fort.point(t,Fort.MUSTER+5.)
 var money = banks[t]
 var cost = COST[i]
 var resource = 1 if i>=6 else 0
 var extra = 20 if i in [5,8,9] else 0
 if money[resource]<cost or money[2]<extra:
  note(a,"Need more "+("stone" if money[2]<extra else ["gold","wood"][resource]))
  return
 if i==5 and not crowns[t].fort.ready: return note(a,"Develop your kingdom before training siege")
 if i in [1,2,5] and not has(t,"armory"): return note(a,"Build an armory first")
 if i in [3,4] and not has(t,"stable"): return note(a,"Build a stable first")
 if i in [4,5] and not has(t,"academy"): return note(a,"Build a university first")
 var town=crowns[t].town
 if i in [0,3,4]:
  if town.idle>0: town.idle-=1
  elif i==0 and not has(t,"villager"):
   # Recovery when the last food carrier falls. Reassign a troop first.
   var recruit=null
   for b in u.values():
    if Pop.resident(b,t) and not b.has("royal"):
     recruit=b
     break
   if recruit: recruit.hp=0
   elif Pop.census(self,t)>=Pop.capacity(self,t): return note(a,"Need water for a new settler")
  else: return note(a,"No idle residents   ·   Check food and water")
 if i>=6:
  var error=placement_error(t,i,p)
  if error!="": return note(a,error)
 elif i in [1,2,5]:
  var worker = null
  var queued=rallies[t].get(a.id,{}).get("worker",-1)
  for b in u.values():
   if b.k!="villager" or b.t!=t or b.hp<=0: continue
   if b.id==queued: continue
   if not worker: worker=b
   if b.cargo>0 or (u.has(b.job) and u[b.job].k=="farm"): continue
   if worker.cargo>0 or (u.has(worker.job) and u[worker.job].k=="farm") or not b.manual: worker=b
  if not worker: worker=u.get(queued)
  if not worker or worker.hp<=0: return note(a,"Train a villager first")
  p=Fort.point(t,Fort.MUSTER,((serial*7)%9)-4)
  worker.hp=0
 else: p=city+Vector2(5-10*t,((serial*7)%9)-4)
 money[resource]-=cost
 money[2]-=extra
 spawn(k,t,p)
 fx(p,p,Color.GOLD,2)

func gather(a,p,single):
 var field=Pop.field_at(self,a.t,p)
 var site=field if field else Vale.closest(self,p)
 if field: single=true
 var workers=[]
 for b in u.values():
  if b.hp>0 and b.k=="villager" and b.t==a.t: workers.append(b)
 if not site:
  note(a,"Aim at gold, a tree, stone or water")
  return false
 if not field and Vale.guarded(self,site):
  if single and site.rich:
   var reserve=Bots.reserve_for(self,workers,site)
   if reserve: return Bots.rally(self,a,site.p,reserve.id)
   note(a,"Need a free worker outside the farms")
   return false
  note(a,"Clear the camp or use Shift + Q")
  return false
 if workers.is_empty():
  note(a,"Train a villager first")
  return false
 var assigned=0
 var nearest=null
 for worker in workers:
  if not single:
   Bots.cancel_worker(self,a,worker.id)
   worker.job=site.id
   worker.manual=true
  if worker.job==site.id: assigned+=1
  elif not nearest or worker.p.distance_to(site.p)<nearest.p.distance_to(site.p): nearest=worker
 if single:
  if not nearest:
   note(a,"All workers already assigned here")
   return false
  Bots.cancel_worker(self,a,nearest.id)
  nearest.job=site.id
  nearest.manual=true
  assigned+=1
 note(a,"%s   ·   %d of %d workers"%["Farm" if field else Vale.RESOURCES[SITES.find(site.k)],assigned,workers.size()])
 return true

func command(id,i,p):
 if not u.has(id) or not p.is_finite() or winner>=0: return
 var a = u[id]
 p=clamp_map(p)
 if a.hp<=0: return
 if i==Bots.RALLY: return Bots.rally(self,a,p)
 if i==Bots.CALL: return Bots.assist(self,a)
 if i==13 and a.role==3:
  if a.blind>0 or a.cd[0]>0: return
  Bots.cancel_worker(self,a)
  var count=0
  for worker in u.values():
   if worker.k=="villager" and worker.t==a.t and worker.hp>0:
    Vale.auto_assign(self,worker)
    count+=1
  if count>0: a.cd[0]=TIMES[3][0]
  return note(a,"Auto gather   ·   %d workers"%count)
 if i==Pop.BUILD and a.role==3: return order(a,Pop.FIELD,p)
 if i==Fort.REINFORCE and a.role==3: return Fort.reinforce(self,a.t)
 if i==11:
  if a.recall>0: return interrupt(a)
  if not has(a.t,"palace"): return note(a,"Palace destroyed")
  if a.return_cd>0 or a.blind>0: return
  a.goal=a.p
  a.target=-1
  a.scope=false
  a.recall=RECALL_SECONDS
  return
 if i==10:
  interrupt(a)
  a.goal=Fort.constrain(self,a,p) if a.k=="king" else p
  a.target=-1
  if a.role==0:
   for b in u.values():
    if active(b) and b.t!=a.t and b.p.distance_to(p)<b.r+1 and seen(b.p,a.t): a.target=b.id
  return
 if i>=20 and i<30 and a.role==3: return order(a,i-20,p)
 if i in [5,6,7] and a.role!=3:
  if a.gold<60 or a.items.size()>=4: return note(a,"Need 60 gold and an open slot")
  a.gold-=60
  a.items.append(["Power","Vitality","Blast"][i-5])
  if i==5: a.power+=.20 if a.items.count("Power")==1 else .10
  if i==6:
   var gain=60 if a.items.count("Vitality")==1 else 35
   a.hp+=gain
   a.cap+=gain
  return
 if i==8 and a.role==1: return Shooter.buy_prism(self,a)
 if i in [8,9] and a.role in [0,2] and a.points>0:
  a.points-=1
  if i==8: a.power+=.07
  else:
   a.cap+=30
   a.hp+=30
  return
 var group_index=0
 var defend=false
 if a.role==3 and i>=30 and i<38:
  group_index=(i-30)%4
  defend=i>=34
  i=1
 var single=i==12 and a.role==3
 if single: i=0
 if i<0 or i>3 or a.cd[i]>0 or a.blind>0: return
 interrupt(a)
 var rad = a.items.count("Blast")*.85
 var q = Wizard.aim(self,a,p) if a.role==2 else a.p+(p-a.p).limit_length(18)
 match a.role:
  0: return Warrior.cast(self,a,i,q,rad)
  1:
   match i:
    0: windup(a,q,5+rad,120,.95)
    1: burst(a,q,6+rad,0,false,true)
    2: a.scope=not a.scope
    3: return Shooter.activate(self,a,p)
  2: return Wizard.cast(self,a,i,q,rad)
  3:
   match i:
    0:
     if not gather(a,p,single): return
    1:
     give_order(a.t,group_index,p,defend)
     note(a,Kingdoms.GROUPS[group_index]+("   ·   Guard position" if defend else "   ·   Advance"))
    2:
     give_order(a.t,0,Fort.point(a.t,Fort.MUSTER),true)
     Fort.call_home(self,a.t)
     a.goal=a.home
    3:
     if not Kingdoms.decree(self,a,p): return
 a.cd[i]=TIMES[a.role][i]

func blocked(a,b):
 for o in (obstacles if indexing else u.values()):
  if o.id==a.id or o.id==b.id or o.hp<=0 or (not indexing and not solid(o)): continue
  var q = Geometry2D.get_closest_point_to_segment(o.p,a.p,b.p)
  if q.distance_to(o.p)<o.r*.9: return true
 return false

func shoot(a):
 var start = Vector3(a.p.x,1.62,a.p.y)
 var dist = 55. if a.scope else 36.
 var target = null
 var head = false
 for b in u.values():
  if b.id==a.id or b.hp<=0 or b.k=="water": continue
  var h = 7 if b.k=="palace" else (4 if solid(b) or b.k=="treant" else (2.65 if b.id<8 else 1.8))
  var ray = Vector2(a.aim.x,a.aim.z)
  var along = (b.p-a.p).dot(ray)/maxf(.0001,ray.length_squared())
  var closest = start+a.aim*along
  var lateral = Vector2(closest.x,closest.z).distance_to(b.p)
  if b.k=="dragon": h=4.9
  if b.k=="whelp":
   var height=Dragon.height(b,clock)
   if absf(closest.y-height)>.72: continue
   h=height+.72
  if lateral>b.r: continue
  var entry = along-sqrt(maxf(0,b.r*b.r-lateral*lateral))/maxf(.01,ray.length())
  if entry<0 or entry>=dist or closest.y<0 or closest.y>h: continue
  dist=entry
  target=b
  head=b.k!="whelp" and not solid(b) and closest.y>h*.69
 var end = start+a.aim*dist
 fx(a.p,Vector2(end.x,end.z),Color.CYAN if "Power" in a.items else Color.YELLOW)
 if target and active(target) and target.t!=a.t:
  var before=target.hp
  hurt(a,target,(73 if a.scope else 21)*a.power*(2.25 if head else 1.))
  if target.hp<before or target.k not in ["dragon","whelp"]: Shooter.impact(self,a,target,before,head)
 a.wait=1.1 if a.scope else .17

# Computer rulers use the same prices, placement checks and prerequisites as players.
func govern(t):
 var king=u[3+t*4]
 if king.hp<=0 or not has(t,"palace"): return
 var race=crowns[t].race
 var sign_x=1-2*t
 var money=banks[t]
 var workers=0
 var farms=0
 var ally=null
 var need=0.
 for b in u.values():
  if b.t!=t or b.hp<=0: continue
  if b.k=="villager": workers+=1
  if b.k=="farm": farms+=1
  var missing=b.cap-b.hp
  if race==Kingdoms.Race.ELF and (b.k in BASES or b.k=="siege"): continue
  if race==Kingdoms.Race.DWARF and b.k in BASES: missing*=2
  if missing>need and b.k!="wall":
   need=missing
   ally=b
 if ally and need>60 and king.cd[3]<=0 and money[3]>=15+Pop.WATER_PER_PERSON*Pop.census(self,t):
  command(king.id,3,ally.p)
 if not has(t,"armory"):
  order(king,6,Vector2(-82*sign_x,-18*sign_x))
 elif not has(t,"academy") and money[1]>=100 and money[2]>=20:
  order(king,8,Vector2(-86*sign_x,14*sign_x))
 elif not has(t,"stable") and money[1]>=70 and race==0:
  order(king,7,Vector2(-86*sign_x,-14*sign_x))
 var f=crowns[t].fort
 if not f.reinforced and money[2]>=140 and money[0]>=120 and clock>360: Fort.reinforce(self,t)
 Pop.govern(self,t)
 var wave=int(clock/8)
 if workers<6+farms and money[0]>=20:
  var previous=serial
  order(king,0,Vector2.ZERO)
  if serial>previous: workers+=1
 if not has(t,"armory") or workers<4+farms or wave%2==1: return
 if not f.ready and wave%4!=0: return
 var preferred=[1,2,5][race]
 if f.ready and has(t,"academy") and money[2]>=20 and money[0]>=80 and (race==2 or wave%3==0):
  order(king,5,Vector2.ZERO)
 elif race==0 and wave%3==0 and has(t,"stable") and has(t,"academy") and money[0]>=60:
  order(king,4,Vector2.ZERO)
 elif race!=2 and money[0]>=COST[preferred]:
  order(king,preferred,Vector2.ZERO)
 elif money[0]>=35:
  order(king,2 if wave%2 else 1,Vector2.ZERO)

# Buy with earned gold only. Leave a player's inventory alone on disconnect.
func equip_bot(a):
 if a.claimed or a.hp<=0: return
 var build=[[6,5,7,6],[5,8,6,5],[5,6,7,5]][a.role]
 if a.items.size()<4:
  var item=build[a.items.size()]
  if a.gold>=(Shooter.PRISM_COST if item==8 else 60): command(a.id,item,a.p)
 if a.points>0: command(a.id,8 if a.level%2==0 else 9,a.p)

func tick(dt):
 if winner>=0: return
 clock+=dt
 for slot in [1,5]: Shooter.tick(self,u[slot])
 Dragon.update(self)
 resolve_strikes()
 update_shrine(dt)
 while not feed.is_empty() and feed.back()[2]<clock: feed.pop_back()
 if clock>=income:
  income+=2
  for bank in banks:
   for j in 3: bank[j]+= [3,2,1][j]
   if bank[3]<Pop.WATER_PER_PERSON: bank[3]+=1
 if clock>=development:
  development+=1.
  for t in 2:
   Pop.update(self,t)
   Fort.develop(self,t)
 if clock>=next_wave:
  next_wave+=8
  for t in 2:
   if not humans.has(t*4+3): govern(t)
   Fort.plan(self,t)
   for slot in range(4*t,4*t+3):
    if not humans.has(slot): equip_bot(u[slot])
 # Turn off the central road before the opening fight. Later rotations
 # start from the battlefield and need less travel time.
 var depart=shrine.opens-14
 var due=clock>=depart and shrine.owner<0
 for team in 2: Bots.plan(self,team,due and not crowns[team].fort.ready)
 # Vary initiative so one team does not always resolve attacks first.
 var turns=u.values()
 indexing=true
 for unit in turns: index_unit(unit)
 reverse_turn=not reverse_turn
 if reverse_turn: turns.reverse()
 for a in turns:
  if winner>=0: break
  if a.life>0:
   a.life-=dt
   if a.life<=0: a.hp=0
  if a.hp<=0:
   if a.id<8:
    a.respawn-=dt
    if a.respawn<=0 and a.role!=3:
     a.hp=a.cap
     a.p=a.home
     a.goal=a.p
     a.shield=3
   elif not a.k=="palace": u.erase(a.id)
   continue
  if a.k in SITES:
   Vale.refresh(self,a)
   continue
  for key in ["wait","shield","blind","boost","hit"]: a[key]=maxf(0,a[key]-dt)
  var hero = a.id<8
  var player = humans.has(a.id)
  if hero:
   if a.target>=0 and (not u.has(a.target) or not active(u[a.target]) or not seen(u[a.target].p,a.t)): a.target=-1
   if a.role==0 and a.expires<=clock: a.momentum=0
   a.return_cd=maxf(0,a.return_cd-dt)
   for j in 4: a.cd[j]=maxf(0,a.cd[j]-dt)
   a.mana=minf(100,a.mana+dt*4)
   a.hp=minf(a.cap,a.hp+dt*(10 if a.p.distance_to(a.home)<9 else 1.2))
   if channel(a,dt): continue
  if a.k in ["dragon","whelp"]:
   Dragon.tick(self,a,dt)
   continue
  if a.blind>0:
   if a.has("camp"): Guardians.cancel(self,a)
   continue
  var s = troop_stats(a)
  if s[3]==0: continue
  var speed = (5 if a.job==-2 else s[1])*(1.65 if a.boost>0 else 1.)
  if a.get("slow_until",0.)>clock: speed*=.6
  if speed>0: speed*=Vale.speed(a.p)
  if a.has("camp"):
   Guardians.tick(self,a,dt,speed)
   continue
  if player and a.role in [1,2]:
   if clock-a.stamp>.45:
    a.move=Vector2.ZERO
    a.fire=false
   walk(a,a.p+a.move,dt,speed)
   a.face=atan2(a.aim.x,a.aim.z)
   if a.role==1:
    if a.fire and a.wait<=0: shoot(a)
    continue
  var dest = a.home if a.t==2 else march[a.t]
  if a.job==-2: dest=Fort.point(1-a.t,Fort.KEEP)
  var group_index=Kingdoms.group(a.k)
  var guarding=false
  if group_index>0 and a.t<2 and a.job!=-2:
   dest=crowns[a.t].orders[group_index]
   guarding=crowns[a.t].guard[group_index]
   if guarding:
    var offset=Vector2.from_angle(a.id*2.4)*(1.+a.id%3)
    dest=clamp_map(dest+offset)
  if a.k=="king" or player: dest=a.goal
  var fort=crowns[a.t].fort if a.t<2 else null
  var runner=hero and not player and a.task==Bots.Task.SHRINE
  var escort=hero and not player and a.escort>=0
  if escort:
   var ally=u[a.escort]
   dest=ally.p+Vector2((1 if a.role==0 else -1)*(1-2*a.t)*2.,a.role-1)
  if runner: dest=shrine.p
  var rallying=hero and not player and a.task==Bots.Task.RALLY
  var mission=Bots.rally_order(self,a) if rallying else null
  if mission: dest=mission.p
  if hero and not player and a.role==2 and a.cd[0]<=0 and a.mana>=20:
   var injured=null
   var lowest=.7
   for id in range(a.t*4,a.t*4+4):
    var friend=u[id]
    if friend.hp>0 and friend.hp/friend.cap<lowest and friend.p.distance_to(a.p)<=18:
     lowest=friend.hp/friend.cap
     injured=friend
   if injured: command(a.id,0,injured.p)
  if a.k=="villager":
   Vale.work(self,a,dt,speed)
   continue
  var directed=group_index>0 and a.t<2 and humans.has(4*a.t+3) and a.job!=-2 and dest!=Fort.point(1-a.t,Fort.KEEP)
  var hunting=mission!=null and mission.dragon
  var raiding=false
  var clearing=mission!=null and mission.camp>=0
  if a.has("royal"):
   dest=a.home
   guarding=true
  elif hero and not player and a.role!=3 and not escort and not rallying:
   if fort.alarm>clock and (a.role==2 or fort.rally_home>clock):
    a.task=Bots.Task.DEFEND
    runner=false
    dest=Fort.point(a.t,Fort.FRONT+3. if fort.rally_home>clock else Fort.FRONT-2.)
    if a.p.distance_to(a.home)>30 and a.return_cd<=0 and a.recall<=0: command(a.id,11,a.home)
   elif Dragon.seeking(self,a.t):
    hunting=true
    runner=false
    a.task=Bots.Task.DRAGON
    dest=Dragon.DEN
   elif not runner and fort.focus>=0 and u.has(fort.focus):
    dest=u[fort.focus].p
    clearing=true
    a.task=Bots.Task.CLEAR
   elif not runner and fort.ready:
    raiding=true
    a.task=Bots.Task.RAID
    dest=Fort.point(1-a.t,81.)
   elif not runner: dest=Vector2(24*(1-2*a.t),0)
  elif a.t<2 and not hero and not directed and not guarding and not fort.ready:
   dest=Vector2(18*(1-2*a.t),0)
  var enemy = null
  var best = 999.
  var aggro = maxf(12,s[2])
  if a.t==2: aggro=7.
  if player: aggro=s[2]
  for b in opponents[a.t]:
   if b.hp<=0: continue
   var d = a.p.distance_to(b.p)-b.r
   if d>aggro and (not player or a.target!=b.id): continue
   if not Fort.permitted(self,a,b): continue
   if clearing and b.p.distance_to(dest)>10 and d>4: continue
   if a.has("royal") and not Fort.inside(a.t,b.p): continue
   if guarding and b.p.distance_to(dest)>maxf(7.,s[2]): continue
   if escort and b.p.distance_to(u[a.escort].p)>9.: continue
   if rallying and b.p.distance_to(dest)>(10. if clearing or hunting else 6.): continue
   if runner and b.p.distance_to(shrine.p)>SHRINE_RADIUS+1.: continue
   if b.k in ["dragon","whelp"]:
    if a.p.distance_to(Dragon.DEN)>Dragon.RADIUS: continue
   elif b.t==2 and not player and not clearing and d>4: continue
   if a.t==2 and b.p.distance_to(a.home)>9: continue
   if player and a.role==2 and (not a.fire or a.p.direction_to(b.p).dot(Vector2(a.aim.x,a.aim.z).normalized())<.88): continue
   var score = d+(3. if hero and not player and b.has("summoner") else 0.)-(25 if b.k=="king" else 0)-(30 if player and a.target==b.id else 0)
   if clearing and mission and b.get("camp",-1)==mission.camp: score-=16.
   if raiding and b.has("royal"): score-=20.
   if hunting and a.k=="shooter" and b.k=="whelp": score-=30.
   if score<best and s[2]>6 and d<s[2] and blocked(a,b): continue
   if score<best:
    best=score
    enemy=b
  if a.k=="siege" and fort.ready and not guarding and (not directed or dest.distance_to(Fort.point(1-a.t,Fort.KEEP))<5):
   enemy=palaces[1-a.t]
  var crossing=false
  if raiding and not Fort.inside(1-a.t,a.p):
   var gate=crowns[1-a.t].fort.gate
   if Fort.living(self,gate) and a.p.distance_to(u[gate].p)<16: enemy=u[gate]
   elif not Fort.living(self,gate):
    # Walk through the door while firing. Ranged heroes otherwise stop
    # outside forever when a defender or passing wave is in reach.
    var advance=a.p.x*(1-2*a.t)
    crossing=advance>0. or a.hp>a.cap*.5
    if advance<42.:
     # Move along the open shoulder of the road, away from the siege column.
     dest=Fort.point(1-a.t,47.,3.*(1-2*a.t))
    else:
     dest=Fort.point(1-a.t,Fort.FRONT+4. if absf(a.p.y)<1.8 else Fort.FRONT-3.)
  if enemy:
   var gap = a.p.distance_to(enemy.p)-enemy.r
   if hero and not player:
    if a.role==0:
     if gap<3 and (a.momentum==3 or a.hp<a.cap*.5 or solid(enemy)): command(a.id,0,enemy.p)
     if gap<4 and (a.hp<a.cap*.65 or a.lineage==Warrior.Race.ORC): command(a.id,2,a.p)
     if gap<3 and enemy.id<8: command(a.id,3,enemy.p)
     if not runner and not rallying and gap>5 and gap<Warrior.RUSH[a.lineage] and enemy.id<8:
      command(a.id,1,enemy.p)
      gap=a.p.distance_to(enemy.p)-enemy.r
    if enemy.hp<=0: continue
    if a.role==2:
     if a.cd[2]<=0 and a.mana>=60 and enemy.id<8:
      var site=Wizard.bot_site(self,a,enemy)
      if not site.is_empty(): command(a.id,2,site.p)
     if a.hp<a.cap*.55 and a.cd[0]<=0: command(a.id,0,a.p)
     else: command(a.id,1,enemy.p)
    if a.role==1:
     if gap<16: command(a.id,0,enemy.p)
     if a.cd[3]<=0 and gap<12 and a.hp<a.cap*.65:
      command(a.id,3,a.p+(a.p-enemy.p).normalized()*7.)
   if gap<=s[2] and a.wait<=0:
    var dir = enemy.p-a.p
    a.face=atan2(dir.x,dir.y)
    var before=enemy.hp
    if a.k=="wizard" and not solid(enemy) and a.mana<100:
     a.mana=minf(100,a.mana+Wizard.REFUND)
     a.refund_until=clock+.45
    hurt(a,enemy,s[3]*(a.power if hero else 1.)*(4 if a.k=="siege" and enemy.k in BASES else 1))
    if a.k=="shooter" and before>0: Shooter.impact(self,a,enemy,before,false)
    a.wait=s[4] if a.k!="shooter" else .45
    if a.k=="warrior":
     Warrior.hit(self,a,enemy)
     if a.frenzy>clock:
      a.wait*=.5
      if enemy.k not in BASES and enemy.k!="wall":
       a.hp=minf(a.cap,a.hp+(before-enemy.hp)*.25)
    fx(a.p,enemy.p,Color("ffc560") if a.t!=1 else Color("ff7465"))
   if (not player and (not runner or gap>s[2] or a.p.distance_to(shrine.p)<SHRINE_RADIUS)) or (a.role==0 and a.target==enemy.id):
    if not crossing and ((not escort and not rallying) or a.p.distance_to(dest)<4.):
     dest=enemy.p if gap>s[2] else a.p
  if hero and not player and a.role!=3:
   for strike in strikes:
    if u[strike.source].t==a.t or strike.ends-clock>strike.duration*.7: continue
    var away=strike.p.direction_to(a.p)
    if away==Vector2.ZERO: away=Vector2.RIGHT if a.t==0 else Vector2.LEFT
    if a.p.distance_to(strike.p)<strike.r+a.r+.2:
     dest=strike.p+away*(strike.r+a.r+.4)
     break
  if speed>0 and (not player or a.role in [0,3]): walk(a,dest,dt,speed)
 reset_index()
