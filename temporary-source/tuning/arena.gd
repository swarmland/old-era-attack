extends SceneTree

# Close-range pressure test. Exercise live cooldowns, aim, abilities, defenses
# and healing. No terrain, retreat, external troops or respawns in a round.
const Match=preload("res://match.gd")
const Roster=preload("res://roster.gd")
const DT=.05
const LIMIT=120.

static func fight(roles,opposition,seed_index,late):
 var m=Match.new()
 for id in m.u.keys():
  if id>=Roster.SIZE: m.u.erase(id)
 var fighters=[]
 for id in Roster.SIZE:
  var a=m.u[id]
  m.humans[id]=true
  if a.role not in (roles if a.t==0 else opposition): continue
  fighters.append(a)
  a.lineage=(seed_index+a.t)%m.Loadouts.count(a.role)
  a.p=Vector2(-1.4 if a.t==0 else 1.4,2.6*a.role if roles.size()>1 else 0.)
  a.goal=a.p
  if late:
   a.gold=400
   for j in 18: m.reward(a,0,50)
   for j in 10: m.equip_bot(a)
 m.next_wave=INF
 m.development=INF
 m.shrine.opens=INF
 var first=0.
 var alive=[roles.size(),opposition.size()]
 var plan=m.TurnPlan.new()
 for step in int(LIMIT/DT):
  for a in fighters:
   if a.hp<=0 or a.blind>0: continue
   var target=null
   for b in fighters:
    if a.t==b.t or b.hp<=0: continue
    if not target or b.hp/b.cap<target.hp/target.cap: target=b
   if not target: break
   a.target=target.id
   var dir=a.p.direction_to(target.p)
   a.aim=Vector3(dir.x,0,dir.y)
   a.stamp=m.clock
   a.fire=true
   if a.role==Roster.WIZARD and a.cd[0]<=0: m.heal_lowest_ally(a)
   if step%4==0: m.use_bot_skills(a,target,a.p.distance_to(target.p)-target.r,plan)
  m.tick(DT)
  m.effects.clear()
  for a in fighters:
   if a.hp>0 or a.respawn==INF: continue
   if not first: first=m.clock
   alive[a.t]-=1
   a.respawn=INF
  if 0 in alive: break
 return [first,m.clock]

func _initialize():
 for pair in [[[0],[0]],[[1],[1]],[[2],[2]],[[0],[1]],[[0],[2]],[[1],[2]],[[0,1,2],[0,1,2]]]:
  var left=pair[0]
  var right=pair[1]
  var name="3v3" if left.size()>1 else Match.ROLES[left[0]]+"-"+Match.ROLES[right[0]]
  for late in [false,true]:
   for i in (3 if left==[1] and right==[1] else 4):
    var times=fight(left,right,i,late)
    print("FIGHT %s,%s,%d,%.2f,%.2f"%[name,"late" if late else "base",i,times[0],times[1]])
 quit()
