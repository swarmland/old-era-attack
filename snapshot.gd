extends RefCounted
const Loadouts=preload("res://loadouts.gd")
const Roster=preload("res://roster.gd")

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
  if hero.has("spell") and not valid_spell(hero,Roster.allies(slot,id)): return false
  if Roster.allies(slot,id) and hero.role==Roster.WIZARD and not hero.has("spell"): return false
  if hero.has("carrier"):
   var helper=hero.carrier
   if not helper is int or not Roster.valid(helper) or not Roster.allies(id,helper) or carriers.has(helper): return false
   if Roster.role(helper)==Roster.KING or hero.role==Roster.KING or hero.hp>0 or units.get(helper,{}).get("hp",0)<=0: return false
   if hero.get("hidden",false): return false
   if not number(hero.get("respawn")) or hero.respawn<=0: return false
   carriers[helper]=true
  if Roster.allies(slot,id):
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
