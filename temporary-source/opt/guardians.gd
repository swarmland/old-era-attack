extends RefCounted

# Resource order follows Match.SITES. The first guard leads each camp.
const NAMES=["Gilt Warden","Briarheart","Basalt Titan","Tidecaller","Sentinel"]
const MOVES=["Gold Rush","Bramble","Tremor","Geyser"]
const COLORS=[Color("ffca52"),Color("adf17a"),Color("ff9566"),Color("63edff"),Color("dfaeff")]
const MODELS=["warden2","treant2","golem2","tidecaller2","guard2"]
const SIZES=[1.36,.73,.94,1.22,1.]
const HP=[165,155,225,210,130]
const RADIUS=[2.35,2.7,3.65,2.45]
const DELAY=[.85,1.,1.2,.9]
const DAMAGE=[36,19,48,32]
const LEASH=10.

static func setup(g,site,index,slot):
 var kind=index if slot==0 else 4
 g.merge({camp=site.id,kind=kind,casting=0.,special=0.,rest=0.})
 g.cap=float(HP[kind])
 g.hp=g.cap
 site.guards.append(g.id)

static func count(sim,site):
 var alive=0
 for id in site.guards:
  if sim.u.has(id) and sim.u[id].hp>0: alive+=1
 return alive

static func cancel(sim,g):
 if g.casting>0:
  for i in range(sim.strikes.size()-1,-1,-1):
   if sim.strikes[i].source==g.id: sim.strikes.remove_at(i)
  g.casting=0.

static func impact(sim,g,strike):
 g.casting=0.
 if g.blind>0 or g.hp<=0: return
 sim.fx(strike.p,strike.p,COLORS[g.kind],strike.r)
 for b in sim.u.values():
  if b.t==g.t or not sim.active(b) or b.p.distance_to(strike.p)>strike.r+b.r: continue
  sim.hurt(g,b,strike.damage)
  if g.kind==1 and b.hp>0 and not sim.solid(b) and b.get("shadow_until",0.)<=sim.clock:
   b.slow_until=maxf(b.get("slow_until",0.),sim.clock+1.8)

static func tick(sim,g,dt,speed):
 var start_us=Time.get_ticks_usec()
 var _result=prof_tick(sim,g,dt,speed)
 perf["tick"]=perf.get("tick",0)+(Time.get_ticks_usec()-start_us)
 return _result

static func prof_tick(sim,g,dt,speed):
 var site=sim.u[g.camp]
 if g.casting>sim.clock: return
 # All members see intruders in the same territory. Keep a target through
 # short retreats, but never follow it down the central road.
 var target=null
 var best=INF
 for b in sim.opponents_of(2,site.p,LEASH):
  if sim.Gear.concealed(b,b.p.distance_to(g.p)) or sim.Gear.obscured(sim.strikes,g.p,b.p): continue
  if b.p.distance_squared_to(site.p)>LEASH*LEASH: continue
  if b.t==2 or not sim.active(b) or b.k in sim.BASES or b.k=="wall": continue
  var locked=g.target==b.id
  if b.p.distance_squared_to(site.p)>(LEASH*LEASH if locked else 49.): continue
  var score=g.p.distance_to(b.p)-(2. if locked else 0.)
  if score<best:
   best=score
   target=b
 if not target:
  g.target=-1
  if sim.clock>=g.rest: g.hp=minf(g.cap,g.hp+dt*9.)
  var offset=(g.home-site.p).rotated(.47*sin(sim.clock*.66))
  sim.walk(g,site.p+offset,dt,speed)
  return
 g.target=target.id
 g.rest=sim.clock+5.
 var delta=target.p-g.p
 g.face=atan2(delta.x,delta.y)
 var gap=delta.length()-target.r
 var ranged=g.kind in [1,3]
 var clear=ranged and gap<=7. and not sim.blocked(g,target)
 if not clear and gap>2.:
  sim.walk(g,target.p,dt,speed)
  return
 if g.wait>0: return
 if g.kind!=4 and sim.clock>=g.special:
  var center=g.p if g.kind==2 else target.p
  var delay=DELAY[g.kind]
  g.casting=sim.clock+delay
  g.special=g.casting+5.
  g.wait=delay+.65
  sim.strikes.append({source=g.id,p=center,r=RADIUS[g.kind],damage=DAMAGE[g.kind],ends=g.casting,duration=delay,guardian=true})
 else:
  sim.hurt(g,target,11 if ranged else 14)
  sim.fx(g.p,target.p,COLORS[g.kind])
  g.wait=1.25 if ranged else .95

static var perf={}
