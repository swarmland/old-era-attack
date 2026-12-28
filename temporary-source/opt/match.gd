extends RefCounted
const RTS=preload("res://rts.gd")
const Tonics=preload("res://tonics.gd")
const Armor=preload("res://shooter_armor.gd")
const Rescue=preload("res://resurrection.gd")
const Production=preload("res://production.gd")
const Roster=preload("res://roster.gd")
const Loadouts=preload("res://loadouts.gd")
const Cmd=preload("res://commands.gd")

const Dragon=preload("res://dragon.gd")
var raid=Dragon.create()
const Pop=preload("res://population.gd")
const Fort=preload("res://stronghold.gd")
const Guardians=preload("res://.tmp/opt/guardians.gd")
const Bots=preload("res://.tmp/opt/bots.gd")
const Vale=preload("res://.tmp/opt/vale.gd")
const Arcana=preload("res://arcana.gd")
const Wizard=preload("res://wizard.gd")
const Warrior=preload("res://warrior.gd")
const Garrison=preload("res://garrison.gd")
const Gear=preload("res://arsenal.gd")
const Shooter=preload("res://shooter.gd")
const Kingdoms=preload("res://kingdoms.gd")
var crowns=[Kingdoms.create(0),Kingdoms.create(1)]

func claim_crown(team,race):
 if team not in [0,1] or race<0 or race>=Loadouts.count(Roster.KING) or crowns[team].locked: return false
 crowns[team].race=race
 crowns[team].locked=true
 return true

func troop_stats(a):
 if a.k=="shooter" and a.id<Roster.SIZE:
  var stats=STATS.shooter.duplicate()
  stats[2]=Gear.RANGE[a.weapon]
  return stats
 if a.t>=2: return STATS[a.k]
 return Kingdoms.stats(a,crowns[a.t].race,STATS[a.k])

# Royal carts render at 140% scale. Keep cameras outside the front overhang
# without widening the navigation grid for the whole army.
static func body_clearance(b):
 if b.k=="siege": return 1.97
 return b.r

func arrival_position(a,origin):
 # Test the curtain from the destination side, independently of the old location.
 var probe={id=a.id,k=a.k,t=a.t,r=a.r,p=origin}
 for ring in 7:
  var count=maxi(1,ring*8)
  for i in count:
   var q=origin+Vector2.from_angle(i*TAU/count)*ring*.85
   if Fort.constrain(self,probe,q).is_equal_approx(q) and open_space(q,a.r,a.id): return q
 return origin

func open_space(p,radius,exclude=-1):
 if Vale.Isles.region(p)<0 or Vale.Isles.bridge(p): return false
 for b in u.values():
  if b.id!=exclude and b.hp>0 and b.p.distance_to(p)<(body_clearance(b) if exclude>=0 else b.r)+radius+.4: return false
 return true

func give_order(t,index,p,defend):
 Kingdoms.set_order(crowns[t],index,p,defend)
 for b in u.values():
  if b.t==t and b.k in Production.TROOPS and index in [0,Kingdoms.group(b.k)]: b.erase("directive")

const ROLES=Roster.ROLES
const SITES = ["gold","tree","mountain","water"]
const BASES = ["rampart","palace","tower","armory","stable","academy","farm","settlement","foundation"]
const RECOVERY_DELAY=7.
const NEUTRAL_PRESSURE=8.
const FORT_PRESSURE=10.
const ARMY_PRESSURE=3.
const TOWER_SIGHT=60
const STATS = { # hp, speed, reach, power, attack delay, radius
 "warrior":[4400,6,2.6,33,.64,.6],"shooter":[3200,6,Gear.RANGE[Gear.CARBINE],21,.24,.48],
 "wizard":[4030,5.6,15,28,.73,.5],"king":[3600,0,5,85,1,.66],
 "palace":[3600,0,14,14,1,3.7],"tower":[380,0,Gear.RANGE[Gear.CARBINE],23,1,1.2],
 "warship":[620,9,18,38,1.5,1.6],"transport":[440,10,0,0,1,1.5],
 "rampart":[RTS.Wall.HEALTH,0,0,0,1,RTS.Wall.RADIUS],
 "settlement":[720,0,0,0,1,3.],"foundation":[210,0,0,0,1,2.5],
 "farm":[300,0,0,0,1,2.45],"armory":[380,0,0,0,1,2.3],"stable":[380,0,0,0,1,2.3],"academy":[380,0,0,0,1,2.3],
 "villager":[70,4,1,5,1,.4],"archer":[80,4,11,14,1,.4],"scout":[85,7,2,11,.7,.5],
 "cavalry":[170,6,2,23,.85,.52],"siege":[180,2,16,37,1.9,.86],
 "soldier":[135,4,1.8,17,.86,.45],"treant":[260,4,3,32,1,.8],
 "dragon":[5400,0,16,25,1.25,2.6],"whelp":[85,0,15,12,1.6,.69],
 "vine":[240,0,0,0,1,.85],"guard":[120,3,2,14,.9,.6],"wall":[270,0,0,0,1,1.84]}
var u = {}

# Per-turn lookup lists preserve spawn order, including ties for closest
# target. Store references so movement and deaths are immediately visible.
var contact=null
var navy=preload("res://navy.gd").new()
var navigation=preload("res://.tmp/opt/navigation.gd").new()
var indexing=false
var obstacles=[]
# Static blockers cannot change cells during a turn. Build on first query,
# then include new foundations and walls created later in the same turn.
const BLOCK_CELL=20.
var blocker_cells={}
var indexed_blockers=0
var bodies=[]
var hero_contacts=[]
# Compact broad phase. Keep exact radii and positions in spawn order so each
# collision can adjust the point tested against the next body.
var positions:Array[Vector2]=[]
var radii:Array[float]=[]
var body_index={}
# Consecutive bodies usually belong to the same camp. Skip distant runs
# without reordering contact resolution or losing a push into the next run.
const RUN_SIZE=10
var runs:Array[Rect2]=[]
var enemy_indices:Array[Array]=[[],[],[]]
var max_radius:float=0.
var palaces=[null,null]

func index_unit(b):
 var start_us=Time.get_ticks_usec()
 var _result=prof_index_unit(b)
 perf["index_unit"]=perf.get("index_unit",0)+(Time.get_ticks_usec()-start_us)
 return _result

func prof_index_unit(b):
 if b.k=="water": return
 var index=bodies.size()
 body_index[b.id]=index
 if index%RUN_SIZE==0: runs.append(Rect2(b.p,Vector2.ZERO))
 else: runs[-1]=runs[-1].expand(b.p)
 positions.append(b.p)
 radii.append(b.r)
 max_radius=maxf(max_radius,b.r)
 bodies.append(b)
 if b.id<Roster.SIZE or b.k=="siege": hero_contacts.append(b)
 if b.k in BASES or b.k in ["wall","tree","mountain","gold"]: obstacles.append(b)
 if b.k=="palace": palaces[b.t]=b
 if b.k in SITES: return
 for team in 3:
  if team!=b.t:
   enemy_indices[team].append(index)

func opponents_of(team:int,origin:Vector2=Vector2.ZERO,reach:float=INF) -> Array:
 var start_us=Time.get_ticks_usec()
 var _result=prof_opponents_of(team,origin,reach)
 perf["opponents_of"]=perf.get("opponents_of",0)+(Time.get_ticks_usec()-start_us)
 return _result

func prof_opponents_of(team:int,origin:Vector2=Vector2.ZERO,reach:float=INF) -> Array:
 if not indexing: return u.values().filter(func(b):return b.t!=team and b.k not in SITES)
 var result=[]
 var limit=reach*reach
 for i:int in enemy_indices[team]:
  if origin.distance_squared_to(positions[i])<=limit: result.append(bodies[i])
 return result

func reset_index():
 indexing=false
 for group in enemy_indices: group.clear()
 body_index.clear()
 runs.clear()
 positions.clear()
 radii.clear()
 max_radius=0.
 bodies.clear()
 hero_contacts.clear()
 obstacles.clear()
 blocker_cells.clear()
 indexed_blockers=0
 palaces.fill(null)

var banks = [[140,100,85,55],[140,100,85,55]]
var clock = 0.0
const Progress=preload("res://progression.gd")
const MAX_LEVEL=Progress.MAX_LEVEL
const STREAK_GOLD=15
var reverse_turn=false
var winner = -1
var serial = 0
var fallback_archer=[false,false]
var expeditions=[{},{}]
var muster_index=[0,0]
var effects = []
var humans = {}
var next_wave = 8.0
var development=1.
var income = 2.0
var notices = {}
var rallies=[{},{}]
var siege_reads=[Bots.SiegeRead.new(),Bots.SiegeRead.new()]

# Both teams can see the shrine. Only heroes count towards control.
const HOLD_SECONDS=4.
const SHRINE_RADIUS=4.5
const RECALL_SECONDS=3.
var previous_holder=-1
var shrine_streak=0
const FLANK_DISTANCE=75.
var shrine={p=Vector2(0,-15),opens=85.,closes=115.,progress=0.,contested=false,owner=-1,round=0}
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
  # After three consecutive captures, pull the next fight toward the
  # opposing side. The following round always returns to a central ford.
  if shrine.owner<0: shrine_streak=0
  if shrine_streak>=3:
   shrine.p=Vector2((1-2*previous_holder)*FLANK_DISTANCE,0)
   shrine_streak=0
   announce("Shrine moving to the "+("west" if shrine.p.x<0 else "east")+" road",1-previous_holder)
  else:
   shrine.p=Vector2(0,15 if shrine.round%2 else -15)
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
 shrine_streak=shrine_streak+1 if previous_holder==team else 1
 previous_holder=team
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
 return Progress.award(self,a,gold,xp)

func helped(a,b):
 if a.id>=Roster.SIZE or a.id==b.id or b.id>=Roster.SIZE: return
 if not support.has(b.id): support[b.id]={}
 support[b.id][a.id]=clock+6.

func bounty(a):
 return clampi(a.streak-2,0,3)*STREAK_GOLD

func credit(a,b):
 if a.t==b.t:
  if b.id<Roster.SIZE:
   b.streak=0
   b.deaths+=1
   contributors.erase(b.id)
   support.erase(b.id)
  return
 if b.k in ["wall","vine"]: return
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
  var xp=reward(a,gold,Progress.kill_xp(a,b))
  Progress.receipt(self,a,b,gold,xp)
 elif a.k=="king":
  banks[a.t][0]+=gold
  Progress.receipt(self,a,b,gold+(4 if temporary else 8),0)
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
   Progress.receipt(self,u[id],b,20,0,true)
  else:
   var xp=reward(u[id],20,Progress.kill_xp(u[id],b)/2)
   Progress.receipt(self,u[id],b,20,xp,true)
 contributors.erase(b.id)
 support.erase(b.id)

func strike_team(strike):
 return strike.side if strike.has("side") else u[strike.source].t

func king_alive(team):
 var king=u[Roster.king(team)]
 return king.get("alive",king.hp>0)

func windup(a,p,r,damage,delay):
 strikes.append({source=a.id,p=p,r=r,damage=damage*a.power,ends=clock+delay,duration=delay})

func resolve_strikes():
 # Finish casts before resolving any pending area hits. A cancelled cast
 # removes its warning before it can deal damage, even on the final tick.
 for t in 2:
  var mage=u[Roster.slot(t,Roster.WIZARD)]
  Arcana.update(self,mage)
  if mage.spell: Wizard.advance(self,mage)
 if strikes.is_empty(): return
 # A resolving spell can kill a guardian and cancel another pending strike.
 var pending=strikes.duplicate()
 pending.reverse()
 for strike in pending:
  if strike.has("anchors") and Wizard.Resonance.grounded(self,strike):
   strikes.erase(strike)
   continue
  if clock+.00001<strike.ends or not strikes.has(strike): continue
  strikes.erase(strike)
  var caster=u[strike.source]
  if strike.has("orb") or strike.has("cloud"):
   Gear.resolve(self,caster,strike)
   continue
  if strike.has("anchors"):
   Wizard.Resonance.thunder(self,caster,strike)
   continue
  if strike.has("dragon"):
   Dragon.impact(self,caster,strike)
   continue
  if strike.has("guardian"):
   Guardians.impact(self,caster,strike)
   continue
  if strike.has("school"):
   Wizard.resolve(self,caster,strike)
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
 if not has(a.t,"palace") or a.blind>0 or (Roster.mouse_look(a.role) and (a.move.length_squared()>.01 or a.fire)):
  interrupt(a)
  return false
 a.recall=maxf(0.,a.recall-dt)
 if a.recall<.0001:
  a.recall=0.
  fx(a.p,a.p,Color.AQUAMARINE,2.5)
  # Resolve the passenger at completion. They may have been dropped or
  # revived during the channel. A rescue takes priority over the gate alarm.
  var passenger=Rescue.carried(self,a)
  var defend=not passenger and crowns[a.t].fort.alarm>clock and a.role!=Roster.KING
  var arrival=Fort.point(a.t,76.5,(a.role-1)*1.5) if defend else a.home
  a.p=arrival_position(a,arrival)
  a.goal=a.p
  a.hp=minf(a.cap,a.hp+a.cap*.3)
  a.mana=100.
  a.return_cd=24.
  fx(a.p,a.p,Color.AQUAMARINE,2.5)
  # Crowding can move the carrier just outside the walk-in shrine radius.
  if passenger: Rescue.deliver(self,a,passenger)
  else: note(a,"Back at the palace")
 return true

func spawn(k,t,p):
 var s = STATS.get(k,[9999,0,0,0,1,1.45])
 var a = {id=serial,k=k,t=t,p=p,home=p,goal=p,hp=float(s[0]),cap=float(s[0]),r=s[5],face=PI/2 if t==0 else -PI/2,
  wait=0.0,life=-1.0,shield=0.0,blind=0.0,boost=0.0,hit=0.0,target=-1,job=-1}
 if serial<Roster.SIZE:
  a.merge({task=Bots.Task.GOVERN if Roster.role(serial)==Roster.KING else Bots.Task.ADVANCE,
   escort=-1,escort_end=0.,call_ready=0.,role=Roster.role(serial),kills=0,deaths=0,assists=0,captures=0,
   streak=0,cd=[0.,0.,0.,0.],gold=80,xp=0,level=1,mana=100.,power=1.,items=[],scope=false,move=Vector2.ZERO,aim=Vector3.RIGHT,fire=false,stamp=0.,respawn=0.,
   points=1 if Roster.click_hero(Roster.role(serial)) else 0,recall=0.,return_cd=0.})
 if serial<Roster.SIZE and Roster.click_hero(a.role): a.merge({ranks=[0,0,0,0],forged=0})
 if t in [0,1] and k in Production.TROOPS and Cmd.Invest.PLATE in crowns[t].fort.picks:
  a.cap*=1.2
  a.hp=a.cap
 if k in SITES: Vale.setup(a)
 if k=="villager": a.merge({manual=false,cargo=0,drop=p})
 if k=="farm": a.merge({crop=0,staffed=false})
 if k=="wizard": Wizard.setup(a)
 if k=="warrior": Warrior.setup(a)
 if k=="shooter": Shooter.setup(a)
 if solid(a): navigation.invalidate()
 u[serial]=a
 if indexing: index_unit(a)
 serial+=1
 return a

func _init():
 # Bake shared row spans once on first load. Keep the large, mutable
 # routing grids lazy so clients and idle matches never allocate them.
 Vale.Isles.water_mask(navigation.CELL)
 Vale.Isles.water_mask(navy.CELL,true)
 for t in 2:
  var sign_x = 1-t*2
  for i in Roster.TEAM_SIZE:
   spawn(ROLES[i],t,Fort.point(t,Fort.MUSTER if i!=3 else 81.,(i-1)*3*sign_x if i!=3 else 0))
 Vale.populate(self)
 for t in 2: Pop.install(self,t)
 for t in 2: RTS.Wall.install(self,t)
 Garrison.install(self)

func active(a):
 return a.hp>0 and not a.k in SITES

func sight_radius(b):
 if b.k=="tower": return TOWER_SIGHT if Garrison.staffed(b) else 4
 if b.k=="rampart": return 2
 if b.k=="vine": return 4
 if b.k=="shooter": return 55 if b.scope else 38
 return 25 if b.k=="scout" else 18

func visible_to(b,t):
 if b.t==t: return true
 for viewer in u.values():
  if viewer.t!=t or viewer.hp<=0: continue
  var d=viewer.p.distance_to(b.p)
  if d<sight_radius(viewer) and not Gear.concealed(b,d) and not Gear.obscured(strikes,viewer.p,b.p): return true
 return false

func seen(p,t):
 for b in u.values():
  if b.t==t and b.hp>0 and b.p.distance_squared_to(p)<pow(sight_radius(b),2): return true
 return false

func fx(p,q,c,r=0.):
 effects.append([p,q,c,r])

func heavy_armor(unit):
 if unit.k not in ["cavalry","siege"] or unit.t not in [0,1]: return false
 return unit.life<0 and not unit.has("summoner") and Cmd.Invest.ENGINES in crowns[unit.t].fort.picks

# Ordinary troops lose their bonus against experienced heroes gradually.
# Trained heavy units retain full pressure after Siege works.
func army_pressure(unit,hero):
 if unit.k not in Production.TROOPS or heavy_armor(unit): return ARMY_PRESSURE
 var experience=clampf(inverse_lerp(15.,float(MAX_LEVEL),float(hero.level)),0.,1.)
 return lerpf(ARMY_PRESSURE,2.5 if hero.role==Roster.WARRIOR else 1.,experience)

func hurt(a,b,d,area_risk=false,reflected=false):
 if winner>=0 or not active(b) or (a.t==b.t and not area_risk) or b.get("shadow_until",0.)>clock: return
 if not Fort.permitted(self,a,b):
  if humans.has(a.id): note(a,"Castle sealed" if not crowns[a.t].fort.ready else ("Siege required" if b.k=="palace" else "Enter the gate and clear the guard"))
  return
 if b.k in ["king","palace"] or b.has("gate") or b.has("royal"): Fort.alarm(self,b.t)
 if b.k=="palace": d=Fort.intercept(self,a,b,d)
 if b.k in ["dragon","whelp"]:
  if a.t not in [0,1] or Dragon.DEN.distance_to(a.p)>Dragon.RADIUS: return
  Dragon.provoke(self)
  if b.k=="dragon": d*=1.-.12*raid.brood.size()
 # Preserve camp and fort danger without multiplying damage to troops.
 # Wizard summons use hero pressure, even before credit goes to their owner.
 if b.id<Roster.SIZE and a.id>=Roster.SIZE and not a.has("summoner"):
  if a.t==2: d*=NEUTRAL_PRESSURE
  elif a.k in BASES or a.has("royal"): d*=FORT_PRESSURE
  else: d*=army_pressure(a,b)
 elif a.id<Roster.SIZE and a.role!=Roster.KING and heavy_armor(b):
  d*=1.-Cmd.Invest.HERO_RESISTANCE*.01
 d*=Tonics.damage(self,a,b)
 if b.id<Roster.SIZE and "Bastion" in b.items: d*=.92
 d=Warrior.damage(self,a,b,d)
 if Dragon.protected_unit(self,b): d*=1.-Dragon.ARMOR
 if b.k=="warrior": d=Warrior.guard(self,b,a,d)
 var attacker=a
 if a.has("summoner"): a=u[a.summoner]
 if b.has("camp"):
  b.rest=clock+5.
  if a.p.distance_to(u[b.camp].p)>Guardians.LEASH: d*=.5
 if b.k in BASES and a.k=="shooter":
  d*=.3 if a.p.distance_to(b.p)>18.+b.r else .65
 if b.get("mark_end",0.)>clock and b.mark_team==a.t: d*=1.12
 if b.k=="shooter" and b.lineage==Roster.Race.HUMAN and a.get("mark_end",0.)>clock and a.mark_team==b.t:
  d*=.8
 d*=.32 if b.shield>0 else 1.
 if b.k=="shooter" and a.k=="wizard" and Armor.NAMES[Armor.BRACELET] in b.items: d*=1.-Armor.MAGIC_RESIST
 if b.k=="shooter" and b.barrier_until>clock:
  var absorbed=minf(d,b.barrier)
  b.barrier-=absorbed
  d-=absorbed
 var reflection=0.
 if b.get("arcane_end",0.)>clock:
  if not reflected and attacker.t!=b.t and not solid(attacker): reflection=d*.4
  d*=.6
 if a.get("shadow_until",0.)>clock and not solid(b):
  a.echo=minf(Warrior.ECHO_LIMIT,a.echo+minf(b.hp,d))
 b.hp=maxf(0,b.hp-d)
 b.hit=.13
 if a.id<Roster.SIZE:
  a.erase("return_until")
  a.recover_at=clock+RECOVERY_DELAY
 if b.id<Roster.SIZE:
  b.erase("return_until")
  b.recover_at=clock+RECOVERY_DELAY
  interrupt(b)
  if b.k=="wizard" and b.spell.get("pulses",-1)>=0 and b.spell.slot==Cmd.THIRD: Wizard.cancel(self,b)
  if a.id<Roster.SIZE and a.t!=b.t:
   if not contributors.has(b.id): contributors[b.id]={}
   contributors[b.id][a.id]=clock+6.
 if reflection>0: hurt(b,attacker,reflection,false,true)
 if b.hp>0: return
 var person=b.id<Roster.SIZE or b.k in ["villager","soldier","archer","guard","warden","cavalry","scout"]
 fx(b.p,b.p,Rescue.FALL if person else Color("ff754a"),2.)
 if b.id<Roster.SIZE:
  if b.role==Roster.WIZARD:
   Wizard.cancel(self,b)
   for key in ["arcane_end","orb","orb_end"]: b.erase(key)
  Rescue.die(self,b)
  b.fire=false
  b.move=Vector2.ZERO
  b.target=-1
  b.scope=false
  b.mark_end=0.
  b.slow_until=0.
  if b.k=="warrior": Warrior.reset(b)
  if b.k=="shooter":
   Shooter.clear_streak(b)
   Shooter.reset_kit(b)
  b.boost=0.
  b.erase("taunt_until")
  b.erase("stun_until")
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
 if b.has("gate"): Fort.breach(self,b.t)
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
   if flash:
    if b.get("shadow_until",0.)>clock: continue
    b.blind=3
    if b.k=="wizard": Wizard.cancel(self,b)
   else: hurt(a,b,d if scaled else d*a.power)

func solid(a):
 return a.hp>0 and (a.k in BASES or a.k in ["wall","tree","mountain","gold"])

func clamp_map(p):
 var q=p.clamp(-Vale.LIMIT,Vale.LIMIT)
 # The north ridge folds forward into two spurs behind the mines.
 if q.y> -78. and q.y< -48. and absf(q.x)<22.:
  var edge=-56.+8.*clampf(1.-absf(absf(q.x)-15.)/5.,0.,1.)
  q.y=maxf(q.y,edge)
 return q

func walk(a,p,dt,speed):
 var start_us=Time.get_ticks_usec()
 var _result=prof_walk(a,p,dt,speed)
 perf["walk"]=perf.get("walk",0)+(Time.get_ticks_usec()-start_us)
 return _result

func prof_walk(a,p,dt,speed):
 if a.k=="king" or a.p==p or speed<=0:
  navigation.routes.erase(a.id)
  return
 if a.has("royal"):
  direct_step(a,p,dt,speed)
  return
 var waypoint=navigation.waypoint(self,a,p)
 var before=a.p
 var blocked_step=direct_step(a,waypoint,dt,speed)
 if blocked_step and before==a.p and navigation.routes.has(a.id) and Vale.Isles.walkable(waypoint):
  # Slide around the corner of a shore cell without skipping a movement tick.
  var stride=(waypoint-before).limit_length(speed*dt)
  for angle in [PI/4.,-PI/4.,PI/2.,-PI/2.]:
   var side=before+stride.rotated(angle)
   if not Vale.Isles.walkable(side): continue
   direct_step(a,side,dt,speed)
   if a.p!=before: break
 if blocked_step and not navigation.routes.has(a.id) and before.distance_squared_to(p)>1.:
  navigation.plan(self,a,p)

func direct_step(a,p,dt,speed):
 var start_us=Time.get_ticks_usec()
 var _result=prof_direct_step(a,p,dt,speed)
 perf["direct_step"]=perf.get("direct_step",0)+(Time.get_ticks_usec()-start_us)
 return _result

func prof_direct_step(a,p,dt,speed):
 if a.k=="king": return false
 contact=null
 var dir = a.p.direction_to(p)
 if dir==Vector2.ZERO: return false
 var step = minf(speed*dt,a.p.distance_to(p))
 var intended=a.p+dir*step
 var q:Vector2 = clamp_map(intended)
 # Traverse the ridge slope at walking speed rather than taking a long
 # detour around the whole grove behind its edge.
 if q.y>intended.y and q.distance_squared_to(a.p)>step*step:
  q=clamp_map(a.p+(q-a.p).limit_length(step))
 var own_radius:float=a.r
 if indexing:
  var pad=own_radius+max_radius+.001
  for run in runs.size():
   if not runs[run].grow(pad).has_point(q): continue
   var start=run*RUN_SIZE
   for i in range(start,mini(start+RUN_SIZE,positions.size())):
    var radius:float=own_radius+radii[i]
    if q.distance_squared_to(positions[i])<radius*radius:
     q=resolve_contact(a,bodies[i],q,dir,step,radius)
 else:
  for b in u.values():
   var radius:float=own_radius+b.r
   if q.distance_squared_to(b.p)<radius*radius:
    q=resolve_contact(a,b,q,dir,step,radius)
 q=clamp_map(q)
 var final=Fort.constrain(self,a,q)
 if not Vale.Isles.walkable(final): return true
 # A second projection can push a mover back into the first collider.
 # Reject deeper penetration, but let a unit escape an existing overlap.
 if contact!=null and overlaps_solid(a,final): final=a.p
 var clipped=not q.is_equal_approx(final) and (final-a.p).dot(dir)<step*.5
 a.p=final
 a.face=atan2(dir.x,dir.y)
 return clipped or (contact!=null and contact.p.distance_to(p)>own_radius+contact.r)

func blockers_in(start:Vector2,end:Vector2,padding:float):
 var start_us=Time.get_ticks_usec()
 var _result=prof_blockers_in(start,end,padding)
 perf["blockers_in"]=perf.get("blockers_in",0)+(Time.get_ticks_usec()-start_us)
 return _result

func prof_blockers_in(start:Vector2,end:Vector2,padding:float):
 if not indexing: return u.values()
 while indexed_blockers<obstacles.size():
  var body=obstacles[indexed_blockers]
  var cell=Vector2i((body.p/BLOCK_CELL).floor())
  if not blocker_cells.has(cell): blocker_cells[cell]=[]
  blocker_cells[cell].append(body)
  indexed_blockers+=1
 var margin=Vector2.ONE*(max_radius+padding+.001)
 var lo=Vector2i(((start.min(end)-margin)/BLOCK_CELL).floor())
 var hi=Vector2i(((start.max(end)+margin)/BLOCK_CELL).floor())
 var nearby=[]
 for y in range(lo.y,hi.y+1):
  for x in range(lo.x,hi.x+1):
   var group=blocker_cells.get(Vector2i(x,y))
   if group: nearby.append_array(group)
 return nearby

func overlaps_solid(a,q):
 var start_us=Time.get_ticks_usec()
 var _result=prof_overlaps_solid(a,q)
 perf["overlaps_solid"]=perf.get("overlaps_solid",0)+(Time.get_ticks_usec()-start_us)
 return _result

func prof_overlaps_solid(a,q):
 for b in blockers_in(q,q,a.r):
  if b.hp<=0 or (not indexing and not solid(b)) or b.id==a.id: continue
  if b.has("gate") and a.t==b.t and (a.id<Roster.SIZE or a.k=="villager"): continue
  var radius=a.r+b.r
  var distance=q.distance_squared_to(b.p)
  if distance+.0001<radius*radius and distance<a.p.distance_squared_to(b.p): return true
 return false

func resolve_contact(a,b,q:Vector2,dir:Vector2,step:float,radius:float) -> Vector2:
 var start_us=Time.get_ticks_usec()
 var _result=prof_resolve_contact(a,b,q,dir,step,radius)
 perf["resolve_contact"]=perf.get("resolve_contact",0)+(Time.get_ticks_usec()-start_us)
 return _result

func prof_resolve_contact(a,b,q:Vector2,dir:Vector2,step:float,radius:float) -> Vector2:
 if b.id==a.id or b.hp<=0 or b.k in ["water","whelp","vine"]: return q
 if b.has("gate") and a.t==b.t and (a.id<Roster.SIZE or a.k=="villager"): return q
 var n = b.p.direction_to(q)
 if n==Vector2.ZERO: n=Vector2.RIGHT
 if solid(b):
  contact=b
  if dir.dot(n)<-.45:
   var side = n.orthogonal()
   q+=side*step*(1 if dir.dot(side)>=0 else -1)
  q=b.p+b.p.direction_to(q)*radius
 else:
  # A second worker can otherwise queue forever just outside harvest range.
  var coworker=a.k=="villager" and b.k=="villager" and a.t==b.t and a.job>=0 and a.job==b.job
  var hero_contact=a.id in humans and Roster.click_hero(a.role) and (b.id<Roster.SIZE or b.k=="siege")
  if (coworker or hero_contact) and dir.dot(n)<-.55:
   var tangent=n.orthogonal()
   q+=tangent*step*(1 if dir.dot(tangent)>=0 else -1)
   q=a.p+(q-a.p).limit_length(step)
  q+=n*maxf(0.,radius-q.distance_to(b.p))*.33
 return q

func has(t,k):
 if indexing and k=="palace": return palaces[t]!=null and palaces[t].hp>0
 for b in u.values():
  if b.t==t and b.k==k and b.hp>0: return true
 return false

func note(a,msg):
 notices[a.id]=[msg,clock+2.5]

func gather(a,p,single):
 var field=Pop.field_at(self,a.t,p)
 var site=field if field else Vale.closest(self,p)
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
 if field: return Pop.assign_farmer(self,a,field,workers)
 var assigned=0
 var nearest=null
 var best_cost=INF
 for worker in workers:
  if not single:
   Bots.cancel_worker(self,a,worker.id)
   worker.erase("directive")
   worker.job=site.id
   worker.manual=true
  if worker.job==site.id: assigned+=1
  else:
   # Retain existing assignments and food routes while a free worker is available.
   var priority=2 if Pop.farming(self,worker) else int(worker.manual)
   var cost=priority*Vale.EXTENT.length()+worker.p.distance_to(site.p)
   if cost<best_cost:
    best_cost=cost
    nearest=worker
 if single:
  if not nearest:
   note(a,"All workers already assigned here")
   return false
  Bots.cancel_worker(self,a,nearest.id)
  nearest.erase("directive")
  nearest.job=site.id
  nearest.manual=true
  assigned+=1
 note(a,"%s   ·   %d of %d workers"%[Vale.RESOURCES[SITES.find(site.k)],assigned,workers.size()])
 return true

# All input paths, including remote players and bots, use the same dispatch.
func command(id:int,action:int,p:Vector2,path=PackedVector2Array()):
 if not Roster.valid(id) or not p.is_finite() or winner>=0: return
 var a=u[id]
 if a.hp<=0 or (a.role==Roster.KING and not Cmd.allowed(a.role,action)): return
 if Warrior.locked(self,a): return
 if a.get("dance_until",0.)>clock and action!=Cmd.MOVE: return
 if path.size():
  if action!=Cmd.SECONDARY or path.size()>Warrior.SAMPLES: return
  if not ((a.role==Roster.WARRIOR and not Warrior.front(a)) or (a.role==Roster.WIZARD and Wizard.Forest.elf(a))): return
  for point in path:
   if not point.is_finite() or point!=clamp_map(point): return
 p=clamp_map(p)
 if action>=Cmd.INVEST:
  if a.role==Roster.KING: return Cmd.Invest.buy(self,a,action)
  return
 if (action>=Cmd.EQUIP and action<=Cmd.JUMP) or action>=Cmd.SELECT:
  return Shooter.order(self,a,action) if a.role==Roster.SHOOTER else null
 match action:
  Cmd.RALLY: return Bots.rally(self,a,p)
  Cmd.BACKUP: return Bots.assist(self,a)
  Cmd.RECALL: return recall(a)
  Cmd.RESCUE: return Rescue.toggle(self,a)
  Cmd.CANCEL_CAST:
   if a.role==Roster.WIZARD: Wizard.cancel(self,a)
   return
  Cmd.FROST,Cmd.PURIFY,Cmd.SHATTER,Cmd.MEND:
   if a.role==Roster.WIZARD: Wizard.begin(self,a,action,p)
   return
  Cmd.MOVE: return move_order(a,p)
 if a.role==3:
  if action>=Cmd.SHIPBUILDING and action<=Cmd.BOARD: return navy.order(self,a,action,p)
  if action==Cmd.AUTO_GATHER: return auto_gather(a)
  if action==Cmd.REINFORCE: return Fort.reinforce(self,a.t)
  var index=Cmd.production_index(action)
  if index>=0: return Production.order(self,a,index,p)
  if Cmd.is_march(action):
   var defend=action>=Cmd.DEFEND
   var group=action-(Cmd.DEFEND if defend else Cmd.ADVANCE)
   give_order(a.t,group,p,defend)
   note(a,Kingdoms.GROUPS[group]+("   ·   Guard position" if defend else "   ·   Advance"))
   return true
  if action in [Cmd.GATHER,Cmd.GATHER_ONE]: return gather(a,p,action==Cmd.GATHER_ONE)
  if action==Cmd.HOME_GUARD:
   give_order(a.t,0,Fort.point(a.t,Fort.MUSTER),true)
   Fort.call_home(self,a.t)
   note(a,"All groups   ·   Defend the castle")
  return
 if action>=Cmd.EMBER_TONIC and action<=Cmd.GALE_TONIC:
  return Tonics.buy(self,a,action)
 if action>=Cmd.TRAIN_SKILL and not Cmd.allowed(a.role,action): return
 if action>=Cmd.TRAIN_SKILL and action<Cmd.RELIC: return Progress.train(self,a,action-Cmd.TRAIN_SKILL)
 if action>=Cmd.FORGE: return Progress.improve(self,a,action-Cmd.FORGE)
 if action>=Cmd.RELIC or (action>=Cmd.POWER and action<=Cmd.FORTITUDE):
  if action>=Cmd.RELIC: Progress.acquire(self,a,action-Cmd.RELIC)
  else: purchase(a,action)
  # Swapping the shop must never turn a double click into another purchase.
  if a.items.size()==Cmd.ITEM_LIMIT and not a.has("tonic_ready"):
   a.tonic_ready=clock+1.
  return
 if action>=Cmd.PRIMARY and action<=Cmd.ULTIMATE: return cast(a,action,p,path)

func auto_gather(a):
 Bots.cancel_worker(self,a)
 var count=0
 for worker in u.values():
  if worker.k=="villager" and worker.t==a.t and worker.hp>0:
   worker.erase("directive")
   Vale.auto_assign(self,worker)
   count+=1
 note(a,"Auto gather   ·   %d workers"%count)
 return count>0

func recall(a):
 if a.recall>0: return interrupt(a)
 if not has(a.t,"palace"): return note(a,"Palace destroyed")
 if a.return_cd>0 or a.blind>0: return
 a.erase("return_until")
 a.goal=a.p
 a.target=-1
 a.scope=false
 if a.role==Roster.WIZARD: Wizard.cancel(self,a)
 a.recall=RECALL_SECONDS
 return

func move_order(a,p):
 if a.k=="king": return
 var route=navigation.routes.get(a.id)
 if route and route.goal.distance_squared_to(p)>1.: navigation.routes.erase(a.id)
 interrupt(a)
 a.goal=p
 a.target=-1
 if Roster.click_hero(a.role): a.target=Warrior.pick(self,a,p)
 return

func purchase(a,i):
 if a.role==Roster.SHOOTER:
  if i>=Cmd.HELMET and i<=Cmd.GLOVES: return Armor.purchase(self,a,i-Cmd.HELMET)
  return
 if i in [Cmd.POWER,Cmd.VITALITY,Cmd.BLAST]:
  if a.gold<Cmd.ITEM_COST or a.items.size()>=Cmd.ITEM_LIMIT: return note(a,"Need 60 gold and an open slot")
  a.gold-=Cmd.ITEM_COST
  if i==Cmd.POWER: a.power+=Cmd.power_percent(a.items)*.01
  if i==Cmd.VITALITY:
   var gain=Cmd.vitality_hp(a.items)
   a.hp+=gain
   a.cap+=gain
  Cmd.equip(a,Cmd.ITEMS[i-Cmd.POWER])
  return
 if i in [Cmd.STRENGTH,Cmd.FORTITUDE] and a.role in [0,2] and Progress.can_train_stat(a):
  a.points-=1
  if i==Cmd.STRENGTH: a.power+=Cmd.strength_percent(a.role)*.01
  else:
   a.cap+=Cmd.FORTITUDE_HP
   a.hp+=Cmd.FORTITUDE_HP
  return

func cast(a,i,p,path=PackedVector2Array()):
 if a.role==Roster.KING or i<0 or i>3: return
 if Roster.click_hero(a.role) and Progress.rank(a,i)==0: return
 if a.role!=Roster.SHOOTER or i!=2: a.erase("return_until")
 if a.role==Roster.WIZARD: return Wizard.begin(self,a,i,p,path)
 if a.cd[i]>0 or a.blind>0: return
 interrupt(a)
 var rad = a.items.count("Blast")*Cmd.BLAST_RADIUS
 var q = a.p+(p-a.p).limit_length(18)
 match a.role:
  0: return Warrior.cast(self,a,i,p if i==1 else q,rad,path)
  1:
   match i:
    0,1:
     # Local bot orders pay from the same finite belt.
     if a.ammo[i+2]<=0: return
     a.ammo[i+2]-=1
     strikes.append({source=a.id,p=q,origin=a.p,r=5+i+rad,orb=i+2,ends=clock+.95,duration=.95,damage=Gear.DAMAGE[i+2]*a.power*Gear.multiplier(a,i+2)})
    2:
     if a.weapon in Gear.BOMBS: return Shooter.throw_orb(self,a,true)
     if a.loading>0 or a.drawing>0: return
     a.scope=not a.scope
    3: return Shooter.activate(self,a,p)
 a.cd[i]=Loadouts.cooldown(a.role,Loadouts.lineage(self,a),i)

func blocked(a,b):
 var start_us=Time.get_ticks_usec()
 var _result=prof_blocked(a,b)
 perf["blocked"]=perf.get("blocked",0)+(Time.get_ticks_usec()-start_us)
 return _result

func prof_blocked(a,b):
 for o in blockers_in(a.p,b.p,0.):
  if o.id==a.id or o.id==b.id or o.hp<=0 or (not indexing and not solid(o)): continue
  var q = Geometry2D.get_closest_point_to_segment(o.p,a.p,b.p)
  if q.distance_to(o.p)<(RTS.Wall.STEP*.5+.01 if o.k=="rampart" else o.r*.9): return true
 return false

func shoot(a):
 if a.weapon in Gear.BOMBS or a.ammo[a.weapon]<=0 or a.loading>0 or a.drawing>0: return
 a.erase("return_until")
 a.ammo[a.weapon]-=1
 a.shot_at=clock
 var weapon=a.weapon
 var start = Vector3(a.p.x,Shooter.eye(a)+Arcana.elevation(crowns,a.p),a.p.y)
 var dist=Gear.RANGE[weapon]
 dist=Arcana.ground_hit(crowns,start,a.aim,dist)
 var barrier=Warrior.barrier(self,a,start,dist)
 var intercepted=barrier<dist
 dist=barrier
 var target = null
 var post=null
 var head = false
 for b in u.values():
  if b.id==a.id or b.hp<=0 or b.k=="water": continue
  var floor_y=0. if b.k in ["siege","warship","transport","whelp"] else Arcana.elevation(crowns,b.p)
  var critical=INF
  var entry=INF
  if b.id<Roster.SIZE:
   floor_y+=b.get("lift",0.)
   var neck=floor_y+Gear.head_height(b)-.11
   var forward=Vector2(sin(b.face),cos(b.face))*b.get("crawl",0.)
   critical=Gear.contact(start,a.aim,b.p+forward*.79,.34,neck,neck+.55)
   entry=Gear.contact(start,a.aim,b.p,b.r,floor_y,neck)
   if forward.length_squared()>.01:
    for side in [-1.,1.]:
     entry=minf(entry,Gear.contact(start,a.aim,b.p+forward*side*.53,b.r,floor_y,neck))
  else:
   var height=7. if b.k=="palace" else (4. if solid(b) or b.k=="treant" else 1.8)
   if b.k=="tower": height=Garrison.deck(b)
   if b.k=="dragon": height=4.9
   if b.k=="whelp":
    floor_y=Dragon.height(b,clock)-.72
    height=1.44
   var extent=RTS.Wall.STEP*.5+.01 if b.k=="rampart" else b.r
   entry=Gear.contact(start,a.aim,b.p,extent,floor_y,floor_y+height)
   if b.k!="whelp" and not solid(b) and start.y+a.aim.y*entry>floor_y+height*.69: critical=entry
  if weapon==Gear.SNIPER and b.k=="tower" and Garrison.staffed(b):
   var deck=floor_y+Garrison.deck(b)
   var hit=Gear.contact(start,a.aim,b.p,Garrison.RADIUS,deck,deck+Garrison.HEIGHT)
   if hit<minf(entry,dist):
    dist=hit
    target=b.crew
    post=b
    head=start.y+a.aim.y*hit>=deck+1.55
    continue
  if minf(entry,critical)>=dist: continue
  post=null
  dist=minf(entry,critical)
  target=b
  head=critical<=entry
 var end = start+a.aim*dist
 fx(a.p,Vector2(end.x,end.z),Color.CYAN if a.tuning[weapon]>0 else Color.YELLOW)
 if intercepted and not target:
  var defender=u[Roster.slot(1-a.t,Roster.WARRIOR)]
  defender.counter_until=clock+.25
  fx(Vector2(end.x,end.z),Vector2(end.x,end.z),Color("83e5ff"),.6)
 if target and active(target) and target.t!=a.t and target.get("shadow_until",0.)<=clock:
  # Resolve immunity on the actual shot. An earlier orb can land while
  # the player has the Star rifle equipped and must still deal damage.
  if target.k=="tower" and weapon==Gear.SNIPER:
   note(a,"Aim at the archer" if Garrison.staffed(target) else "Empty tower")
  else:
   var before=target.hp
   var critical_bonus=1.25 if target.k in Production.TROOPS else 2.25
   if head and target.k=="shooter" and Armor.NAMES[Armor.HELMET] in target.items:
    critical_bonus=1.+(critical_bonus-1.)*(1.-Armor.CRITICAL_RESIST)
   hurt(a,target,Gear.DAMAGE[weapon]*Gear.multiplier(a,weapon)*a.power*(critical_bonus if head else 1.))
   # Reflection can kill the attacker and clear their streak inside hurt().
   if a.hp>0 and target.hp<before: Shooter.impact(self,a,target,before,head)
   if post and target.hp<=0:
    post.erase("crew")
    note(u[Roster.king(post.t)],"Tower empty   ·   Send an archer")
    note(a,"Archer down   ·   Tower silenced")
 a.wait=Gear.RATE[weapon]

func govern(t):
 Bots.govern(self,t)

# Buy with earned gold only. Leave a player's inventory alone on disconnect.
func equip_bot(a):
 if a.claimed or a.hp<=0: return
 if a.role==Roster.SHOOTER:
  if not Gear.owned(a,Gear.CARBINE):
   if a.gold>=Gear.PRICE[Gear.CARBINE] and command(a.id,Cmd.BUY_GUN+Gear.CARBINE,a.p):
    Shooter.equip(a,Gear.CARBINE)
   return
  if a.items.size()>=2 and a.tuning[0]==0 and a.gold>=Gear.price(a,Cmd.TUNE)+Gear.COST[0]:
   command(a.id,Cmd.TUNE,a.p)
   return
  if not Gear.owned(a,2) and a.gold>=Gear.PRICE[2]:
   command(a.id,Cmd.BUY_GUN+2,a.p)
   return
 var build=Cmd.BOT_BUILDS[a.role]
 if a.items.size()<Cmd.ITEM_LIMIT:
  if a.role==Roster.SHOOTER:
   for item in build:
    var price=Armor.price(a,item-Cmd.HELMET)
    if price<0: continue
    if a.gold>=price: command(a.id,item,a.p)
    break
  elif a.gold>=Cmd.ITEM_COST: command(a.id,build[a.items.size()],a.p)
 if Roster.click_hero(a.role): Progress.bot(self,a)
 elif a.role==Roster.SHOOTER and a.items.size()==Cmd.ITEM_LIMIT:
  var action=Cmd.TUNE if a.tuning[0]<3 else Cmd.SWIFT_ARMOR
  var cost=Gear.price(a,action)
  # Hold enough gold for one standard refill when upgrading.
  if cost>=0 and a.gold>=cost+Gear.COST[0]: command(a.id,action,a.p)

func tick(dt):
 var start_us=Time.get_ticks_usec()
 var _result=prof_tick(dt)
 perf["tick"]=perf.get("tick",0)+(Time.get_ticks_usec()-start_us)
 return _result

func prof_tick(dt):
 if winner>=0: return
 clock+=dt
 for slot in [1,5]: Shooter.tick(self,u[slot])
 for team in 2: Warrior.advance(self,u[Roster.slot(team,Roster.WARRIOR)])
 Dragon.update(self)
 resolve_strikes()
 update_shrine(dt)
 while not feed.is_empty() and feed.back()[2]<clock: feed.pop_back()
 update_economy()
 # Turn off the central road before the opening fight. Later rotations
 # start from the battlefield and need less travel time.
 var depart=shrine.opens-(85 if shrine.round==0 else (20 if shrine.p.x!=0 else 14))
 var due=clock>=depart and shrine.owner<0
 for team in 2: Bots.plan(self,team,due and not crowns[team].fort.ready)
 # Vary initiative so one team does not always resolve attacks first.
 var turns=u.values()
 navigation.begin_turn()
 indexing=true
 for unit in turns: index_unit(unit)
 reverse_turn=not reverse_turn
 if reverse_turn: turns.reverse()
 for a in turns:
  if winner>=0: break
  tick_unit(a,dt)
  # Includes recalls, respawns, dashes and ordinary movement.
  if body_index.has(a.id):
   var i:int=body_index[a.id]
   if positions[i]!=a.p:
    positions[i]=a.p
    runs[i/RUN_SIZE]=runs[i/RUN_SIZE].expand(a.p)
 for hero in hero_contacts:
  if hero.id<Roster.SIZE and hero.role!=Roster.KING and hero.hp>0: separate_hero(hero)
 for group in [navigation.perf,Bots.perf,Vale.perf,Guardians.perf]:
  for key in group: perf["sub"+key]=perf.get("sub"+key,0)+group[key]
  group.clear()
 reset_index()
 if winner<0: Rescue.update(self)

# Also resolve contact when both actors have stopped to attack.
func separate_hero(a):
 var start_us=Time.get_ticks_usec()
 var _result=prof_separate_hero(a)
 perf["separate_hero"]=perf.get("separate_hero",0)+(Time.get_ticks_usec()-start_us)
 return _result

func prof_separate_hero(a):
 if a.k=="king": return
 for b in hero_contacts:
  if b.id==a.id or b.hp<=0: continue
  var radius:float=a.r+body_clearance(b)
  if a.p.distance_squared_to(b.p)>=radius*radius: continue
  var away=b.p.direction_to(a.p)
  if away==Vector2.ZERO: away=Vector2.RIGHT if a.id<b.id else Vector2.LEFT
  var q=Fort.constrain(self,a,clamp_map(b.p+away*(radius+.02)))
  if Vale.Isles.walkable(q) and not overlaps_solid(a,q) and q.distance_squared_to(b.p)>a.p.distance_squared_to(b.p): a.p=q

func update_economy():
 var start_us=Time.get_ticks_usec()
 var _result=prof_update_economy()
 perf["update_economy"]=perf.get("update_economy",0)+(Time.get_ticks_usec()-start_us)
 return _result

func prof_update_economy():
 if clock>=income:
  income+=2
  for bank in banks:
   for j in 3: bank[j]+= [3,2,1][j]
 if clock>=development:
  development+=1.
  for t in 2:
   Pop.update(self,t)
   Fort.develop(self,t)
  for t in 2: siege_reads[t].observe(self,t)
 if clock>=next_wave:
  next_wave+=8
  for t in 2:
   if not humans.has(Roster.king(t)): govern(t)
   Fort.plan(self,t)
   for slot in Roster.heroes(t):
    if not humans.has(slot): equip_bot(u[slot])

static func recovery_rate(a):
 return (.06 if a.p.distance_to(a.home)<9 else .018)+(.01 if "Bloom" in a.items else 0.)

func update_hero(a,dt):
 if a.target>=0 and (not u.has(a.target) or not active(u[a.target]) or not visible_to(u[a.target],a.t)): a.target=-1
 a.return_cd=maxf(0,a.return_cd-dt)
 for j in 4: a.cd[j]=maxf(0,a.cd[j]-dt)
 a.mana=minf(100,a.mana+dt*4)
 if a.hp<a.cap and clock>=a.get("recover_at",0.):
  a.hp=minf(a.cap,a.hp+dt*recovery_rate(a)*a.cap)
 if a.role==Roster.WIZARD and a.spell: return true
 return channel(a,dt)

func tick_unit(a,dt):
 var start_us=Time.get_ticks_usec()
 var _result=prof_tick_unit(a,dt)
 perf["tick_unit"]=perf.get("tick_unit",0)+(Time.get_ticks_usec()-start_us)
 return _result

func prof_tick_unit(a,dt):
 # Fallen heroes and persistent vines return before normal combat timers.
 if a.hit>0: a.hit=maxf(0.,a.hit-dt)
 if a.life>0:
  a.life-=dt
  if a.life<=0: a.hp=0
 if a.hp<=0:
  if a.id<Roster.SIZE:
   if a.role==Roster.KING: return
   a.respawn-=dt
   if a.respawn<=.00001: Rescue.revive(self,a)
  elif a.k!="palace":
   if a.k in BASES or a.k in ["wall","tree","mountain","gold"]: navigation.invalidate()
   navigation.routes.erase(a.id)
   navy.routes.erase(a.id)
   navy.passengers.erase(a.id)
   u.erase(a.id)
  return
 if a.k=="vine":
  a.wait=maxf(0.,a.wait-dt)
  return Wizard.Forest.tick(self,a)
 if a.k in SITES:
  Vale.refresh(self,a)
  return
 for key in ["wait","shield","blind","boost"]: a[key]=maxf(0,a[key]-dt)
 if a.k=="tower":
  if not Garrison.staffed(a): return
  a.crew.hit=maxf(0.,a.crew.hit-dt)
 var hero = a.id<Roster.SIZE
 var player = humans.has(a.id)
 if a.k=="shooter":
  Shooter.step(a,dt,clock)
  if clock>=a.get("supply_at",0.):
   a.supply_at=clock+.35
   Gear.restock(self,a)
   if not player: Shooter.bot_supply(self,a)
 if hero and a.has("return_until"):
  if clock>=a.return_until or a.p.distance_squared_to(a.home)>=Rescue.RETURN_RADIUS*Rescue.RETURN_RADIUS:
   a.erase("return_until")
 if hero and update_hero(a,dt): return
 if a.k in ["dragon","whelp"]:
  Dragon.tick(self,a,dt)
  return
 if a.blind>0 or a.get("stun_until",0.)>clock:
  if a.has("camp"): Guardians.cancel(self,a)
  return
 if a.k in ["warship","transport"]: return navy.tick(self,a,dt)
 var stats = troop_stats(a)
 if stats[3]==0: return
 var speed = stats[1]*(1.65 if a.boost>0 or a.has("return_until") else 1.)
 if hero and Tonics.active(a,clock)==2: speed=maxf(speed,stats[1]*1.15)
 if speed>0 and a.t<2:
  var leader=u[Roster.slot(a.t,Roster.WARRIOR)]
  if not Warrior.front(leader) and Warrior.covers(leader,a): speed*=1.08
 if a.get("swift_until",0.)>clock: speed=maxf(speed,stats[1]*Warrior.SWIFT)
 if a.get("slow_until",0.)>clock: speed*=.6
 if hero and Roster.click_hero(a.role):
  speed*=1.12 if "Striders" in a.items else 1.
  if clock>=a.get("recover_at",0.) and not a.has("return_until"): speed*=1.4
 if speed>0: speed*=Vale.speed(a.p)
 if a.k=="siege" and Arcana.elevation(crowns,a.p)>0: speed*=.4
 if Warrior.forced(self,a): return Warrior.obey(self,a,stats,speed,dt)
 if a.get("dance_until",0.)>clock:
  var focus=u.get(a.target)
  var destination=a.goal if player else plan_turn(a,hero,player).destination
  if focus and active(focus): destination=focus.p
  walk(a,destination,dt,speed*.3)
  return
 if a.has("camp"):
  Guardians.tick(self,a,dt,speed)
  return
 if hero and not player and Rescue.carried(self,a):
  walk(a,Rescue.shrine(a.t),dt,speed)
  return
 if player and Roster.mouse_look(a.role):
  if clock-a.stamp>.45:
   a.move=Vector2.ZERO
   a.fire=false
  speed*=Shooter.pace(a)
  direct_step(a,a.p+a.move,dt,speed)
  a.face=atan2(a.aim.x,a.aim.z)
  if not a.fire: a.release_fire=false
  if not a.release_fire and (a.fire or a.buffer_until>=clock): Shooter.trigger(self,a)
  return
 if a.has("directive"): return RTS.step(self,a,dt,speed,stats)
 if a.k=="villager":
  Vale.work(self,a,dt,speed)
  return
 if hero and not player and a.role==2 and Wizard.Forest.elf(a) and Progress.ready(a,2) and a.mana<20 and clock>=a.get("recover_at",0.) and Wizard.Forest.sanctuary(self,a.p):
  command(a.id,2,a.p)
  if a.spell: return
 if hero and not player and a.role==2 and Progress.ready(a,0) and a.mana>=Wizard.COST:
  heal_lowest_ally(a)
  if a.spell: return
 var plan=plan_turn(a,hero,player)
 var enemy=select_target(a,stats,plan,hero,player)
 if plan.raiding: enemy=approach_gate(a,plan,enemy)
 if enemy:
  var gap=a.p.distance_to(enemy.p)-enemy.r
  if hero and not player:
   gap=use_bot_skills(a,enemy,gap,plan)
   if enemy.hp<=0 or a.get("dance_until",0.)>clock or (a.role==Roster.WIZARD and a.spell): return
  if gap<=stats[2] and a.wait<=0: basic_attack(a,enemy,stats,hero)
  if (not player and (not plan.runner or gap>stats[2] or a.p.distance_to(shrine.p)<SHRINE_RADIUS)) or (Roster.click_hero(a.role) and a.target==enemy.id):
   if not plan.crossing and not plan.screening and not plan.intercepting and ((not plan.escort and not plan.rallying) or a.p.distance_to(plan.destination)<4.):
    plan.destination=enemy.p if gap>stats[2] else a.p
 if hero and not player and a.role!=3:
  plan.destination=avoid_strikes(a,plan.destination)
 if speed>0 and (not player or not Roster.mouse_look(a.role)): walk(a,plan.destination,dt,speed)

func heal_lowest_ally(a):
 var injured=null
 var lowest=.7
 for id in Roster.members(a.t):
  var friend=u[id]
  if friend.hp>0 and friend.hp/friend.cap<lowest and friend.p.distance_to(a.p)<=18:
   lowest=friend.hp/friend.cap
   injured=friend
 if injured:
  if not Arcana.human(a) or Arcana.orb_ready(a,clock): command(a.id,0,injured.p)
  elif a.hp<a.cap*.6: command(a.id,Cmd.MEND,a.p)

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
 var screening=false
 var intercepting=false
 var defending_keep=false

func plan_turn(a,hero:bool,player:bool) -> TurnPlan:
 var start_us=Time.get_ticks_usec()
 var _result=prof_plan_turn(a,hero,player)
 perf["plan_turn"]=perf.get("plan_turn",0)+(Time.get_ticks_usec()-start_us)
 return _result

func prof_plan_turn(a,hero:bool,player:bool) -> TurnPlan:
 var plan=TurnPlan.new()
 plan.destination = a.home if a.t==2 else crowns[a.t].orders[0]
 if a.k=="siege" and a.t<2 and expeditions[a.t].get("engine",-1)==a.id and not humans.has(Roster.king(a.t)):
  plan.directed=true
  plan.crossing=true
  plan.destination=expeditions[a.t].dock
  return plan
 var group_index=Kingdoms.group(a.k)
 if group_index>0 and a.t<2:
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
 plan.directed=group_index>0 and a.t<2 and humans.has(Roster.king(a.t)) and plan.destination!=Fort.point(1-a.t,Fort.KEEP)
 plan.hunting=plan.mission!=null and plan.mission.dragon
 plan.clearing=plan.mission!=null and plan.mission.camp>=0
 if a.has("royal"):
  plan.destination=a.home
  plan.guarding=true
 elif hero and not player and a.role!=3 and not plan.escort and not plan.rallying:
  if fort.alarm>clock and (a.role==2 or fort.rally_home>clock):
   a.task=Bots.Task.DEFEND
   plan.runner=false
   plan.defending_keep=not Fort.living(self,fort.gate)
   var inside=plan.defending_keep or fort.rally_home>clock
   plan.destination=Fort.point(a.t,Fort.FRONT+3. if inside else Fort.FRONT-2.)
   if a.p.distance_to(a.home)>30 and a.return_cd<=0 and a.recall<=0: command(a.id,Cmd.RECALL,a.home)
  elif Dragon.seeking(self,a.t):
   plan.hunting=true
   plan.runner=false
   a.task=Bots.Task.DRAGON
   plan.destination=Dragon.DEN
  elif not plan.runner and a.role==Roster.SHOOTER and siege_reads[a.t].assign(self,a,plan):
   return plan
  elif not plan.runner and fort.focus>=0 and u.has(fort.focus):
   plan.destination=u[fort.focus].p
   plan.clearing=true
   a.task=Bots.Task.CLEAR
  elif not plan.runner and fort.ready:
   plan.raiding=true
   a.task=Bots.Task.RAID
   plan.destination=Fort.point(1-a.t,81.)
  elif not plan.runner: plan.destination=Vector2(24*(1-2*a.t),(a.role-1)*2.5)
 elif a.t<2 and not hero and not plan.directed and not plan.guarding and not fort.ready:
  plan.destination=Vector2(18*(1-2*a.t),0)
 return plan

# Keep spawn-order tie breaking. Only test sight lines for candidates
# that beat the current score.
func select_target(a,stats,plan:TurnPlan,hero:bool,player:bool):
 var start_us=Time.get_ticks_usec()
 var _result=prof_select_target(a,stats,plan,hero,player)
 perf["select_target"]=perf.get("select_target",0)+(Time.get_ticks_usec()-start_us)
 return _result

func prof_select_target(a,stats,plan:TurnPlan,hero:bool,player:bool):
 # Finish the approach instead of stopping in lane for a ranged duel.
 if plan.hunting and a.p.distance_to(Dragon.DEN)>Dragon.RADIUS: return null
 var enemy = null
 var best = 999.
 var aggro = maxf(12,stats[2])
 if a.t==2: aggro=7.
 if player: aggro=stats[2]
 # Manual locks can select a target beyond ordinary attack range.
 # Pad the squared-distance filter for rounding at the range boundary.
 var reach=INF if player else aggro+max_radius+.001
 for b in opponents_of(a.t,a.p,reach):
  if b.hp<=0: continue
  var d = a.p.distance_to(b.p)-b.r
  if d>aggro and (not player or a.target!=b.id): continue
  if Gear.concealed(b,d+b.r): continue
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
  var score = d+(3. if hero and not player and b.has("summoner") else 0.)-(25 if b.k=="king" else 0)-(30 if player and a.target==b.id else 0)
  if plan.clearing and plan.mission and b.get("camp",-1)==plan.mission.camp: score-=16.
  # A close decoy outside the door should not draw the defender off a raider.
  if plan.defending_keep and b.id<Roster.SIZE and Fort.inside(a.t,b.p): score-=18.
  if plan.intercepting and b.k=="siege": score-=24.
  if plan.raiding and b.has("royal"): score-=20.
  if plan.hunting and a.k=="shooter" and b.k=="whelp": score-=30.
  if score<best and not strikes.is_empty() and Gear.obscured(strikes,a.p,b.p): continue
  if score<best and stats[2]>6 and d<=stats[2] and blocked(a,b): continue
  if score<best:
   best=score
   enemy=b
 if a.k=="siege" and crowns[a.t].fort.ready and not plan.guarding and (not plan.directed or plan.destination.distance_to(Fort.point(1-a.t,Fort.KEEP))<5):
  return siege_target(a,palaces[1-a.t],stats[2])
 return enemy

# Both group and individual orders breach ramparts first. The gate itself
# absorbs its share through Fort.intercept when damage reaches the keep.
func siege_target(engine,keep,reach):
 if keep and engine.p.distance_to(keep.p)<reach+keep.r+30.:
  var obstruction=RTS.Wall.obstruction(self,engine,keep)
  if obstruction: return obstruction
 return keep

func approach_gate(a,plan:TurnPlan,enemy):
 if not Fort.inside(1-a.t,a.p):
  var gate=crowns[1-a.t].fort.gate
  if Fort.living(self,gate) and a.p.distance_to(u[gate].p)<16: enemy=u[gate]
  elif not Fort.living(self,gate):
   # Walk through the door while firing. Ranged heroes otherwise stop
   # outside forever when a defender or passing wave is in reach.
   var local=a.p-Fort.Isles.offset(1-a.t)
   var advance=local.x*(1-2*a.t)
   plan.crossing=advance>0. or a.hp>a.cap*.5
   if advance<42.:
    # Move along the open shoulder of the road, away from the siege column.
    plan.destination=Fort.point(1-a.t,47.,3.*(1-2*a.t))
   else:
    plan.destination=Fort.point(1-a.t,Fort.FRONT+4. if absf(local.y)<1.8 else Fort.FRONT-3.)
 return enemy

func use_bot_skills(a,enemy,gap,plan:TurnPlan):
 if a.role==0:
  if not solid(enemy):
   if Warrior.front(a):
    if enemy.get("shadow_until",0.)>clock:
     if gap<15: command(a.id,2,enemy.p)
     return gap
    if gap<Warrior.CRY_RANGE[Warrior.cry_index(a)] and gap>3: command(a.id,0,enemy.p)
    if gap<4.5 and not Warrior.locked(self,enemy): command(a.id,1,enemy.p)
    if gap<4 and a.guard_until<=clock: command(a.id,3,enemy.p)
    if gap<15 and a.dance_until<=clock: command(a.id,2,enemy.p)
   else:
    if gap<(30 if enemy.k=="shooter" else 8): command(a.id,0,enemy.p)
    if gap<(14 if enemy.k=="shooter" else 6) and enemy.id<Roster.SIZE: command(a.id,3,enemy.p)
    if gap<19: command(a.id,1,enemy.p)
    if enemy.hp>0 and not plan.runner and not plan.rallying and gap>5 and gap<(20 if enemy.k=="shooter" else 10):
     command(a.id,2,enemy.p)
     gap=a.p.distance_to(enemy.p)-enemy.r
 if enemy.hp<=0: return gap
 if a.role==2:
  Wizard.bot_response(self,a,enemy,gap)
  if Arcana.human(a):
   Arcana.bot(self,a,enemy,gap)
   return gap
  if Wizard.Forest.elf(a):
   Wizard.Forest.bot(self,a,enemy,gap)
   return gap
  Wizard.Resonance.bot(self,a,enemy,gap)
 if a.role==1:
  if gap<16: command(a.id,0,enemy.p)
  if a.cd[3]<=0 and gap<12 and a.hp<a.cap*.65:
   command(a.id,3,a.p+(a.p-enemy.p).normalized()*7.)
 return gap

# A veteran Wizard's bolt splashes through packed ranks, never across cover.
func formation_strike(a,enemy,damage):
 if a.level<=10 or enemy.k not in Production.TROOPS or enemy.t!=1-a.t: return
 var radius=6.
 var extra=damage*.55*inverse_lerp(10.,float(MAX_LEVEL),float(a.level))
 for b in opponents_of(a.t,enemy.p,radius+.01):
  if b.t!=enemy.t or b.id==enemy.id or b.hp<=0 or b.k not in Production.TROOPS: continue
  if b.p.distance_squared_to(enemy.p)>radius*radius or heavy_armor(b) or blocked(enemy,b): continue
  hurt(a,b,extra)

func basic_attack(a,enemy,stats,hero:bool):
 var dir = enemy.p-a.p
 a.face=atan2(dir.x,dir.y)
 if a.k=="shooter":
  var height=1.3 if enemy.id<Roster.SIZE else .95
  if enemy.k=="whelp": height=Dragon.height(enemy,clock)
  elif enemy.k=="dragon": height=2.45
  elif enemy.k=="tower" and a.weapon==Gear.SNIPER and Garrison.staffed(enemy): height=Garrison.deck(enemy)+1.15
  elif enemy.k=="shooter": height=lerpf(height-.53*enemy.duck,.4,enemy.crawl)+enemy.lift
  if enemy.k not in ["siege","warship","transport","whelp"]: height+=Arcana.elevation(crowns,enemy.p)
  a.aim=Vector3(dir.x,height-Shooter.eye(a)-Arcana.elevation(crowns,a.p),dir.y).normalized()
  Shooter.trigger(self,a)
  return
 if a.k=="wizard" and not solid(enemy) and a.mana<100:
  a.mana=minf(100,a.mana+Wizard.REFUND)
  a.refund_until=clock+.45
 # A demolished building ceases to be solid during hurt(). Classify it first.
 var steal=hero and "Fang" in a.items and not solid(enemy) and enemy.k not in ["vine","king"]
 var previous_hp=enemy.hp
 var multiplier=a.power if hero else (Cmd.Invest.attack(crowns[a.t].fort,a) if a.t in [0,1] else 1.)
 var base=stats[3]
 if a.k=="wizard" and not solid(enemy): base+=Wizard.bolt_bonus(a)
 if a.k=="warrior" and Warrior.front(a) and not solid(enemy): base+=2
 var damage=base*multiplier
 if hero and Roster.click_hero(a.role) and not solid(enemy): damage+=Progress.opening_damage(a)
 if hero and a.role==Roster.WIZARD:
  if enemy.k in ["shooter","warrior"]: damage*=.8
  else: formation_strike(a,enemy,damage)
 hurt(a,enemy,damage*(4 if a.k=="siege" and enemy.k in BASES else 1))
 a.wait=stats[4]
 if hero and "Quicksilver" in a.items: a.wait/=1.18
 if steal and a.hp>0:
  a.hp=minf(a.cap,a.hp+maxf(0.,previous_hp-enemy.hp)*.1)
 if a.k=="warrior":
  a.swing_until=clock+.27
  if a.swift_until>clock: a.wait/=Warrior.SWIFT
 fx(a.p,enemy.p,Color("ffc560") if a.t!=1 else Color("ff7465"))

func avoid_strikes(a,dest:Vector2) -> Vector2:
 for strike in strikes:
  if u[strike.source].t==a.t or strike.ends-clock>strike.duration*.7: continue
  var away=strike.p.direction_to(a.p)
  if away==Vector2.ZERO: away=Vector2.RIGHT if a.t==0 else Vector2.LEFT
  if a.p.distance_to(strike.p)<strike.r+a.r+.2:
   return strike.p+away*(strike.r+a.r+.4)
 return dest

static var perf={}
