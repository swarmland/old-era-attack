extends SceneTree
const Match=preload("res://match.gd")
const Arena=preload("res://fight_times.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func _initialize():
 var m=Match.new()
 var a=m.u[0]
 var b=m.u[4]
 a.p=Vector2.ZERO
 m.hurt(b,a,1000.)
 var hp=a.hp
 m.clock=6.99
 m.update_hero(a,.05)
 check(a.hp==hp,"Damage delays regeneration")
 m.hurt(a,b,10.)
 m.clock=7.
 m.update_hero(a,.05)
 check(a.hp==hp,"Attacking resets the recovery delay")
 m.clock=a.recover_at
 m.update_hero(a,1.)
 check(is_equal_approx(a.hp,hp+.018*a.cap),"Field recovery begins at seven seconds")
 a.p=a.home
 hp=a.hp
 m.update_hero(a,1.)
 check(is_equal_approx(a.hp,hp+.06*a.cap),"Home recovery is faster")
 m.update_hero(a,10.)
 check(a.hp==a.cap,"Recovery stops at maximum health")
 var soldier=m.spawn("soldier",1,a.p)
 var tower=m.spawn("tower",1,a.p)
 var summon=m.spawn("treant",1,a.p)
 summon.summoner=6
 var ally=m.spawn("soldier",0,a.p+Vector2.LEFT*9)
 for source in [soldier,tower,summon]:
  m.hurt(source,a,10.)
  m.hurt(source,ally,10.)
 check(a.hp==a.cap-140,"Troop, fort and summoned attacks deal 30, 100 and 10 to heroes")
 check(ally.hp==ally.cap-30,"Hero pressure never multiplies damage to troops")
 for roles in [[0],[1],[2],[0,1,2]]:
  for late in [false,true]:
   var result=Arena.fight(roles,roles,0,late)
   check(result[0]>0 and result[1]>=30 and result[1]<=90,"Sustained %s fight, late=%s, resolved in %.2fs"%[roles,late,result[1]])
 # These two lineages exhaust their starting ammunition before either falls.
 for pair in [[1,2],[2,1]]:
  var duel=Arena.fight([1],[1],0,true,pair)
  check(duel[2]>=0 and duel[1]<Arena.LIMIT,"Shooter duel resolves using backup equipment %s"%[pair])
 # Check the distribution across lineages so individual counters can still end early.
 var total=0
 var in_window=0
 var geared_wins=[0,0]
 var opening_wins=[0,0]
 for warrior in Match.Loadouts.count(0):
  for shooter in Match.Loadouts.count(1):
   for side in 2:
    var lineups=[warrior,shooter] if side==0 else [shooter,warrior]
    var result=Arena.fight([side],[1-side],0,true,lineups)
    total+=1
    if result[2]>=0: geared_wins[result[2]^side]+=1
    if result[0]>=30 and result[1]<=90: in_window+=1
 check(total>0 and in_window>=total*.75,"Late Warrior versus Shooter duels in 30–90 seconds: %d/%d"%[in_window,total])
 check(geared_wins.min()>0,"Both roles can win geared Warrior vs Shooter duels")
 for wizard in Match.Loadouts.count(2):
  for shooter in Match.Loadouts.count(1):
   for side in 2:
    var lineups=[wizard,shooter] if side==0 else [shooter,wizard]
    var opening=Arena.fight([2-side],[1+side],0,false,lineups)
    if opening[2]>=0: opening_wins[opening[2]^side]+=1
 check(opening_wins.min()>0,"Both roles can win opening Wizard vs Shooter duels")
 # Give both opponents the same gold and swap sides to cancel initiative.
 for role in [0,2]:
  var wins=0
  var rounds=0
  for hero in Match.Loadouts.count(0):
   for enemy in Match.Loadouts.count(role):
    for side in 2:
     var duel=Arena.fight([0],[role],0,true,[hero,enemy],[30,5]) if side==0 else Arena.fight([role],[0],0,true,[enemy,hero],[5,30])
     rounds+=1
     if duel[2]==side: wins+=1
  check(wins==rounds,"Level 30 Warrior beats level 5 %s across lineages and sides (%d/%d)"%[Match.ROLES[role],wins,rounds])
 quit(failures)
