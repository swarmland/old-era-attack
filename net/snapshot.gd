extends RefCounted
const Armor=preload("res://sim/shooter_armor.gd")
const Gear=preload("res://sim/arsenal.gd")
const Loadouts=preload("res://sim/loadouts.gd")
const Roster=preload("res://sim/roster.gd")

# Keep the legacy wire order. Both directions use this list. Rally orders
# travel separately per team, while this payload is compressed once per tick.
const FIELDS = [
 "u", "banks", "clock", "winner", "effects", "notices", "humans",
 "shrine", "strikes", "feed", "crowns", "raid"
]
const COMPRESSION=FileAccess.COMPRESSION_ZSTD
const MAX_BYTES = 2_000_000

static func encode(sim, pending_effects:Array,unit_delta=null) -> PackedByteArray:
 var state=[]
 for field in FIELDS:
  if field=="u" and unit_delta!=null: state.append(unit_delta)
  elif field=="effects": state.append(pending_effects)
  else: state.append(sim.get(field))
 return var_to_bytes(state)

static func decode(data:PackedByteArray, length:int) -> Array:
 if length<=0 or length>MAX_BYTES or data.is_empty() or data.size()>MAX_BYTES: return []
 var raw=data.decompress(length,COMPRESSION)
 if raw.size()!=length: return []
 var state=bytes_to_var(raw)
 return state if state is Array else []

static func number(value) -> bool:
 return value is int or (value is float and is_finite(value))

static func valid_spell(hero,friendly):
 var spell=hero.get("spell")
 if not spell is Dictionary or hero.role!=Roster.WIZARD or hero.get("hidden",false): return false
 if spell.is_empty(): return true
 if not number(spell.get("ends")) or not number(spell.get("duration")) or spell.duration<=0: return false
 if not friendly: return spell.size()==2
 if not spell.get("slot") is int or spell.slot<0 or spell.slot>3: return false
 if not spell.get("action") is int or not number(spell.get("rad")): return false
 return spell.get("q") is Vector2 and spell.q.is_finite()

static func valid_progress(hero):
 if hero.has("ranks"):
  if not hero.ranks is Array or hero.ranks.size()!=4: return false
  for i in 4:
   var rank=hero.ranks[i]
   if not rank is int or rank<0 or rank>(3 if i==3 else 4): return false
  if not hero.get("forged") is int or hero.forged<0 or hero.forged>15: return false
 if hero.has("receipt"):
  var r=hero.receipt
  if not r is Dictionary or not number(r.get("at")) or not r.get("hero") is bool or not r.get("assist") is bool: return false
  for key in ["gold","xp","count"]:
   if not r.get(key) is int or r[key]<0: return false
 return true

static func valid_kit(a):
 if not a.get("items") is Array or a.items.size()>Armor.NAMES.size(): return false
 for piece in a.items:
  if piece not in Armor.NAMES or a.items.count(piece)!=1: return false
 if not a.get("owned") is int or not a.get("weapon") is int or not Gear.owned(a,a.weapon): return false
 if not a.get("boots") is int or a.boots<0 or a.boots>3 or not a.get("caches") is Dictionary: return false
 if not number(a.get("smoke_at")) or not a.get("prone") is bool or not number(a.get("crawl")): return false
 for key in ["ammo","reserve","tuning"]:
  if not a.get(key) is Array or a[key].size()!=Gear.NAMES.size(): return false
  for i in a[key].size():
   var cap=3
   if key=="ammo": cap=Gear.CAPACITY[i]
   if key=="reserve": cap=Gear.RESERVE[i]
   if not a[key][i] is int or a[key][i]<0 or a[key][i]>cap: return false
 return true

static func valid_units(units:Dictionary,slot:int) -> bool:
 for id in units:
  var b=units[id]
  if not id is int or id<0 or not b is Dictionary or b.get("id")!=id: return false
  if not b.get("p") is Vector2 or not b.p.is_finite(): return false
  if b.get("t") not in [0,1,2] or not b.get("k") is String or not number(b.get("hp")): return false
  if not b.has_all(["r","face","job"]): return false
  if b.get("hidden",false):
   if not Roster.valid(id) or Roster.allies(id,slot) or b.hp!=0: return false
  elif not number(b.get("cap")) or b.cap<=0: return false
 var carriers={}
 for id in Roster.SIZE:
  var hero=units.get(id)
  if not hero or hero.t!=Roster.team(id) or hero.get("role")!=Roster.role(id): return false
  if hero.k!=Roster.ROLES[hero.role]: return false
  if hero.role!=Roster.KING:
   if not hero.get("lineage") is int or hero.lineage<0 or hero.lineage>=Loadouts.count(hero.role): return false
  if not valid_progress(hero): return false
  if hero.role==Roster.SHOOTER and hero.has("weapon"):
   if not hero.weapon is int or hero.weapon<0 or hero.weapon>=Gear.NAMES.size(): return false
   for key in ["drawing","loading","shot_at"]:
    if not number(hero.get(key)): return false
  if hero.has("spell") and not valid_spell(hero,Roster.allies(slot,id)): return false
  if hero.has("shower") or hero.has("drain"):
   if Roster.allies(slot,id) or not hero.get("spell",{}): return false
   if hero.has("shower") and (hero.has("drain") or not hero.shower is Dictionary or not hero.shower.get("rest") is bool): return false
   var area=hero.get("shower",hero.get("drain"))
   if not area is Dictionary or not area.get("p") is Vector2 or not area.p.is_finite(): return false
   if not number(area.get("r")) or area.r<=0: return false
  if Roster.allies(slot,id) and hero.role==Roster.WIZARD and not hero.has("spell"): return false
  if hero.has("carrier"):
   var helper=hero.carrier
   if not helper is int or not Roster.valid(helper) or not Roster.allies(id,helper) or carriers.has(helper): return false
   if Roster.role(helper)==Roster.KING or hero.role==Roster.KING or hero.hp>0 or units.get(helper,{}).get("hp",0)<=0: return false
   if hero.get("hidden",false): return false
   if not number(hero.get("respawn")) or hero.respawn<=0: return false
   carriers[helper]=true
  if Roster.allies(slot,id):
   if hero.role==Roster.SHOOTER and not valid_kit(hero): return false
   if not number(hero.get("respawn")): return false
   if hero.respawn>0 and (not number(hero.get("respawn_time")) or hero.respawn_time<=0): return false
   if not hero.get("cd") is Array or hero.cd.size()!=4: return false
   for cooldown in hero.cd:
    if not number(cooldown): return false
 return true

static func valid_orders(orders:Dictionary,slot:int) -> bool:
 for id in orders:
  var order=orders[id]
  if not id is int or not Roster.allies(slot,id) or not order is Dictionary: return false
  if not order.get("p") is Vector2 or not order.p.is_finite() or not order.get("title") is String: return false
  if not number(order.get("started")) or not number(order.get("ends")) or order.ends<=order.started: return false
  for field in ["helper","worker","camp","sent"]:
   if not order.get(field) is int: return false
  if order.helper!=-1 and not Roster.allies(slot,order.helper): return false
 return true

static func valid_events(state:Dictionary) -> bool:
 for event in state.feed:
  if not event is Array or event.size()!=3 or not event[0] is String or event[1] not in [0,1,2] or not number(event[2]): return false
 for note in state.notices.values():
  if not note is Array or note.size()!=2 or not note[0] is String or not number(note[1]): return false
 for strike in state.strikes:
  if not strike is Dictionary or not strike.get("p") is Vector2 or not strike.p.is_finite(): return false
  if not number(strike.get("ends")) or not number(strike.get("r")) or not number(strike.get("duration")) or strike.duration<=0: return false
  if strike.has("orb") and strike.orb not in Gear.BOMBS: return false
  if strike.has("origin") and (not strike.origin is Vector2 or not strike.origin.is_finite()): return false
  if strike.has("fire_from") and (not strike.fire_from is Vector2 or not strike.fire_from.is_finite() or strike.get("side") not in [0,1]): return false
  if strike.has("side"):
   if strike.side not in [0,1,2]: return false
  elif not state.u.has(strike.get("source")): return false
 for effect in state.effects:
  if not effect is Array or effect.size()!=4 or not number(effect[3]): return false
  if not effect[0] is Vector2 or not effect[1] is Vector2 or not effect[2] is Color: return false
  if not effect[0].is_finite() or not effect[1].is_finite(): return false
 return true

# Check the envelope before replacing any part of the client's live match.
static func install(sim, state:Array, slot:int, orders:Dictionary) -> bool:
 if state.size()!=FIELDS.size() or not Roster.valid(slot): return false
 var incoming={}
 for i in FIELDS.size():
  var field=FIELDS[i]
  if typeof(state[i])!=typeof(sim.get(field)): return false
  incoming[field]=state[i]
 if not is_finite(incoming.clock) or incoming.clock<sim.clock or incoming.winner not in [-1,0,1]: return false
 if not valid_orders(orders,slot): return false
 if incoming.crowns.size()!=2 or incoming.banks.size()!=2: return false
 for t in 2:
  var bank=incoming.banks[t]
  var crown=incoming.crowns[t]
  if not bank is Array or bank.size()!=4 or not crown is Dictionary: return false
  if crown.has("summit"):
   var peak=crown.summit
   if not peak is Dictionary or not peak.get("p") is Vector2 or not peak.p.is_finite() or not number(peak.get("ends")): return false
  if not crown.get("fort") is Dictionary or not crown.get("town") is Dictionary: return false
  if not crown.get("race") is int or crown.race<0 or crown.race>=Loadouts.count(Roster.KING): return false
  for amount in bank:
   if not number(amount): return false
 if not valid_units(incoming.u,slot) or not valid_events(incoming): return false
 for field in FIELDS:
  if field=="effects": sim.effects.append_array(incoming.effects)
  else: sim.set(field,incoming[field])
 sim.rallies[Roster.team(slot)]=orders
 return true
