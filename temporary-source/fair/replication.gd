extends RefCounted

# One instance per remote player. Reliable ENet already retransmits lost
# fragments. Limit queued updates so a slow peer never stalls the others.
const VERSION=3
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
 return tick>=0 and tick<=latest_tick and current-tick<=max_age

func sent(tick:int,now:float,final_frame:bool=false):
 finished=final_frame
 force_full=false
 if outstanding.is_empty(): last_progress=now
 latest_tick=tick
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
