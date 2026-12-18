extends RefCounted

# One instance per remote player. Reliable ENet already retransmits lost
# fragments. Limit queued updates so a slow peer never stalls the others.
const Roster=preload("res://sim/roster.gd")
const Cmd=preload("res://sim/commands.gd")
# Snapshots include the authoritative pause ballot and recovery status.
const VERSION=28
# Independent budgets allow control updates during a burst of city orders.
const ACTION_RATE=12.
const CONTROL_RATE=30.
const BURST_SECONDS=.4
var action_due=0.
var control_due=0.
var sent_ticks=[]
const WINDOW=2
const WARN_SECONDS=1.0
const TIMEOUT_SECONDS=9.0
const MAX_EFFECTS=128
var outstanding=[]
var last_progress:float
var latest_tick=-1
var force_full=false
var finished=false
var failures=0

func _init(now:float):
 last_progress=now

func available() -> bool:
 return not finished and outstanding.size()<WINDOW

func accepts_input(tick:int,current:int,max_age:int) -> bool:
 return not finished and tick in sent_ticks and current>=tick and current-tick<=max_age

func allow_controls(role:int,move:Vector2,aim:Vector3,now:float) -> bool:
 if not Roster.mouse_look(role) or not move.is_finite() or not aim.is_finite(): return false
 if move.length_squared()>1.01 or absf(aim.length_squared()-1.)>.01: return false
 if control_due>now+BURST_SECONDS: return false
 control_due=maxf(now,control_due)+1./CONTROL_RATE
 return true

func allow_action(role:int,action:int,p:Vector2,now:float) -> bool:
 if not p.is_finite() or action_due>now+BURST_SECONDS: return false
 if not Cmd.allowed(role,action): return false
 action_due=maxf(now,action_due)+1./ACTION_RATE
 return true

func sent(tick:int,now:float,final_frame:bool=false):
 finished=final_frame
 force_full=false
 if outstanding.is_empty(): last_progress=now
 latest_tick=tick
 sent_ticks.append(tick)
 if sent_ticks.size()>16: sent_ticks.pop_front()
 outstanding.append(tick)

func acknowledge(tick:int,now:float,installed:bool=true) -> bool:
 var index=outstanding.find(tick)
 if index<0: return false
 # A newer complete world also supersedes earlier states.
 outstanding=outstanding.slice(index+1)
 if installed:
  failures=0
  last_progress=now
 else:
  failures+=1
  force_full=true
  finished=false
 return true

func expired(now:float) -> bool:
 return not outstanding.is_empty() and now-last_progress>TIMEOUT_SECONDS
