extends SceneTree

# Close-range pressure test. Exercise live cooldowns, aim, abilities, defenses
# and healing. No terrain, retreat, external troops or respawns in a round.
const Match=preload("res://match.gd")
const Roster=preload("res://roster.gd")
const DT=.05
const LIMIT=120.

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
  if late:
   a.gold=budget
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
  if step%200==199:
   print(m.clock," hp ",fighters[0].hp," ",fighters[1].hp," d ",fighters[0].p.distance_to(fighters[1].p)," stock ",m.Gear.stock(fighters[0],fighters[0].weapon)," weapon ",fighters[0].weapon," mana ",fighters[1].mana)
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

# Repeat close-range matchups across every available opposing lineage.
func _initialize():
 print(fight([1],[2],0,true,[1,1]))
 quit()
