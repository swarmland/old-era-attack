extends RefCounted
const Roster=preload("res://sim/roster.gd")

# Local notes from team sight only. Never keep entity references, exact
# positions, hidden updates or any data to be used by targeting or bots.
const KINDS=["farm","stable","armory","academy","siege"]
const HERO_SECONDS=15.
const BUILDING_SECONDS=90.
const SAMPLE_SECONDS=.25
var team=-1
var sampled=-INF
var records={}

func reset():
 team=-1
 sampled=-INF
 records.clear()

static func sector(point:Vector2) -> String:
 var lane="North" if point.y< -12. else ("South" if point.y>12. else "Mid")
 var area="west" if point.x< -32. else ("east" if point.x>32. else "river")
 return lane+" "+area

func observe(units:Array,sight,side:int,now:float):
 if side!=team or now<sampled: reset()
 if side<0 or now-sampled<SAMPLE_SECONDS: return
 team=side
 sampled=now
 for key in records.keys():
  if records[key].until<=now: records.erase(key)
 for b in units:
  if b.t!=1-side or b.hp<=0: continue
  var hero=Roster.valid(b.id)
  if not hero and b.k not in KINDS: continue
  if not sight.detects(b): continue
  var ttl=HERO_SECONDS if hero or b.k=="siege" else BUILDING_SECONDS
  records[b.k]={area=sector(b.p) if hero else "",seen=now,until=now+ttl}

func age(kind:String,now:float) -> String:
 var report=records.get(kind)
 if not report or now<report.seen or now>=report.until: return ""
 var seconds=floori(now-report.seen)
 return "<1s" if seconds==0 else "%ds"%seconds

func hero_note(kind:String,now:float) -> String:
 var elapsed=age(kind,now)
 return "" if elapsed.is_empty() else records[kind].area+"  ·  "+elapsed
