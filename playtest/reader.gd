extends RefCounted
const Stream=preload("res://net/state_stream.gd")
const Snapshot=preload("res://net/snapshot.gd")

# Archived authoritative frames carry both teams' full spells. A POV
# snapshot exposes only the opposing cast clock, as in TeamView.
static func install(m,slot,f,packet):
 if Stream.install(m,slot,f*2-2,packet,{}): return true
 var state=Snapshot.decode(packet[1],packet[2])
 var changes=state[0] if packet[0]==-1 else state[0][1]
 var wizard=6 if slot<4 else 2
 var b=changes.get(wizard)
 if b is Array: b=b[0]
 if not b or not b.get("spell"): return false
 b.spell={ends=b.spell.ends,duration=b.spell.duration}
 return Stream.install(m,slot,f*2-2,Stream.pack(var_to_bytes(state),packet[0]),{})
