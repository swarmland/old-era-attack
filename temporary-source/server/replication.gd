extends RefCounted

# One instance per remote player. Reliable ENet already retransmits lost
# fragments. Limit queued full states so a slow peer never stalls the others.
const VERSION=2
const WINDOW=2
const WARN_SECONDS=1.0
const TIMEOUT_SECONDS=9.0
const MAX_EFFECTS=128
var outstanding=[]
var last_progress:float
var latest_tick=-1

func _init(now:float):
 last_progress=now

func available() -> bool:
 return outstanding.size()<WINDOW

func accepts_input(tick:int,current:int,max_age:int) -> bool:
 return tick>=0 and tick<=latest_tick and current-tick<=max_age

func sent(tick:int,now:float):
 if outstanding.is_empty(): last_progress=now
 latest_tick=tick
 outstanding.append(tick)

func acknowledge(tick:int,now:float) -> bool:
 var index=outstanding.find(tick)
 if index<0: return false
 # A newer complete world also supersedes earlier states.
 outstanding=outstanding.slice(index+1)
 last_progress=now
 return true

func expired(now:float) -> bool:
 return not outstanding.is_empty() and now-last_progress>TIMEOUT_SECONDS
