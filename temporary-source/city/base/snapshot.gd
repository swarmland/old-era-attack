extends RefCounted
const Roster=preload("res://.tmp/city/base/roster.gd")

# Keep the legacy wire order. Both directions use this list. Rally orders
# travel separately per team, while this payload is compressed once per tick.
const FIELDS = [
 "u", "banks", "clock", "winner", "effects", "notices", "humans",
 "shrine", "strikes", "feed", "crowns", "raid"
]
const MAX_BYTES = 2_000_000

static func encode(sim, pending_effects:Array) -> PackedByteArray:
 var state=[]
 for field in FIELDS:
  state.append(pending_effects if field=="effects" else sim.get(field))
 return var_to_bytes(state)

static func decode(data:PackedByteArray, length:int) -> Array:
 if length<=0 or length>MAX_BYTES or data.is_empty(): return []
 var raw=data.decompress(length)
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
 if incoming.crowns.size()!=2 or incoming.banks.size()!=2: return false
 for id in Roster.SIZE:
  var hero=incoming.u.get(id)
  if not hero is Dictionary or hero.get("t")!=Roster.team(id) or hero.get("role")!=Roster.role(id): return false
 for effect in incoming.effects:
  if not effect is Array or effect.size()!=4: return false
 for field in FIELDS:
  if field=="effects": sim.effects.append_array(incoming.effects)
  else: sim.set(field,incoming[field])
 sim.rallies[Roster.team(slot)]=orders
 return true
