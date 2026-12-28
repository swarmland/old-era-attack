extends RefCounted

# Only the host chooses the initial kits. Leave them unclaimed so a human
# joining an open seat can still choose a race.
const LINEUPS=[["3101","0212"],["1020","2131"],["2011","1132"],["3230","1021"],["0122","3201"],["2222","3030"]]
const TASKS=["Advance","Shrine","Escort","Rule city","Last stand"]
enum Task { ADVANCE, SHRINE, ESCORT, GOVERN, LAST_STAND }
const CALL=14
const DURATION=10.
const COOLDOWN=15.

static func draft(sim,index):
 for team in 2:
  var lineup=LINEUPS[index][team]
  for role in 3:
   var a=sim.u[team*4+role]
   if not a.claimed and not sim.humans.has(a.id): a.lineage=int(lineup[role])
  if not sim.crowns[team].locked: sim.crowns[team].race=int(lineup[3])

static func handoff(sim,id,human):
 var a=sim.u[id]
 if human: sim.humans[id]=true
 else: sim.humans.erase(id)
 a.move=Vector2.ZERO
 a.fire=false
 a.scope=false
 a.goal=a.p
 a.target=-1
 a.recall=0.
 a.escort=-1
 a.task=Task.GOVERN if a.role==3 else Task.ADVANCE
 for slot in range(a.t*4,a.t*4+3):
  var helper=sim.u[slot]
  if helper.escort==id:
   helper.escort=-1
   helper.task=Task.ADVANCE
 if not human and a.role==3:
  a.goal=a.home
  sim.give_order(a.t,0,Vector2(41-82*a.t,0),false)

static func available(sim,b):
 return b.role!=3 and b.hp>0 and not sim.humans.has(b.id) and b.escort<0

static func helper_for(sim,a,limit=INF):
 var best=null
 var score=INF
 for slot in range(a.t*4,a.t*4+3):
  var b=sim.u[slot]
  if not available(sim,b) or b.id==a.id: continue
  var d=b.p.distance_to(a.p)
  if d>limit: continue
  if b.task==Task.SHRINE: d+=25.
  if b.role==2 and a.hp<a.cap*.55: d-=12.
  if d<score:
   best=b
   score=d
 return best

static func assist(sim,a):
 if not sim.humans.has(a.id): return
 if a.call_ready>sim.clock:
  return sim.note(a,"Backup ready in %ds"%ceili(a.call_ready-sim.clock))
 var b=helper_for(sim,a)
 for slot in range(a.t*4,a.t*4+3):
  if sim.u[slot].escort==a.id and sim.u[slot].hp>0: b=sim.u[slot]
 if not b: return sim.note(a,"No AI teammate available")
 b.escort=a.id
 b.escort_end=sim.clock+DURATION
 b.task=Task.ESCORT
 a.call_ready=sim.clock+COOLDOWN
 sim.note(a,"AI "+sim.ROLES[b.role].capitalize()+" coming to help")

static func plan(sim,team,shrine_due,last_stand):
 var start=team*4
 var king=sim.u[start+3]
 if not sim.humans.has(king.id): king.task=Task.LAST_STAND if last_stand else Task.GOVERN
 var aided=-1
 for slot in range(start,start+3):
  var b=sim.u[slot]
  if sim.humans.has(slot): continue
  if b.escort>=0:
   if b.hp<=0 or b.escort_end<=sim.clock or sim.u[b.escort].hp<=0 or not sim.humans.has(b.escort):
    b.escort=-1
   else: aided=b.escort
  b.task=Task.ESCORT if b.escort>=0 else Task.ADVANCE
 if shrine_due:
  var preferred=0 if sim.shrine.round%2==0 else 2
  for role in [preferred,2-preferred,1]:
   var runner=sim.u[start+role]
   if sim.humans.has(runner.id):
    if runner.hp>0 and runner.p.distance_to(sim.shrine.p)<=sim.SHRINE_RADIUS: break
    continue
   if available(sim,runner):
    runner.task=Task.SHRINE
    break
 # One nearby companion can peel off the attack to help a wounded player.
 if aided>=0: return
 for slot in range(start,start+4):
  if not sim.humans.has(slot): continue
  var ally=sim.u[slot]
  if ally.hp<=0 or ally.hp>=ally.cap*.4: continue
  var companion=helper_for(sim,ally,16.)
  if companion and companion.task!=Task.SHRINE:
   companion.escort=slot
   companion.escort_end=sim.clock+4.
   companion.task=Task.ESCORT
   return
