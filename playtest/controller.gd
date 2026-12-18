extends RefCounted
const C=preload("res://sim/commands.gd")
const P=preload("res://sim/production.gd")
var locations={
 "spring":Vector2(-438,15),"gold":Vector2(-475,-6),"wood":Vector2(-426,-44),"stone":Vector2(-373,-60),
 "plain":Vector2(-181,149),"grove":Vector2(-120,91),"quarry":Vector2(-81,164),"lake":Vector2(-35,193),
 "mid":Vector2.ZERO,"shrine":Vector2(0,-15),"dragon":Vector2(0,-46),"home":Vector2(-395,240),
 "gate":Vector2(401,-240),"court":Vector2(407,-240),"king":Vector2(408,-240)}
const BUILD={"academy":[28,-413,254],"stable":[27,-413,226],"armory":[26,-409,222]}
const TROOPS={"soldier":21,"archer":22,"scout":23,"cavalry":24,"siege":25}
var view=preload("res://net/team_view.gd").new()
var orders=[]
var clear={}
var stage=[0,0,0]
var intent=["","","",""]
var training=0
var navigation=preload("res://sim/navigation.gd").new()
var last=Vector2.INF
var destination=Vector2.ZERO
var counters=[0,0,0,0]

# Model responses are data. Never execute instructions or permit arbitrary
# actions through the drop folder. Reject the entire turn before applying it.
func valid(batch):
 if not batch is Array or batch.size()!=4: return false
 for id in 4:
  var o=batch[id]
  if not o is Dictionary or not o.get("reason") is String: return false
  if id==3:
   if not integer(o.get("workers"),4,24) or not integer(o.get("farms"),1,10): return false
   if not o.get("reinforce") is bool: return false
   for field in ["orders","sites","build","train"]:
    if not o.get(field) is Array or o[field].size()>32: return false
   if o.orders.size()!=3: return false
   for key in o.orders+o.sites:
    if not locations.has(key): return false
   for unit in o.train:
    if not TROOPS.has(unit): return false
   for building in o.build:
    if not BUILD.has(building): return false
   continue
  if not o.get("route") is Array or not o.route or o.route.size()>32: return false
  for key in o.route:
   if not locations.has(key): return false
  if o.get("focus") not in ["support","hero","closest","siege"]: return false
  for flag in ["raid","push","defend"]:
   if not o.get(flag) is bool: return false
  if not fraction(o.get("recall")) or not fraction(o.get("heal",.7)): return false
  if not number(o.get("leash")) or o.leash<0 or o.leash>36: return false
  if not o.get("items") is Array or o.items.size()>4: return false
  for item in o.items:
   if not integer(item,5,8 if id==1 else 7): return false
  if not integer(o.get("tonic",0),0,2): return false
  if id==1:
   if not integer(o.get("weapon"),0,1): return false
  else:
   if not integer(o.get("talent"),8,9) or not o.get("skills") is Array or o.skills.size()>7: return false
   for skill_id in o.skills:
    if not integer(skill_id,0,3) and not (id==2 and integer(skill_id,17,19)): return false
 return true

static func number(x):
 return (x is int or x is float) and is_finite(x)

static func integer(x,low,high):
 return number(x) and x>=low and x<=high and x==int(x)

static func fraction(x):
 return number(x) and x>=0 and x<=1

func accept(batch):
 orders=batch
 stage=[0,0,0]
 training=0

func issue(m,id,action,p=Vector2.ZERO):
 if C.allowed(id,action):
  counters[id]+=1
  m.command(id,action,p)

func update(m,tick):
 locations["shrine"]=m.shrine.p
 if tick%4:
  var shooter=m.u[1]
  if shooter.hp>0 and shooter.move!=Vector2.ZERO: steer(m,shooter,destination)
  return
 var team=view.build(m,0,[])
 var visible=[]
 for b in team.u.values():
  if b.t!=0 and b.hp>0 and b.k not in m.SITES: visible.append(b)
 if tick%20==0:
  for key in locations:
   var p=locations[key]
   if key in clear or not view.sight.contains(p): continue
   var site=m.Vale.closest(m,p)
   if site and site.rich and not m.Vale.guarded(m,site): clear[key]=site.id
 if tick%80==0: govern(m,tick)
 for id in 3:
  var a=m.u[id]
  if a.hp<=0 or a.recall>0: continue
  var o=orders[id]
  if tick%20==0:
   if a.points and id!=1:
    var choice=m.Progress.bot_talent(a)
    issue(m,id,choice if choice>=C.TRAIN_SKILL else int(o.talent))
   var saving=id==1 and not m.Gear.owned(a,int(o.weapon))
   if not saving and a.gold>=60 and a.items.size()<mini(4,o.items.size()): issue(m,id,int(o.items[a.items.size()]))
   if o.has("tonic") and m.Tonics.unlocked(a) and m.clock>=a.tonic_ready and a.gold>=m.Tonics.PRICE:
    issue(m,id,C.EMBER_TONIC+int(o.tonic))
  if id==2 and a.spell:
   if a.spell.has("charge") and a.spell.ticks>=10: issue(m,2,0,a.p)
   continue
  var goal=objective(m,a,o)
  if (a.hp<a.cap*o.recall or goal=="home") and a.p.distance_to(a.home)>40 and a.return_cd<=0:
   if id==1: input(m,a,Vector2.ZERO,null)
   issue(m,id,C.RECALL)
   continue
  var p=locations[goal]
  var enemy=pick(m,a,o,visible,goal)
  var gap=a.p.distance_to(enemy.p)-enemy.r if enemy else INF
  if id==1:
   var slot=int(o.weapon)
   if not m.Gear.owned(a,slot) and a.gold>=m.Gear.PRICE[slot]: issue(m,id,C.BUY_GUN+slot)
   if not m.Gear.owned(a,slot): slot=m.Gear.PISTOL
   if m.Gear.home(a):
    for i in [4,0,1]:
     var cost=m.Gear.price(a,C.SUPPLY+i)
     if cost>=0 and a.gold>=cost and m.Gear.stock(a,i)<=m.Gear.CAPACITY[i]: issue(m,id,C.SUPPLY+i)
   if m.Gear.stock(a,slot)==0: slot=0 if m.Gear.stock(a,0)>0 else 4
   if m.Gear.stock(a,slot)==0 and not m.Gear.home(a):
    input(m,a,Vector2.ZERO,null)
    if a.return_cd<=0: issue(m,id,C.RECALL)
    continue
   if a.weapon!=slot: issue(m,id,C.SELECT+slot)
   var walk=p
   if enemy: walk=a.p if gap<m.Gear.RANGE[a.weapon]-3 and not m.blocked(a,enemy) else enemy.p
   input(m,a,walk-a.p,enemy)
  else:
   var aim=enemy.p if enemy else p
   if (enemy and a.target!=enemy.id) or (not enemy and (a.goal!=p or a.target>=0)): issue(m,id,C.MOVE,aim)
   for slot in o.skills:
    if skill(m,a,int(slot),o,enemy,gap): break

func objective(m,a,o):
 var id=a.id
 var f=m.crowns[0].fort
 var route=o.route
 while stage[id]+1<route.size():
  var key=route[stage[id]]
  if not clear.has(key) and not (key in ["shrine","mid","home","dragon","gate","court","king"] and a.p.distance_to(locations[key])<4.): break
  stage[id]+=1
 var goal=route[stage[id]]
 if o.raid and m.Dragon.awake(m): goal="dragon"
 if o.push and f.ready: goal="gate" if m.Fort.living(m,m.crowns[1].fort.gate) else "king"
 if o.defend and f.alarm>m.clock: goal="home"
 intent[id]=goal
 return goal

func pick(m,a,o,visible,goal):
 var chosen=null
 var score=INF
 if goal=="dragon" and a.p.distance_to(m.Dragon.DEN)>m.Dragon.RADIUS: return null
 for b in visible:
  var gap=a.p.distance_to(b.p)-b.r
  if b.k=="palace" or not m.Fort.permitted(m,a,b): continue
  if b.k in ["dragon","whelp"] and goal!="dragon": continue
  var objective_unit=b.p.distance_to(locations[goal])<10.
  if gap>maxf(o.leash,18. if objective_unit else 0.): continue
  if goal in ["gate","king"] and not objective_unit and gap>4.: continue
  var cost=gap- (10. if objective_unit else 0.)
  if (o.focus=="hero" and b.id<8) or (o.focus=="support" and b.k=="wizard") or (o.focus=="siege" and b.k=="siege"): cost-=12.
  if b.k=="king" or b.has("gate"): cost-=30.
  if b.k=="whelp" and a.id==1: cost-=30.
  if cost<score:
   score=cost
   chosen=b
 return chosen

func skill(m,a,slot,o,enemy,gap):
 var index=slot-16 if slot>=17 else slot
 if index<0 or index>3 or not m.Progress.rank(a,index): return false
 if a.id==2 and m.Arcana.human(a) and slot in [0,2,3]:
  if slot==0 and m.Arcana.orb_ready(a,m.clock): issue(m,2,0,a.p)
  elif enemy and gap<=18. and a.cd[slot]<=0 and (slot!=0 or gap>6.): issue(m,2,slot,enemy.p)
  return not a.spell.is_empty()
 if a.cd[index]>0: return false
 if a.id==0:
  if m.solid(enemy) or a.dance_until>m.clock: return false
  if m.Warrior.front(a):
   if gap>[m.Warrior.CRY_RANGE[m.Warrior.cry_index(a)],5.,15.,4.][slot]: return false
  elif gap>[9.,20.,10.,6.][slot] or (slot==2 and gap<4.): return false
  issue(m,0,slot,enemy.p)
  return true
 if slot==2 and m.Wizard.Forest.elf(a):
  if m.Wizard.Forest.sanctuary(m,a.p): issue(m,2,2,a.p)
  return not a.spell.is_empty()
 if a.mana<20: return false
 if slot==0:
  var low=o.get("heal",.7)
  var ally=null
  for id in 4:
   var b=m.u[id]
   if b.hp>0 and b.hp/b.cap<low and b.p.distance_to(a.p)<18:
    low=b.hp/b.cap
    ally=b
  if ally: issue(m,2,0,ally.p)
 elif slot==18:
  if m.Wizard.afflicted(m,a): issue(m,2,slot,a.p)
 elif gap<=(6 if slot==17 else 17):
  if slot==2:
   var site=m.Wizard.bot_site(m,a,enemy)
   if site: issue(m,2,2,site.p)
  elif slot==3:
   var point=m.Wizard.aim(m,a,enemy.p)
   if a.lineage==m.Roster.Race.DWARF: point=m.Wizard.aim(m,a,point+a.p.direction_to(point)*3.)
   if m.Wizard.Forest.elf(a):
    if m.Wizard.Forest.forest(m,point): issue(m,2,slot,point)
   elif m.Wizard.layout(m,a,point,true).any(func(piece):return piece.free): issue(m,2,slot,point)
  else: issue(m,2,slot,enemy.p)
 return not a.spell.is_empty()

func steer(m,a,target):
 a.stamp=m.clock
 a.move=Vector2.ZERO
 if a.p.distance_to(target)>1.:
  navigation.begin_turn()
  if a.p==last and not navigation.routes.has(a.id): navigation.plan(m,a,target)
  var q=navigation.waypoint(m,a,target)
  a.move=a.p.direction_to(q)
 last=a.p

func input(m,a,delta,enemy):
 destination=a.p+delta
 steer(m,a,destination)
 a.fire=enemy!=null and not m.blocked(a,enemy)
 if enemy:
  var d=enemy.p-a.p
  var y=m.Dragon.height(enemy,m.clock) if enemy.k=="whelp" else (1.28 if enemy.id<8 else 1.)
  if enemy.k not in ["siege","warship","transport","whelp"]: y+=m.Arcana.elevation(m.crowns,enemy.p)
  a.aim=Vector3(d.x,y-m.Shooter.eye(a)-m.Arcana.elevation(m.crowns,a.p),d.y).normalized()
 elif a.move!=Vector2.ZERO: a.aim=Vector3(a.move.x,0,a.move.y)

func govern(m,tick):
 var o=orders[3]
 var f=m.crowns[0].fort
 var town=m.crowns[0].town
 var count={}
 var jobs={}
 for b in m.u.values():
  if b.t==0 and b.hp>0:
   count[b.k]=count.get(b.k,0)+1
   if b.k=="villager": jobs[b.job]=true
 for name in o.build:
  var order=BUILD[name]
  if not count.has(name) and P.affordable(m.banks[0],order[0]-20):
   issue(m,3,order[0],Vector2(order[1],order[2]))
 if o.reinforce and not f.reinforced and m.banks[0][2]>=140 and m.banks[0][0]>=120: issue(m,3,C.REINFORCE)
 var workers=count.get("villager",0)
 if workers<o.workers and town.food>=m.Production.FOOD and m.Pop.census(m,0)<m.Pop.capacity(m,0) and m.banks[0][0]>=20: issue(m,3,20)
 if count.get("farm",0)<o.farms: m.Pop.govern(m,0)
 if workers>=4 and jobs.size()<workers:
  for key in o.sites:
   if clear.has(key) and not jobs.has(clear[key]):
    issue(m,3,C.GATHER_ONE,locations[key])
    break
 if tick%160==0 and workers>=minf(o.workers,7+count.get("farm",0)):
  for i in o.train.size():
   var kind=o.train[training%o.train.size()]
   training+=1
   var action=TROOPS[kind]
   if P.prerequisite_error(m,0,action-20)=="":
    issue(m,3,action)
    break
 var goal=o.orders[2 if f.ready else (1 if f.supply>0 else 0)]
 if intent[3]!=goal or m.crowns[0].orders[0]!=locations[goal]:
  intent[3]=goal
  issue(m,3,C.ADVANCE,locations[goal])
