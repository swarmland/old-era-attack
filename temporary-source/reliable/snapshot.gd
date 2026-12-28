extends RefCounted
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

# Check the envelope before replacing any part of the client's live match.
static func install(sim, state:Array, slot:int, orders:Dictionary) -> bool:
 if state.size()!=FIELDS.size() or not Roster.valid(slot): return false
 var incoming={}
 for i in FIELDS.size():
  var field=FIELDS[i]
  if typeof(state[i])!=typeof(sim.get(field)): return false
  incoming[field]=state[i]
 if not is_finite(incoming.clock) or incoming.clock<sim.clock or incoming.winner not in [-1,0,1]: return false
 for id in orders:
  if not id is int or not Roster.allies(slot,id) or not orders[id] is Dictionary: return false
 if incoming.crowns.size()!=2 or incoming.banks.size()!=2: return false
 for t in 2:
  var bank=incoming.banks[t]
  var crown=incoming.crowns[t]
  if not bank is Array or bank.size()!=4 or not crown is Dictionary: return false
  if not crown.get("fort") is Dictionary or not crown.get("town") is Dictionary: return false
 for id in Roster.SIZE:
  var hero=incoming.u.get(id)
  if not hero is Dictionary or hero.get("t")!=Roster.team(id) or hero.get("role")!=Roster.role(id): return false
  if not hero.get("p") is Vector2 or not hero.p.is_finite() or hero.get("id")!=id: return false
 for effect in incoming.effects:
  if not effect is Array or effect.size()!=4: return false
  if not effect[0] is Vector2 or not effect[1] is Vector2 or not effect[2] is Color: return false
  if not effect[0].is_finite() or not effect[1].is_finite(): return false
 for field in FIELDS:
  if field=="effects": sim.effects.append_array(incoming.effects)
  else: sim.set(field,incoming[field])
 sim.rallies[Roster.team(slot)]=orders
 return true
