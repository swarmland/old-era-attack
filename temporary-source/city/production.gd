extends RefCounted

# Indices follow the ten numbered shortcuts, then the separate farm button.
# commands.gd translates these into stable network action IDs.
enum { VILLAGER, SOLDIER, ARCHER, SCOUT, CAVALRY, SIEGE, ARMORY, STABLE, ACADEMY, TOWER, FARM }
enum { GOLD, WOOD, STONE }
enum { RESIDENT, CONVERSION, BUILDING }
const CATALOG=[
 {kind="villager",cost=20,stone=0,source=RESIDENT,needs=[],hint="Gathers nearby resources"},
 {kind="soldier",cost=30,stone=0,source=CONVERSION,needs=[ARMORY]},
 {kind="archer",cost=35,stone=0,source=CONVERSION,needs=[ARMORY]},
 {kind="scout",cost=25,stone=0,source=RESIDENT,needs=[STABLE]},
 {kind="cavalry",cost=60,stone=0,source=RESIDENT,needs=[STABLE,ACADEMY]},
 {kind="siege",cost=80,stone=20,source=CONVERSION,needs=[ARMORY,ACADEMY]},
 {kind="armory",cost=65,stone=0,source=BUILDING,needs=[],hint="Unlocks infantry and archers"},
 {kind="stable",cost=70,stone=0,source=BUILDING,needs=[],hint="Unlocks scouts and cavalry"},
 {kind="academy",cost=100,stone=20,source=BUILDING,needs=[],hint="Unlocks cavalry and siege"},
 {kind="tower",cost=55,stone=20,source=BUILDING,needs=[],hint="Defends the city"},
 {kind="farm",cost=45,stone=0,source=BUILDING,needs=[],hint="Grows grain for the castle"}
]

# The census and age bonuses use the same unit kinds as training.
const TROOPS=[CATALOG[SOLDIER].kind,CATALOG[ARCHER].kind,CATALOG[SCOUT].kind,CATALOG[CAVALRY].kind,CATALOG[SIEGE].kind]
# Alternate sides of the road in mirrored pairs. Only successful training
# advances this city's formation, independent of all other spawns.
const MUSTER_OFFSETS=[-2,2,-4,4,-1,1,-3,3,0]
const JOBS=[CATALOG[VILLAGER].kind]+TROOPS

static func resource(item) -> int:
 return WOOD if item.source==BUILDING else GOLD

static func affordable(bank,index:int) -> bool:
 var item=CATALOG[index]
 return bank[resource(item)]>=item.cost and bank[STONE]>=item.stone

static func unlocked(fort,index:int) -> bool:
 return index!=SIEGE or fort.ready

static func building_name(index:int) -> String:
 return "university" if index==ACADEMY else CATALOG[index].kind

static func hint(sim,t,index:int) -> String:
 var item=CATALOG[index]
 var crown=sim.crowns[t]
 if item.source==RESIDENT and crown.town.idle==0:
  if index==VILLAGER and not sim.has(t,"villager"): return "Emergency worker   ·   Reassign a troop or settle one worker"
  return "Need an idle resident   ·   Check food and water"
 if not unlocked(crown.fort,index): return "Requires assault readiness, armory and university"
 if item.has("hint"): return item.hint
 var parts=[]
 for building in item.needs: parts.append(building_name(building))
 if item.source==CONVERSION: parts.append("villager")
 parts[0]=parts[0].capitalize()
 var text=" + ".join(parts)
 if sim.Kingdoms.SPECIALTY[crown.race]==item.kind: text+="   ·   "+sim.Kingdoms.ARMY[crown.race]
 return text

static func radius(sim,index:int) -> float:
 return sim.STATS[CATALOG[index].kind][5]

static func placement_error(sim,t,index:int,p:Vector2) -> String:
 if p.distance_to(sim.Fort.point(t,sim.Fort.KEEP))>27:
  for town in sim.u.values():
   if town.k=="settlement" and town.t==t and town.hp>0 and town.p.distance_to(p)<=27.:
    return "" if sim.open_space(p,radius(sim,index)) else "Choose open ground"
  return "Build near a keep or settlement"
 var local=p-sim.Fort.Isles.offset(t)
 if absf(local.x)>70. and absf(local.x)<102. and absf(local.y)<12.: return "Leave the castle and gate clear"
 if index==FARM and absf(local.y)<13.: return "Farm beside the castle walls"
 if sim.Rescue.reserved(p,radius(sim,index)): return "Keep the resurrection shrine clear"
 if not sim.open_space(p,radius(sim,index)): return "Choose open ground"
 return ""

static func prerequisite_error(sim,t,index:int) -> String:
 var item=CATALOG[index]
 var bank=sim.banks[t]
 if not affordable(bank,index):
  var missing=STONE if bank[STONE]<item.stone else resource(item)
  return "Need more "+sim.Vale.RESOURCES[missing].to_lower()
 if not unlocked(sim.crowns[t].fort,index): return "Develop your kingdom before training siege"
 for building in item.needs:
  if not sim.has(t,CATALOG[building].kind):
   var article="an " if building==ARMORY else "a "
   return "Build "+article+building_name(building)+" first"
 return ""

# Preserve spawn-order tie breaking. Prefer automatic workers over manual
# assignments, protect food deliveries, and use a rally reservation last.
static func conversion_worker(sim,king):
 var queued=sim.rallies[king.t].get(king.id,{}).get("worker",-1)
 var worker=null
 for b in sim.u.values():
  if b.k!="villager" or b.t!=king.t or b.hp<=0 or b.id==queued: continue
  if b.has("directive"): continue
  if not worker: worker=b
  if sim.Pop.farming(sim,b): continue
  if sim.Pop.farming(sim,worker) or not b.manual: worker=b
 if worker: return worker
 var reserve=sim.u.get(queued)
 if reserve and reserve.k=="villager" and reserve.t==king.t and reserve.hp>0: return reserve
 return null

# No mutation until all costs, staffing and placement checks have passed.
static func order(sim,king,index:int,p:Vector2,origin=null,chosen=null) -> bool:
 if index<0 or index>=CATALOG.size() or not p.is_finite(): return false
 var t=king.t
 var item=CATALOG[index]
 if item.source==BUILDING: return sim.RTS.build(sim,king,[],index,p)
 var town=sim.crowns[t].town
 var error=prerequisite_error(sim,t,index)
 var replaced_unit=null
 var use_idle=false
 if error=="":
  match item.source:
   CONVERSION:
    replaced_unit=chosen if chosen else conversion_worker(sim,king)
    if not replaced_unit: error="Train a villager first"
   RESIDENT:
    if town.idle>0: use_idle=true
    elif index==VILLAGER and not sim.has(t,"villager"):
     # Recover after losing the last carrier. Reassign a troop before settling.
     for b in sim.u.values():
      if sim.Pop.resident(b,t) and not b.has("royal"):
       replaced_unit=b
       break
     if not replaced_unit and sim.Pop.census(sim,t)>=sim.Pop.capacity(sim,t): error="Need water for a new settler"
    else: error="No idle residents   ·   Check food and water"
 if error!="":
  sim.note(king,error)
  return false
 var offset=MUSTER_OFFSETS[sim.muster_index[t]]*(1-2*t)
 p=sim.Fort.point(t,sim.Fort.MUSTER,offset)
 if origin and origin.k!="palace":
  var found=false
  for i in 16:
   p=origin.p+Vector2.from_angle((i+offset)*PI/8.)*(origin.r+1.6)
   if sim.open_space(p,radius(sim,index)) and sim.clamp_map(p)==p:
    found=true
    break
  if not found:
   sim.note(king,"Clear the muster area")
   return false
 sim.muster_index[t]=(sim.muster_index[t]+1)%MUSTER_OFFSETS.size()
 if use_idle: town.idle-=1
 if replaced_unit: replaced_unit.hp=0
 sim.banks[t][resource(item)]-=item.cost
 sim.banks[t][STONE]-=item.stone
 var recruit=sim.spawn(item.kind,t,p)
 if origin:
  if origin.has("rally_point"): sim.RTS.assign(sim,king,recruit,sim.RTS.MARCH,origin.rally_point,-1)
  elif recruit.k in TROOPS: sim.RTS.assign(sim,king,recruit,sim.RTS.HOLD,p,-1)
 sim.fx(p,p,Color.GOLD,2)
 return true
