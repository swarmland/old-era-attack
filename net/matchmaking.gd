extends RefCounted
const Roster=preload("res://sim/roster.gd")
const Loadouts=preload("res://sim/loadouts.gd")
const BROWSE=-7
const FINISHED=-8
const OPEN=-1
const TAKEN=-2
const HELD=-3
const BROWSE_SECONDS=60.
const EXTRA_CONNECTIONS=2

# Only the eight seat states cross the admission boundary. An open seat
# with a fixed lineage carries its race index instead of OPEN.
static func board(sim,seats,now):
 var result=PackedInt32Array()
 for id in Roster.SIZE:
  var a=sim.u[id]
  if sim.humans.has(id): result.append(TAKEN)
  elif seats.deadlines.get(id,0.)>now: result.append(HELD)
  elif (sim.crowns[a.t].locked if a.role==Roster.KING else a.claimed): result.append(Loadouts.lineage(sim,a))
  else: result.append(OPEN)
 return result

static func valid(states:PackedInt32Array):
 if states.size()!=Roster.SIZE: return false
 for id in Roster.SIZE:
  if states[id]<HELD or states[id]>=Loadouts.count(Roster.role(id)): return false
 return true

static func available(states,id):
 return Roster.valid(id) and states.size()==Roster.SIZE and states[id]>=OPEN

static func counts(states):
 var teams=[0,0]
 for id in Roster.SIZE:
  if states[id]<OPEN: teams[Roster.team(id)]+=1
 return teams

# A held seat counts towards balance. Keep King opt-in while there is
# another hero available and preserve a King preference when possible.
static func suggest(states,team,role,choices):
 var sizes=counts(states)
 var best=-1
 var cost=INF
 for id in Roster.SIZE:
  if not available(states,id): continue
  var t=Roster.team(id)
  var r=Roster.role(id)
  var score=0 if r==role else (64 if Roster.KING in [r,role] else 8)
  if sizes[t]>sizes[1-t]: score+=32
  if states[id]>=0 and states[id]!=choices[r]: score+=2
  if t!=team: score+=1
  if score<cost:
   cost=score
   best=id
 return best

var requested=false
var states=PackedInt32Array()
var selected=-1
var recommended=-1
var live=false
var pending=false
var lost=false
var deadline=0.

func visible():
 return not states.is_empty()

func update(board_state,team,role,choices):
 var first=not visible()
 states=board_state
 recommended=suggest(states,team,role,choices)
 if first: selected=recommended
 elif selected>=0 and not available(states,selected):
  selected=-1
  lost=true
 elif selected<0 and not lost: selected=recommended

func select(id):
 if pending or not available(states,id): return
 selected=id
 lost=false
