extends RefCounted
const Fort=preload("res://sim/stronghold.gd")
const Cmd=preload("res://sim/commands.gd")
const CARBINE=0
const SNIPER=1
const PISTOL=4
const NAMES=["Arc carbine","Star rifle","Ember orb","Stun prism","Swift pistol","Storm cannon","Smoke orb","Sun repeater","Frost lance"]
const INFO=["Balanced rifle","Scoped sniper","Explosive blast","Disorient foes","Fastest travel","Machine gun","Break sight","Rapid rifle","Heavy marksman"]
const CAPACITY=[24,6,2,2,16,72,2,32,10]
const RESERVE=[168,24,0,0,176,216,0,128,40]
const PRICE=[90,110,18,30,0,180,50,120,155]
const COST=[12,15,18,14,0,24,12,15,18]
const RELOAD=[1.,1.55,0.,0.,.8,2.8,0.,1.2,1.6]
const DAMAGE=[24,81,155,0,25,17,0,19,57]
const RATE=[.24,1.1,0.,0.,.30,.14,0.,.17,.58]
const RANGE=[36.,55.,0.,0.,25.,35.,0.,30.,47.]
const SPEED=[1.,.86,1.06,1.06,1.14,.76,1.06,1.04,.9]
const BOMBS=[2,3,6]
const ARMOR_HP=[500,1000,1500]
const POWER=[0,53,82,163]
const DETECT=8.
const HOME=15.
const CHEST_RANGE=5.
const REFRESH=75.

static func setup(a):
 a.owned=0
 a.smoke_at=0.
 a.ammo=CAPACITY.duplicate()
 a.reserve=RESERVE.duplicate()
 a.tuning=[]
 a.boots=0
 a.caches={}
 for i in NAMES.size():
  a.tuning.append(0)
  if i==PISTOL: a.owned|=1<<i
  else:
   a.ammo[i]=0
   a.reserve[i]=0

static func owned(a,i):
 return i>=0 and i<NAMES.size() and (a.owned & (1<<i))!=0

static func selectable(a,i):
 return owned(a,i) and (not i in BOMBS or a.ammo[i]>0)

static func home(a):
 return a.p.distance_to(a.home)<=HOME or Fort.inside(a.t,a.p)

static func stock(a,i):
 return a.ammo[i]+a.reserve[i]

static func full(a,i):
 return stock(a,i)>=CAPACITY[i]+RESERVE[i]

static func fill(a,i):
 a.ammo[i]=CAPACITY[i]
 a.reserve[i]=RESERVE[i]
 if a.weapon==i: a.loading=0.

static func upgrade_cost(rank):
 return 100+rank*60

static func price(a,action):
 if action==Cmd.SWIFT_ARMOR: return upgrade_cost(a.boots) if a.boots<3 else -1
 if action<Cmd.BUY_GUN or action>=Cmd.SWIFT_ARMOR: return -1
 var i=(action-Cmd.BUY_GUN)%NAMES.size()
 if action<Cmd.SUPPLY: return PRICE[i] if not owned(a,i) else -1
 if not owned(a,i): return -1
 if action<Cmd.TUNE: return COST[i] if home(a) and not full(a,i) else -1
 return upgrade_cost(a.tuning[i]) if DAMAGE[i]>0 and a.tuning[i]<3 else -1

static func purchase(sim,a,action):
 var cost=price(a,action)
 if cost<0: return
 if a.gold<cost: return sim.note(a,"Need %d gold"%cost)
 a.gold-=cost
 if action==Cmd.SWIFT_ARMOR:
  a.hp+=ARMOR_HP[a.boots]
  a.cap+=ARMOR_HP[a.boots]
  a.boots+=1
  return true
 var i=(action-Cmd.BUY_GUN)%NAMES.size()
 if action>=Cmd.TUNE: a.tuning[i]+=1
 else:
  a.owned|=1<<i
  fill(a,i)
 return true

static func cache(site):
 return site.get("rich",false) and site.k in ["gold","mountain","tree","water"]

static func chest_point(site):
 return site.p+Vector2.DOWN*(site.r+.8)

static func restock(sim,a):
 if home(a): return
 for site in sim.u.values():
  if not cache(site) or chest_point(site).distance_to(a.p)>CHEST_RANGE or a.caches.get(site.id,0.)>sim.clock: continue
  var found=false
  for i in NAMES.size():
   if not owned(a,i) or i in BOMBS or a.reserve[i]>=RESERVE[i]: continue
   a.reserve[i]=mini(RESERVE[i],a.reserve[i]+RESERVE[i]/2)
   found=true
  if found:
   a.caches[site.id]=sim.clock+REFRESH
   sim.note(a,"Supply chest   +50% reserves")
   sim.fx(a.p,a.p,Color.AQUAMARINE,1.)
   return

static func multiplier(a,i):
 return 1.+.01*POWER[a.tuning[i]]

static func concealed(b,distance):
 return b.get("prone",false) and distance>DETECT

static func obscured(strikes,from,to):
 for s in strikes:
  if s.get("cloud",false) and from.distance_squared_to(to)>9. and Geometry2D.get_closest_point_to_segment(s.p,from,to).distance_squared_to(s.p)<s.r*s.r: return true
 return false

static func eye(a):
 return 1.62+a.lift-.53*a.duck-1.03*a.get("crawl",0.)

static func landing(sim,a,short_throw):
 var forward=Vector2(a.aim.x,a.aim.z)
 var speed=8. if short_throw else 17.
 var height=eye(a)
 var vy=speed*a.aim.y+4.
 var time=(vy+sqrt(vy*vy+34.*height))/17.
 var delta=(forward*time*speed).limit_length(24.)
 var length=delta.length()
 var axis=delta.normalized()
 if length<.01: return a.p
 for b in sim.u.values():
  if not sim.solid(b): continue
  var along=(b.p-a.p).dot(axis)
  if along<=0. or along>length+b.r: continue
  var lateral=b.p.distance_to(a.p+axis*along)
  if lateral>=b.r+.15: continue
  var entry=maxf(0.,along-sqrt(pow(b.r+.15,2)-lateral*lateral))
  var t=time*entry/length
  if height+vy*t-8.5*t*t<=(7. if b.k=="palace" else 4.): delta=delta.limit_length(entry)
 return sim.clamp_map(a.p+delta)

static func cooldown(a,i,clock):
 return maxf(0.,a.smoke_at-clock) if i==6 else a.cd[i-2]

static func blast_radius(i):
 return [5.,6.,6.5][BOMBS.find(i)]

static func toss(sim,a,short_throw):
 var i=a.weapon
 var slot=BOMBS.find(i)
 if not i in BOMBS or a.ammo[i]<=0 or a.drawing>0 or a.wait>0 or a.blind>0: return false
 if cooldown(a,i,sim.clock)>0: return false
 var q=landing(sim,a,short_throw)
 var duration=.78+a.p.distance_to(q)*.033
 var radius=blast_radius(i)
 sim.interrupt(a)
 a.erase("return_until")
 a.ammo[i]-=1
 if i==6: a.smoke_at=sim.clock+14.
 else: a.cd[slot]=[6.,9.][slot]
 a.throw_at=sim.clock
 sim.strikes.append({source=a.id,p=q,origin=a.p,r=radius,orb=i,ends=sim.clock+duration,duration=duration,damage=DAMAGE[i]*a.power*multiplier(a,i)})
 return true

static func resolve(sim,a,s):
 if s.get("cloud",false): return
 if s.orb==6:
  sim.strikes.append({source=a.id,p=s.p,r=s.r,cloud=true,ends=sim.clock+9.,duration=9.})
  sim.fx(s.p,s.p,Color.SLATE_GRAY,s.r)
  return
 sim.fx(s.p,s.p,Color.WHITE if s.orb==3 else Color.ORANGE,s.r)
 for b in sim.u.values():
  if not sim.active(b) or b.t==a.t: continue
  var gap=maxf(0.,s.p.distance_to(b.p)-b.r)
  if gap>s.r or sim.blocked({p=s.p,id=-1},b): continue
  var falloff=1.-.6*gap/s.r
  if s.orb==2: sim.hurt(a,b,s.damage*falloff)
  elif b.get("shadow_until",0.)<=sim.clock and not sim.solid(b):
   b.blind=maxf(b.blind,3.*falloff)
   if b.k=="wizard": sim.Wizard.cancel(sim,b)

# Heights at the animated head sockets, including each lineage's mesh scale.
const HEADS=[[1.85,1.97,1.61,2.00],[1.96,2.13,1.66],[1.96,2.07,1.56,2.03],[1.97,2.14,1.69]]
const TROOP_SCALE=[1.,1.1,.87]
const GUARDIAN_HEIGHT=[2.83,3.87,3.01,2.88,2.08]
const TREANT_HEIGHT=[4.47,5.30,3.21,3.28]

static func head_height(b,race=-1):
 if race<0: race=b.get("lineage",0)
 return lerpf(HEADS[b.role][race]-.48*b.get("duck",0.),.45,b.get("crawl",0.))

static func target_height(b,is_solid,crowns,tower_deck=0.):
 if b.k=="palace": return 7.
 if b.k=="tower": return tower_deck
 if b.k=="dragon": return 4.9
 if b.k=="whelp": return 1.44
 if b.k=="treant": return TREANT_HEIGHT[b.school] if b.has("school") else TREANT_HEIGHT[1]
 if is_solid: return 4.
 if b.has("camp"): return GUARDIAN_HEIGHT[b.kind]
 if b.k=="guard": return GUARDIAN_HEIGHT[4]
 var scale=TROOP_SCALE[crowns[b.t].race] if b.t in [0,1] else 1.
 if b.k in ["cavalry","scout"]: return 2.61*scale
 if b.k in ["soldier","archer","villager"]: return 2.08*scale
 return 1.8

# Intersect the finite vertical span as well as the horizontal footprint.
static func contact(origin,aim,center,radius,low,high):
 var ray=Vector2(aim.x,aim.z)
 var offset=center-Vector2(origin.x,origin.z)
 var length=ray.length_squared()
 var entry=0.
 var exit=INF
 if length<.000001:
  if offset.length_squared()>radius*radius: return INF
 else:
  var along=offset.dot(ray)/length
  var gap=radius*radius-(offset-ray*along).length_squared()
  if gap<0.: return INF
  var half=sqrt(gap/length)
  entry=maxf(0.,along-half)
  exit=along+half
 if absf(aim.y)<.00001:
  if origin.y<low or origin.y>high: return INF
 else:
  var bottom=(low-origin.y)/aim.y
  var top=(high-origin.y)/aim.y
  entry=maxf(entry,minf(bottom,top))
  exit=minf(exit,maxf(bottom,top))
 return entry if entry<=exit else INF
