extends Node

# Real time drives voting and replication even when the simulation clock stops.
const BALLOT=20.
const LIMIT=300.
const COUNTDOWN=3.
const COOLDOWN=60.
const BUTTON=94
var game
var paused=false
var ending=false
var deadline=0.
var ballot_end=0.
var cooldown=0.
var generation=0
var input_floor=0
var yes=0
var no=0
var held=0
var last_held=0
var notice_until=0.

func _ready():
 game=get_parent()

func reset():
 paused=false
 ending=false
 deadline=0.
 ballot_end=0.
 cooldown=0.
 generation=0
 input_floor=0
 yes=0
 no=0
 held=0
 last_held=0
 notice_until=0.

func _close_ballot():
 ballot_end=0.
 yes=0
 no=0
 generation+=1

func _freeze():
 game.acc=0.
 game._cancel_pointer_gestures()
 game.suppress_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
 if game.mode=="host":
  for id in game.sim.humans:
   var hero=game.sim.u[id]
   hero.move=Vector2.ZERO
   hero.fire=false
 game.next_roster=0.

func _resolve():
 var total=game.sim.humans.size()
 var needed=total/2+1
 if total==0 or game.elapsed>=ballot_end or _count(no)>total-needed:
  _close_ballot()
 elif _count(yes)>=needed:
  _close_ballot()
  if paused:
   ending=true
   deadline=game.elapsed+COUNTDOWN
  else:
   paused=true
   deadline=game.elapsed+LIMIT
   _freeze()

func _count(mask):
 var result=0
 for id in game.sim.humans:
  if mask & (1<<id): result+=1
 return result

func forget(slot):
 yes &= ~(1<<slot)
 no &= ~(1<<slot)

func update():
 if game.mode!="host" or game.lobby.staging or game.sim.winner>=0: return
 held=0
 for id in game.seats.deadlines:
  if game.seats.deadlines[id]>game.elapsed: held|=1<<id
 if ballot_end>0.: _resolve()
 if paused and game.elapsed>=deadline:
  _close_ballot()
  if ending:
   paused=false
   ending=false
   cooldown=game.elapsed+COOLDOWN
   input_floor=game.seq+1
   _freeze()
  else:
   ending=true
   deadline=game.elapsed+COUNTDOWN

func frozen():
 if not paused: return false
 if game.mode=="host" and not game.peers.is_empty() and game.elapsed>=game.next_roster:
  game.next_roster=game.elapsed+.3
  game.seq+=1
  game.send_state()
 return true

func _cast(slot,epoch,support):
 if game.mode!="host" or game.lobby.staging or game.leaving or game.sim.winner>=0: return
 if not game.sim.humans.has(slot) or ending or game.elapsed<cooldown: return
 if epoch!=generation or (ballot_end>0. and game.elapsed>=ballot_end): return
 var bit=1<<slot
 if (yes|no)&bit: return
 if ballot_end==0.:
  if not support: return
  ballot_end=game.elapsed+BALLOT
 if support: yes|=bit
 else: no|=bit
 _resolve()

@rpc("any_peer","reliable")
func _vote(epoch:int,support:bool):
 var peer=multiplayer.get_remote_sender_id()
 if game.peers.has(peer): _cast(game.peers[peer],epoch,support)

func vote(support=true):
 if game.me<0 or game.leaving or game.stalled() or game.lobby.staging or game.sim.winner>=0: return
 if game.mode=="join": _vote.rpc_id(1,generation,support)
 elif game.mode=="host": _cast(game.me,generation,support)

func key(e):
 if game.mode not in ["host","join"] or game.confirm_leave or game.comms.busy(): return false
 if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_F9,KEY_F10]:
  vote(e.keycode==KEY_F9)
  return true
 return false

# Relative times avoid depending on synchronized clocks.
func state():
 return PackedInt32Array([generation,int(paused),int(ending),yes,no,held,
  _remaining(deadline),_remaining(ballot_end),_remaining(cooldown)])

func _remaining(at):
 return maxi(0,ceili((at-game.elapsed)*1000.))

func install(data):
 if data.size()!=9: return
 var changed=paused!=bool(data[1])
 generation=data[0]
 paused=bool(data[1])
 ending=bool(data[2])
 yes=data[3]
 no=data[4]
 held=data[5]
 deadline=game.elapsed+data[6]*.001
 ballot_end=game.elapsed+data[7]*.001 if data[7]>0 else 0.
 cooldown=game.elapsed+data[8]*.001
 if changed: _freeze()

func action():
 if ending: return "Resuming…"
 if cooldown>game.elapsed: return "Pause available in %ds"%ceili(cooldown-game.elapsed)
 return "F9   Vote to "+("resume" if paused else "pause")

func draw(h):
 if game.mode not in ["host","join"] or game.stalled(): return
 if held!=last_held:
  notice_until=game.elapsed+10.
  last_held=held
 if not paused and not ballot_end and game.elapsed>=notice_until: return
 var mid=h.size.x*.5
 var title=""
 var hint=action()
 if ending:
  title="Resuming in %d"%maxi(1,ceili(deadline-game.elapsed))
  hint="Get ready"
 elif ballot_end:
  title="Vote to %s    %d / %d needed    ·    %ds"%["resume" if paused else "pause",
   _count(yes),game.sim.humans.size()/2+1,maxi(0,ceili(ballot_end-game.elapsed))]
  var bit=1<<game.me
  hint="Voted yes" if yes&bit else ("Voted no" if no&bit else "F9   Yes        F10   No")
 elif paused:
  var left=maxi(0,ceili(deadline-game.elapsed))
  title="Match paused    ·    %d:%02d"%[left/60,left%60]
  hint=("Player offline" if held else "No seats on hold")+"    ·    "+hint
 elif not held:
  title="No seats on hold"
 else:
  var names=PackedStringArray()
  for id in game.Roster.SIZE:
   if held&(1<<id): names.append(game.Roster.TEAMS[game.Roster.team(id)]+" "+h.role_names[game.Roster.role(id)])
  title=names[0]+" offline" if names.size()==1 else "%d players offline"%names.size()
 h.frame(mid-200,130,400,65)
 h.label(mid,155,title,18,h.IVORY,h.bold,true)
 h.label(mid,181,hint,16,h.GOLD,h.bold,true)
