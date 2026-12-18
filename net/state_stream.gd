extends RefCounted
const Snapshot=preload("res://net/snapshot.gd")

# Keep one baseline per team, never one per client. ENet orders frames on
# channel 2. A client that missed a send gets a full frame on the next send.
const REFRESH_TICKS=40
var previous={}
var tick=-1
var refresh_at=0
var base=-1
var full=[]
var delta=[]

func advance(sim,effects:Array,now:int):
 full=[]
 delta=[]
 base=tick
 tick=now
 if now>=refresh_at or sim.winner>=0 or base<0:
  base=-1
  refresh_at=now+REFRESH_TICKS
  previous=sim.u.duplicate(true)
  return
 var changes={}
 var removed=[]
 for id in previous:
  if not sim.u.has(id): removed.append(id)
 for id in removed: previous.erase(id)
 for id in sim.u:
  var unit=sim.u[id]
  var old=previous.get(id)
  if old==unit: continue
  # A shape change must also propagate deleted keys. An array denotes a
  # replacement, while normal patches only contain the fields that changed.
  if old!=null and old.size()==unit.size() and old.has_all(unit.keys()):
   var patch={}
   for key in unit:
    var value=unit[key]
    if is_same(old[key],value): continue
    if value is Array or value is Dictionary:
     if old[key]==value: continue
     value=value.duplicate(true)
    patch[key]=value
   changes[id]=patch
   old.merge(patch,true)
   continue
  changes[id]=[unit]
  previous[id]=unit.duplicate(true)
 delta=pack(Snapshot.encode(sim,effects,[removed,changes]),base)

func frame(sim,effects:Array,last_sent:int) -> Array:
 if last_sent==base and base>=0: return delta
 if full.is_empty(): full=pack(Snapshot.encode(sim,effects),-1)
 return full

static func pack(data:PackedByteArray,source:int) -> Array:
 return [source,data.compress(Snapshot.COMPRESSION),data.size()]

static func install(sim,slot:int,last:int,packet:Array,orders:Dictionary) -> bool:
 if packet.size()!=3 or not packet[0] is int or not packet[1] is PackedByteArray or not packet[2] is int: return false
 var source=packet[0]
 if source!=-1 and source!=last: return false
 var state=Snapshot.decode(packet[1],packet[2])
 if source!=-1:
  if state.size()!=Snapshot.FIELDS.size(): return false
  var diff=state[0]
  if not diff is Array or diff.size()!=2 or not diff[0] is Array or not diff[1] is Dictionary: return false
  # Copy on write so a rejected frame cannot corrupt the current world.
  var units=sim.u.duplicate()
  for id in diff[0]:
   if not id is int or not units.has(id) or diff[1].has(id): return false
   units.erase(id)
  for id in diff[1]:
   var change=diff[1][id]
   if change is Array and change.size()==1 and change[0] is Dictionary:
    units[id]=change[0]
   elif change is Dictionary and units.has(id):
    units[id]=units[id].merged(change,true)
   else: return false
  state[0]=units
 return Snapshot.install(sim,state,slot,orders)
