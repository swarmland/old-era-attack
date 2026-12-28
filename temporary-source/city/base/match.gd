extends RefCounted
const Roster=preload("res://.tmp/city/base/roster.gd")
const Loadouts=preload("res://.tmp/city/base/loadouts.gd")
const Cmd=preload("res://.tmp/city/base/commands.gd")

const Dragon=preload("res://.tmp/city/base/dragon.gd")
var raid=Dragon.create()
const Pop=preload("res://.tmp/city/base/population.gd")
const Fort=preload("res://.tmp/city/base/stronghold.gd")
const Guardians=preload("res://.tmp/city/base/guardians.gd")
const Bots=preload("res://.tmp/city/base/bots.gd")
const Vale=preload("res://.tmp/city/base/vale.gd")
const Wizard=preload("res://.tmp/city/base/wizard.gd")
const Warrior=preload("res://.tmp/city/base/warrior.gd")
const Shooter=preload("res://.tmp/city/base/shooter.gd")
const Kingdoms=preload("res://.tmp/city/base/kingdoms.gd")
var crowns=[Kingdoms.create(0),Kingdoms.create(1)]

func claim_crown(team,race):
 if team not in [0,1] or race<0 or race>=Loadouts.count(Roster.KING) or crowns[team].locked: return false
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

const ROLES=Roster.ROLES
const SITES = ["gold","tree","mountain","water"]
const BASES = ["palace","tower","armory","stable","academy","farm"]
const ORDERS = ["villager","soldier","archer","scout","cavalry","siege","armory","stable","academy","tower","farm"]
const COST = [20,30,35,25,60,80,65,70,100,55,45]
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
 for id in Roster.SIZE:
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
 u[Roster.king(team)].captures+=1
 banks[team][0]+=50
 banks[team][3]+=15
 for id in Roster.heroes(team): u[id].gold+=20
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
 if a.id>=Roster.SIZE or a.id==b.id or b.id>=Roster.SIZE: return
 if not support.has(b.id): support[b.id]={}
 support[b.id][a.id]=clock+6.

func bounty(a):
 return clampi(a.streak-2,0,3)*STREAK_GOLD

func credit(a,b):
 if b.k=="wall": return
 var hero=b.id<Roster.SIZE
 var bonus=bounty(b) if hero else 0
 if hero:
  b.streak=0
  b.deaths+=1
  if a.id<Roster.SIZE: a.kills+=1
 # Temporary troops cost no training gold. Keep their bounty below a trained unit.
 var temporary=b.life>0
 var gold=45+bonus if hero else (11 if temporary else 22)
 if a.t in [0,1]: banks[a.t][0]+=4 if temporary else 8
 if a.id<Roster.SIZE and a.role!=3:
  if hero: a.streak+=1
  reward(a,gold,50 if hero else (10 if temporary else 20))
 elif a.k=="king": banks[a.t][0]+=gold
 if not hero: return
 if bonus>0 and a.id<Roster.SIZE: note(a,"Shutdown   +%d bonus gold"%bonus)
 var team=1-b.t
 announce("%s %s defeated"%[Roster.TEAMS[b.t],b.k],team)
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
 if serial<Roster.SIZE:
  a.merge({task=Bots.Task.GOVERN if Roster.role(serial)==Roster.KING else Bots.Task.ADVANCE,
   escort=-1,escort_end=0.,call_ready=0.,role=Roster.role(serial),kills=0,deaths=0,assists=0,captures=0,
   streak=0,cd=[0.,0.,0.,0.],gold=80,xp=0,level=1,mana=100.,power=1.,items=[],scope=false,move=Vector2.ZERO,aim=Vector3.RIGHT,fire=false,stamp=0.,respawn=0.,
   points=0,recall=0.,return_cd=0.})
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
  for i in Roster.TEAM_SIZE:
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
 if b.id<Roster.SIZE:
  interrupt(b)
  if a.id<Roster.SIZE:
   if not contributors.has(b.id): contributors[b.id]={}
   contributors[b.id][a.id]=clock+6.
 if b.hp>0: return
 fx(b.p,b.p,Color("ff754a"),2.)
 if b.id<Roster.SIZE:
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
   note(u[Roster.king(a.t)],"Rich "+Vale.RESOURCES[SITES.find(site.k)]+" cleared   ·   Q to gather")
 if b.k=="dragon": return Dragon.victory(self,a.t)
 if b.k=="whelp":
  raid.brood.erase(b.id)
  return
 if b.has("gate"): announce(Roster.TEAMS[b.t]+" gate breached",a.t)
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
  if b.has("gate") and a.t==b.t and a.id<Roster.SIZE: continue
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

# All input paths, including remote players and bots, use the same dispatch.
func command(id:int,action:int,p:Vector2):
 if not Roster.valid(id) or not p.is_finite() or winner>=0: return
 var a=u[id]
 if a.hp<=0: return
 p=clamp_map(p)
 match action:
  Cmd.RALLY: return Bots.rally(self,a,p)
  Cmd.BACKUP: return Bots.assist(self,a)
  Cmd.RECALL: return recall(a)
  Cmd.MOVE: return move_order(a,p)
 if a.role==3:
  if action==Cmd.AUTO_GATHER: return auto_gather(a)
  if action==Cmd.REINFORCE: return Fort.reinforce(self,a.t)
  var index=Cmd.production_index(action)
  if index>=0: return order(a,index,p)
  if Cmd.is_march(action):
   var defend=action>=Cmd.DEFEND
   var group=action-(Cmd.DEFEND if defend else Cmd.ADVANCE)
   return cast(a,Cmd.SECONDARY,p,group,defend)
  if action==Cmd.GATHER_ONE: return cast(a,Cmd.PRIMARY,p,0,false,true)
 elif action>=Cmd.POWER and action<=Cmd.FORTITUDE:
  return purchase(a,action)
 if action>=Cmd.PRIMARY and action<=Cmd.ULTIMATE: return cast(a,action,p)

func auto_gather(a):
 if a.blind>0 or a.cd[0]>0: return
 Bots.cancel_worker(self,a)
 var count=0
 for worker in u.values():
  if worker.k=="villager" and worker.t==a.t and worker.hp>0:
   Vale.auto_assign(self,worker)
   count+=1
 if count>0: a.cd[0]=Loadouts.KING_TIMES[0]
 return note(a,"Auto gather   ·   %d workers"%count)

func recall(a):
 if a.recall>0: return interrupt(a)
 if not has(a.t,"palace"): return note(a,"Palace destroyed")
 if a.return_cd>0 or a.blind>0: return
 a.goal=a.p
 a.target=-1
 a.scope=false
 a.recall=RECALL_SECONDS
 return

func move_order(a,p):
 interrupt(a)
 a.goal=Fort.constrain(self,a,p) if a.k=="king" else p
 a.target=-1
 if a.role==0:
  for b in u.values():
   if active(b) and b.t!=a.t and b.p.distance_to(p)<b.r+1 and seen(b.p,a.t): a.target=b.id
 return

func purchase(a,i):
 if i in [Cmd.POWER,Cmd.VITALITY,Cmd.BLAST]:
  if a.gold<Cmd.ITEM_COST or a.items.size()>=Cmd.ITEM_LIMIT: return note(a,"Need 60 gold and an open slot")
  a.gold-=Cmd.ITEM_COST
  a.items.append(Cmd.ITEMS[i-Cmd.POWER])
  if i==Cmd.POWER: a.power+=.20 if a.items.count("Power")==1 else .10
  if i==Cmd.VITALITY:
   var gain=60 if a.items.count("Vitality")==1 else 35
   a.hp+=gain
   a.cap+=gain
  return
 if i==Cmd.PRISM and a.role==1: return Shooter.buy_prism(self,a)
 if i in [Cmd.STRENGTH,Cmd.FORTITUDE] and a.role in [0,2] and a.points>0:
  a.points-=1
  if i==Cmd.STRENGTH: a.power+=.07
  else:
   a.cap+=30
   a.hp+=30
  return

func cast(a,i,p,group_index=0,defend=false,single=false):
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
 a.cd[i]=Loadouts.cooldown(a.role,Loadouts.lineage(self,a),i)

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
  var h = 7 if b.k=="palace" else (4 if solid(b) or b.k=="treant" else (2.65 if b.id<Roster.SIZE else 1.8))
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
 var king=u[Roster.king(t)]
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
  if race==Roster.Race.ELF and (b.k in BASES or b.k=="siege"): continue
  if race==Roster.Race.DWARF and b.k in BASES: missing*=2
  if missing>need and b.k!="wall":
   need=missing
   ally=b
 if ally and need>60 and king.cd[3]<=0 and money[3]>=Kingdoms.WATER+Pop.WATER_PER_PERSON*Pop.census(self,t):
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
 var build=Cmd.BOT_BUILDS[a.role]
 if a.items.size()<Cmd.ITEM_LIMIT:
  var item=build[a.items.size()]
  if a.gold>=(Shooter.PRISM_COST if item==Cmd.PRISM else Cmd.ITEM_COST): command(a.id,item,a.p)
 if a.points>0: command(a.id,Cmd.STRENGTH if a.level%2==0 else Cmd.FORTITUDE,a.p)

func tick(dt):
 if winner>=0: return
 clock+=dt
 for slot in [1,5]: Shooter.tick(self,u[slot])
 Dragon.update(self)
 resolve_strikes()
 update_shrine(dt)
 while not feed.is_empty() and feed.back()[2]<clock: feed.pop_back()
 update_economy()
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
  tick_unit(a,dt)
 reset_index()

func update_economy():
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
   if not humans.has(Roster.king(t)): govern(t)
   Fort.plan(self,t)
   for slot in Roster.heroes(t):
    if not humans.has(slot): equip_bot(u[slot])

func update_hero(a,dt):
 if a.target>=0 and (not u.has(a.target) or not active(u[a.target]) or not seen(u[a.target].p,a.t)): a.target=-1
 if a.role==0 and a.expires<=clock: a.momentum=0
 a.return_cd=maxf(0,a.return_cd-dt)
 for j in 4: a.cd[j]=maxf(0,a.cd[j]-dt)
 a.mana=minf(100,a.mana+dt*4)
 a.hp=minf(a.cap,a.hp+dt*(10 if a.p.distance_to(a.home)<9 else 1.2))
 return channel(a,dt)

func tick_unit(a,dt):
 if a.life>0:
  a.life-=dt
  if a.life<=0: a.hp=0
 if a.hp<=0:
  if a.id<Roster.SIZE:
   a.respawn-=dt
   if a.respawn<=0 and a.role!=3:
    a.hp=a.cap
    a.p=a.home
    a.goal=a.p
    a.shield=3
  elif not a.k=="palace": u.erase(a.id)
  return
 if a.k in SITES:
  Vale.refresh(self,a)
  return
 for key in ["wait","shield","blind","boost","hit"]: a[key]=maxf(0,a[key]-dt)
 var hero = a.id<Roster.SIZE
 var player = humans.has(a.id)
 if hero and update_hero(a,dt): return
 if a.k in ["dragon","whelp"]:
  Dragon.tick(self,a,dt)
  return
 if a.blind>0:
  if a.has("camp"): Guardians.cancel(self,a)
  return
 var stats = troop_stats(a)
 if stats[3]==0: return
 var speed = (5 if a.job==-2 else stats[1])*(1.65 if a.boost>0 else 1.)
 if a.get("slow_until",0.)>clock: speed*=.6
 if speed>0: speed*=Vale.speed(a.p)
 if a.has("camp"):
  Guardians.tick(self,a,dt,speed)
  return
 if player and a.role in [1,2]:
  if clock-a.stamp>.45:
   a.move=Vector2.ZERO
   a.fire=false
  walk(a,a.p+a.move,dt,speed)
  a.face=atan2(a.aim.x,a.aim.z)
  if a.role==1:
   if a.fire and a.wait<=0: shoot(a)
   return
 if a.k=="villager":
  Vale.work(self,a,dt,speed)
  return
 if hero and not player and a.role==2 and a.cd[0]<=0 and a.mana>=Wizard.COST:
  heal_lowest_ally(a)
 var plan=plan_turn(a,hero,player)
 var enemy=select_target(a,stats,plan,hero,player)
 if plan.raiding: enemy=approach_gate(a,plan,enemy)
 if enemy:
  var gap=a.p.distance_to(enemy.p)-enemy.r
  if hero and not player:
   gap=use_bot_skills(a,enemy,gap,plan)
   if a.role==0 and enemy.hp<=0: return
  if gap<=stats[2] and a.wait<=0: basic_attack(a,enemy,stats,hero)
  if (not player and (not plan.runner or gap>stats[2] or a.p.distance_to(shrine.p)<SHRINE_RADIUS)) or (a.role==0 and a.target==enemy.id):
   if not plan.crossing and ((not plan.escort and not plan.rallying) or a.p.distance_to(plan.destination)<4.):
    plan.destination=enemy.p if gap>stats[2] else a.p
 if hero and not player and a.role!=3:
  plan.destination=avoid_strikes(a,plan.destination)
 if speed>0 and (not player or a.role in [0,3]): walk(a,plan.destination,dt,speed)

func heal_lowest_ally(a):
 var injured=null
 var lowest=.7
 for id in Roster.members(a.t):
  var friend=u[id]
  if friend.hp>0 and friend.hp/friend.cap<lowest and friend.p.distance_to(a.p)<=18:
   lowest=friend.hp/friend.cap
   injured=friend
 if injured: command(a.id,0,injured.p)

# Tactical decisions last one turn. They never enter the replicated unit state.
class TurnPlan:
 var destination:Vector2
 var guarding=false
 var directed=false
 var runner=false
 var escort=false
 var rallying=false
 var mission
 var hunting=false
 var raiding=false
 var clearing=false
 var crossing=false

func plan_turn(a,hero:bool,player:bool) -> TurnPlan:
 var plan=TurnPlan.new()
 plan.destination = a.home if a.t==2 else crowns[a.t].orders[0]
 if a.job==-2: plan.destination=Fort.point(1-a.t,Fort.KEEP)
 var group_index=Kingdoms.group(a.k)
 if group_index>0 and a.t<2 and a.job!=-2:
  plan.destination=crowns[a.t].orders[group_index]
  plan.guarding=crowns[a.t].guard[group_index]
  if plan.guarding:
   var offset=Vector2.from_angle(a.id*2.4)*(1.+a.id%3)
   plan.destination=clamp_map(plan.destination+offset)
 if a.k=="king" or player: plan.destination=a.goal
 var fort=crowns[a.t].fort if a.t<2 else null
 plan.runner=hero and not player and a.task==Bots.Task.SHRINE
 plan.escort=hero and not player and a.escort>=0
 if plan.escort:
  var ally=u[a.escort]
  plan.destination=ally.p+Vector2((1 if a.role==0 else -1)*(1-2*a.t)*2.,a.role-1)
 if plan.runner: plan.destination=shrine.p
 plan.rallying=hero and not player and a.task==Bots.Task.RALLY
 plan.mission=Bots.rally_order(self,a) if plan.rallying else null
 if plan.mission: plan.destination=plan.mission.p
 plan.directed=group_index>0 and a.t<2 and humans.has(Roster.king(a.t)) and a.job!=-2 and plan.destination!=Fort.point(1-a.t,Fort.KEEP)
 plan.hunting=plan.mission!=null and plan.mission.dragon
 plan.clearing=plan.mission!=null and plan.mission.camp>=0
 if a.has("royal"):
  plan.destination=a.home
  plan.guarding=true
 elif hero and not player and a.role!=3 and not plan.escort and not plan.rallying:
  if fort.alarm>clock and (a.role==2 or fort.rally_home>clock):
   a.task=Bots.Task.DEFEND
   plan.runner=false
   plan.destination=Fort.point(a.t,Fort.FRONT+3. if fort.rally_home>clock else Fort.FRONT-2.)
   if a.p.distance_to(a.home)>30 and a.return_cd<=0 and a.recall<=0: command(a.id,Cmd.RECALL,a.home)
  elif Dragon.seeking(self,a.t):
   plan.hunting=true
   plan.runner=false
   a.task=Bots.Task.DRAGON
   plan.destination=Dragon.DEN
  elif not plan.runner and fort.focus>=0 and u.has(fort.focus):
   plan.destination=u[fort.focus].p
   plan.clearing=true
   a.task=Bots.Task.CLEAR
  elif not plan.runner and fort.ready:
   plan.raiding=true
   a.task=Bots.Task.RAID
   plan.destination=Fort.point(1-a.t,81.)
  elif not plan.runner: plan.destination=Vector2(24*(1-2*a.t),0)
 elif a.t<2 and not hero and not plan.directed and not plan.guarding and not fort.ready:
  plan.destination=Vector2(18*(1-2*a.t),0)
 return plan

# Keep spawn-order tie breaking. Only test sight lines for candidates
# that beat the current score.
func select_target(a,stats,plan:TurnPlan,hero:bool,player:bool):
 var enemy = null
 var best = 999.
 var aggro = maxf(12,stats[2])
 if a.t==2: aggro=7.
 if player: aggro=stats[2]
 for b in opponents[a.t]:
  if b.hp<=0: continue
  var d = a.p.distance_to(b.p)-b.r
  if d>aggro and (not player or a.target!=b.id): continue
  if not Fort.permitted(self,a,b): continue
  if plan.clearing and b.p.distance_to(plan.destination)>10 and d>4: continue
  if a.has("royal") and not Fort.inside(a.t,b.p): continue
  if plan.guarding and b.p.distance_to(plan.destination)>maxf(7.,stats[2]): continue
  if plan.escort and b.p.distance_to(u[a.escort].p)>9.: continue
  if plan.rallying and b.p.distance_to(plan.destination)>(10. if plan.clearing or plan.hunting else 6.): continue
  if plan.runner and b.p.distance_to(shrine.p)>SHRINE_RADIUS+1.: continue
  if b.k in ["dragon","whelp"]:
   if a.p.distance_to(Dragon.DEN)>Dragon.RADIUS: continue
  elif b.t==2 and not player and not plan.clearing and d>4: continue
  if a.t==2 and b.p.distance_to(a.home)>9: continue
  if player and a.role==2 and (not a.fire or a.p.direction_to(b.p).dot(Vector2(a.aim.x,a.aim.z).normalized())<.88): continue
  var score = d+(3. if hero and not player and b.has("summoner") else 0.)-(25 if b.k=="king" else 0)-(30 if player and a.target==b.id else 0)
  if plan.clearing and plan.mission and b.get("camp",-1)==plan.mission.camp: score-=16.
  if plan.raiding and b.has("royal"): score-=20.
  if plan.hunting and a.k=="shooter" and b.k=="whelp": score-=30.
  if score<best and stats[2]>6 and d<stats[2] and blocked(a,b): continue
  if score<best:
   best=score
   enemy=b
 if a.k=="siege" and crowns[a.t].fort.ready and not plan.guarding and (not plan.directed or plan.destination.distance_to(Fort.point(1-a.t,Fort.KEEP))<5):
  enemy=palaces[1-a.t]
 return enemy

func approach_gate(a,plan:TurnPlan,enemy):
 if not Fort.inside(1-a.t,a.p):
  var gate=crowns[1-a.t].fort.gate
  if Fort.living(self,gate) and a.p.distance_to(u[gate].p)<16: enemy=u[gate]
  elif not Fort.living(self,gate):
   # Walk through the door while firing. Ranged heroes otherwise stop
   # outside forever when a defender or passing wave is in reach.
   var advance=a.p.x*(1-2*a.t)
   plan.crossing=advance>0. or a.hp>a.cap*.5
   if advance<42.:
    # Move along the open shoulder of the road, away from the siege column.
    plan.destination=Fort.point(1-a.t,47.,3.*(1-2*a.t))
   else:
    plan.destination=Fort.point(1-a.t,Fort.FRONT+4. if absf(a.p.y)<1.8 else Fort.FRONT-3.)
 return enemy

func use_bot_skills(a,enemy,gap,plan:TurnPlan):
 if a.role==0:
  if gap<3 and (a.momentum==3 or a.hp<a.cap*.5 or solid(enemy)): command(a.id,0,enemy.p)
  if gap<4 and (a.hp<a.cap*.65 or a.lineage==Roster.Race.ORC): command(a.id,2,a.p)
  if gap<3 and enemy.id<Roster.SIZE: command(a.id,3,enemy.p)
  if not plan.runner and not plan.rallying and gap>5 and gap<Warrior.RUSH[a.lineage] and enemy.id<Roster.SIZE:
   command(a.id,1,enemy.p)
   gap=a.p.distance_to(enemy.p)-enemy.r
 if enemy.hp<=0: return gap
 if a.role==2:
  if a.cd[2]<=0 and a.mana>=3*Wizard.COST and enemy.id<Roster.SIZE:
   var site=Wizard.bot_site(self,a,enemy)
   if not site.is_empty(): command(a.id,2,site.p)
  if a.hp<a.cap*.55 and a.cd[0]<=0: command(a.id,0,a.p)
  else: command(a.id,1,enemy.p)
 if a.role==1:
  if gap<16: command(a.id,0,enemy.p)
  if a.cd[3]<=0 and gap<12 and a.hp<a.cap*.65:
   command(a.id,3,a.p+(a.p-enemy.p).normalized()*7.)
 return gap

func basic_attack(a,enemy,stats,hero:bool):
 var dir = enemy.p-a.p
 a.face=atan2(dir.x,dir.y)
 var before=enemy.hp
 if a.k=="wizard" and not solid(enemy) and a.mana<100:
  a.mana=minf(100,a.mana+Wizard.REFUND)
  a.refund_until=clock+.45
 hurt(a,enemy,stats[3]*(a.power if hero else 1.)*(4 if a.k=="siege" and enemy.k in BASES else 1))
 if a.k=="shooter" and before>0: Shooter.impact(self,a,enemy,before,false)
 a.wait=stats[4] if a.k!="shooter" else .45
 if a.k=="warrior":
  Warrior.hit(self,a,enemy)
  if a.frenzy>clock:
   a.wait*=.5
   if enemy.k not in BASES and enemy.k!="wall":
    a.hp=minf(a.cap,a.hp+(before-enemy.hp)*.25)
 fx(a.p,enemy.p,Color("ffc560") if a.t!=1 else Color("ff7465"))

func avoid_strikes(a,dest:Vector2) -> Vector2:
 for strike in strikes:
  if u[strike.source].t==a.t or strike.ends-clock>strike.duration*.7: continue
  var away=strike.p.direction_to(a.p)
  if away==Vector2.ZERO: away=Vector2.RIGHT if a.t==0 else Vector2.LEFT
  if a.p.distance_to(strike.p)<strike.r+a.r+.2:
   return strike.p+away*(strike.r+a.r+.4)
 return dest
