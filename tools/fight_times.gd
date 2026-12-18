extends SceneTree

# Close-range pressure test. Exercise live cooldowns, aim, abilities, defenses
# and healing. No terrain, retreat, external troops or respawns in a round.
const Match=preload("res://sim/match.gd")
const Roster=preload("res://sim/roster.gd")
const DT=.05
const LIMIT=120.

static func sniper_loadout(m,a):
 var slot=m.Gear.SNIPER
 m.command(a.id,m.Cmd.BUY_GUN+slot,a.p)
 for i in 3: m.command(a.id,m.Cmd.TUNE+slot,a.p)
 m.Shooter.equip(a,slot)
 a.scope=true

static func select_gun(m,a,target):
 if a.weapon==m.Gear.SNIPER and a.p.distance_to(target.p)<20.: m.Shooter.equip(a,m.Gear.CARBINE)
 m.Shooter.ensure_stock(a)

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
   var level=levels[a.t]
   for j in level-1:
    m.reward(a,0,100)
    m.equip_bot(a)
   for j in (10 if budget>400 else maxi(0,11-level)): m.equip_bot(a)
   if spacing>m.Gear.RANGE[0] and a.role==Roster.SHOOTER:
    sniper_loadout(m,a)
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
   if a.role==Roster.SHOOTER:
    select_gun(m,a,target)
    # Aim ordinary rounds at the torso, even against the shortest lineages.
    var high=critical_every>0 and a.ammo[a.weapon]%critical_every==0
    var socket=m.Gear.head_height(target,m.Loadouts.lineage(m,target))
    var height=socket+.1 if high else socket-.55
    a.aim.y=(height-m.Shooter.eye(a))/maxf(.1,a.p.distance_to(target.p))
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

# Repeat close-range matchups across every available opposing lineage.
func matrix():
 for r in 3:
  for other in range(r,3):
   for i in Match.Loadouts.count(r):
    for j in Match.Loadouts.count(other):
     if r==other and j<=i: continue
     for late in [false,true]:
      for side in 2:
       var roles=[r,other]
       var result=fight([roles[side]],[roles[1-side]],0,late,[i,j] if side==0 else [j,i])
       var winner=-1 if result[2]<0 else result[2]^side
       print("DUEL %d,%d,%d,%d,%d,%d,%.2f,%d"%[r,other,i,j,int(late),side,result[1],winner])


func shooter_curve():
 for role in [0,2]:
  for setup in [[2.8,0.],[28.,0.],[28.,20.]]:
   var spacing=setup[0]
   for critical in [0,4]:
    var wins=0
    var total=0.
    var rounds=0
    for side in 2:
     for race in 3:
      for other in 4:
       var pair=[1,role] if side==0 else [role,1]
       var lineup=[race,other] if side==0 else [other,race]
       var result=fight([pair[0]],[pair[1]],0,true,lineup,[30,30],2400,spacing,critical,setup[1])
       if result[2]==side: wins+=1
       rounds+=1
       total+=result[1]
    print("SHOOTER vs %s at %.1fm retreat %.0fs critical interval %d wins %d/%d mean %.2fs"%[Match.ROLES[role],spacing,setup[1],critical,wins,rounds,total/rounds])

func _initialize():
 if "shooter" in OS.get_cmdline_user_args():
  shooter_curve()
  quit()
  return
 if "matrix" in OS.get_cmdline_user_args():
  matrix()
  quit()
  return
 for pair in [[[0],[0]],[[1],[1]],[[2],[2]],[[0],[1]],[[0],[2]],[[1],[2]],[[0,1,2],[0,1,2]]]:
  var left=pair[0]
  var right=pair[1]
  var name="3v3" if left.size()>1 else Match.ROLES[left[0]]+"-"+Match.ROLES[right[0]]
  for late in [false,true]:
   for i in (3 if left==[1] and right==[1] else 4):
    var times=fight(left,right,i,late)
    print("FIGHT %s,%s,%d,%.2f,%.2f"%[name,"late" if late else "base",i,times[0],times[1]])
 quit()
