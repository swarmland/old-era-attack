extends SceneTree

# Close-range pressure test. Exercise live cooldowns, aim, abilities, defenses
# and healing. No terrain, retreat, external troops or respawns in a round.
const Match=preload("res://match.gd")
const Roster=preload("res://roster.gd")
const DT=.05
const LIMIT=120.

static var seed_build=[]
static func fight(roles,opposition,seed_index,late,lineups=[],levels=[10,10],budget=400,spacing=2.8,critical_every=0,retreat=0.):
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
  if lineups: a.lineage=lineups[a.t]
  a.p=Vector2(spacing*(a.t-.5),2.6*a.role if roles.size()>1 else 0.)
  a.goal=a.p
  if Roster.click_hero(a.role): m.command(id,m.Progress.bot_talent(a),a.p)
  if late:
   a.gold=budget
   if a.role==1:
    for action in [m.Cmd.BUY_GUN,m.Cmd.BUY_GUN+2]+seed_build:
     m.command(a.id,action,a.p)
    m.Shooter.equip(a,0)
    continue
   var level=levels[a.t]
   for j in level-1:
    m.reward(a,0,100)
    m.equip_bot(a)
   for j in (10 if budget>400 else maxi(0,11-level)): m.equip_bot(a)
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
   # Start the defender moving even outside ordinary visual range.
   if spacing>18. and a.role!=1: a.goal=target.p
   var dir=a.p.direction_to(target.p)
   if a.role==1 and retreat>0.: a.move=-dir if m.clock<retreat and a.p.distance_to(target.p)<25. else Vector2.ZERO
   a.aim=Vector3(dir.x,0,dir.y)
   if a.role==Roster.SHOOTER: m.Shooter.ensure_stock(a)
   if critical_every and a.role==Roster.SHOOTER and a.ammo[a.weapon]%critical_every==0:
    a.aim.y=(m.Gear.head_height(target)+.1-m.Shooter.eye(a))/maxf(.1,a.p.distance_to(target.p))
    a.aim=a.aim.normalized()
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
 var winner=-1
 if alive[0]>0 and not alive[1]: winner=0
 if alive[1]>0 and not alive[0]: winner=1
 return [first,m.clock,winner]


func _initialize():
 for build in [[5,6,102,5],[5,8,102],[5,6,6,102],[5,8,111],[5,6,5,5],[5,6,6,5],[5,8,6,5]]:
  seed_build=build
  var results=[]
  for role in [0,2]:
   var wins=0
   var times=[]
   for i in 3:
    for j in 4:
     var result=fight([1],[role],0,true,[i,j])
     if result[2]==0:wins+=1
     times.append(result[1])
   times.sort()
   results.append([wins,times[0],times[6],times[-1]])
  print("BUILD ",build," ",results)
 quit()
