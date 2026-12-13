extends RefCounted

const Roster=preload("res://roster.gd")
const Sight=preload("res://sight.gd")

# This is the network disclosure boundary. Never pass the authoritative match
# to the network encoder. Each side has an independent stream and baseline.
const VISIBLE_FIELDS=[
 "lift","duck","id","t","k","p","hp","cap","r","face","hit","wait","shield","recall","streak",
 "gate","royal","school","phase","camp","kind","casting","mark_end","mark_team",
 "slow_until","pressure","pressure_until","swing_until","crop","wet"
]
var sight=Sight.new()

func build(sim,team:int,pending:Array) -> Dictionary:
 var units=sim.u.values()
 sight.rebuild(sim,units,team)
 var view={u={},banks=[[0,0,0,0],[0,0,0,0]],crowns=[{},{}],clock=sim.clock,winner=sim.winner,
  humans=sim.humans,shrine=sim.shrine,feed=sim.feed,notices={},strikes=[],effects=[],raid=raid_summary(sim)}
 view.banks[team]=sim.banks[team]
 view.crowns[team]=sim.crowns[team]
 var enemy=sim.crowns[1-team]
 # Gate health and remaining guard count are public assault objectives.
 var breached=not sim.Fort.living(sim,enemy.fort.gate)
 var fort={gate=enemy.fort.gate,keep=enemy.fort.keep,guard_count=sim.Fort.guards(sim,1-team) if breached else 0}
 view.crowns[1-team]={race=enemy.race,fort=fort,town={}}
 for id in sim.notices:
  if Roster.valid(id) and Roster.team(id)==team: view.notices[id]=sim.notices[id]
 for b in units:
  if b.t==team:
   view.u[b.id]=b
   continue
  var seen=sight.contains(b.p)
  if b.k in sim.SITES:
   var site=b.duplicate()
   if not seen:
    site.stock=site.capacity
    site.ready_at=0.
    site.guards=[]
   view.u[b.id]=site
  elif Roster.valid(b.id):
   view.u[b.id]=opponent(sim,b,seen)
  elif seen or b.k=="palace" or b.has("gate"):
   view.u[b.id]=appearance(b)
 for effect in pending:
  if sight.contains(effect[0]) and sight.contains(effect[1]): view.effects.append(effect)
 for strike in sim.strikes:
  var source=sim.u.get(strike.source)
  if source and (source.t==team or sight.contains(strike.p)):
   view.strikes.append({side=source.t,p=strike.p,r=strike.r,ends=strike.ends,duration=strike.duration})
 return view

func appearance(b) -> Dictionary:
 var unit={job=-2 if b.job==-2 else -1}
 for key in VISIBLE_FIELDS:
  if b.has(key): unit[key]=b[key]
 if b.k=="villager": unit.cargo=int(b.cargo>0)
 return unit

func opponent(sim,b,seen:bool) -> Dictionary:
 # Stable slots are required for the scoreboard. A hidden slot has no live
 # coordinates or health and cannot act as a unit in rendering or previews.
 var unit=appearance(b) if seen else {id=b.id,t=b.t,k=b.k,hp=0.,p=Vector2.ZERO,r=b.r,face=0.,job=-1,recall=0.,hidden=true}
 unit.merge({role=b.role,kills=b.kills,deaths=b.deaths,assists=b.assists,captures=b.captures})
 if b.role==Roster.KING: unit.alive=b.hp>0
 else: unit.lineage=b.lineage
 if seen and b.role==Roster.WIZARD and b.spell:
  unit.spell={ends=b.spell.ends,duration=b.spell.duration}
 if seen and b.role==Roster.WARRIOR and maxf(b.guard_until,b.counter_until)>sim.clock:
  unit.guard_dir=b.guard_dir
  unit.guard_until=b.guard_until
  unit.counter_until=b.counter_until
 if b.role==Roster.SHOOTER:
  unit.haven_until=0.
  if b.haven_until>sim.clock and sight.contains(b.haven):
   unit.haven=b.haven
   unit.haven_until=b.haven_until
 return unit

func raid_summary(sim) -> Dictionary:
 var raid=sim.raid
 var seen=sight.contains(sim.Dragon.DEN)
 return {id=raid.id if seen else -1,awake=sim.Dragon.awake(sim),opens=raid.opens,owner=raid.owner,until=raid.until,
  fight=seen and raid.fight,angry=seen and raid.angry,brood=raid.brood if seen else []}
