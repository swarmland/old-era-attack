extends SceneTree
const Match=preload("res://match.gd")
const Arena=preload("res://fight_times.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func formation_checks():
 var m=Match.new()
 var a=m.u[2]
 a.p=Vector2.ZERO
 var target=m.spawn("soldier",1,Vector2(2,0))
 var neighbor=m.spawn("archer",1,Vector2(2,1))
 var far=m.spawn("archer",1,Vector2(2,7))
 var friend=m.spawn("soldier",0,Vector2(1,0))
 var worker=m.spawn("villager",1,Vector2(3,1))
 var heavy=m.spawn("cavalry",1,Vector2(3,2))
 m.crowns[1].fort.picks=[m.Cmd.Invest.ENGINES]
 a.level=10
 m.formation_strike(a,target,100.)
 check(neighbor.hp==neighbor.cap,"No bonus splash at level ten")
 a.level=30
 m.formation_strike(a,target,100.)
 check(is_equal_approx(neighbor.cap-neighbor.hp,55.),"A veteran Wizard splashes nearby troops")
 check([target,far,friend,worker,heavy].all(func(b): return b.hp==b.cap),"No double hit, distant, allied, worker or armored splash")
 var warrior=m.u[0]
 warrior.level=30
 check(m.army_pressure(target,warrior)==2.5 and m.army_pressure(target,a)==1.,"Level 30 Warriors withstand less massed fire than Wizards")
 var wall=m.spawn("wall",0,Vector2(2,.5))
 m.formation_strike(a,target,100.)
 check(is_equal_approx(neighbor.cap-neighbor.hp,55.),"Cover stops bolt splash")
 wall.hp=0.
 var shooter=m.u[5]
 shooter.boots=3
 var before=shooter.hp
 m.hurt(a,shooter,100.)
 check(is_equal_approx(before-shooter.hp,100.),"Boots alone give no magic resistance")
 shooter.gold=60
 m.command(5,m.Cmd.BRACELET,shooter.p)
 before=shooter.hp
 m.hurt(a,shooter,100.)
 check(is_equal_approx(before-shooter.hp,70.),"Ward bracelet absorbs 30% of Wizard damage")

func _initialize():
 formation_checks()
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
 var pistol_wins=[0,0]
 for warrior in Match.Loadouts.count(0):
  for shooter in Match.Loadouts.count(1):
   for side in 2:
    var lineups=[warrior,shooter] if side==0 else [shooter,warrior]
    var first_duel=Arena.fight([side],[1-side],0,false,lineups)
    if first_duel[2]>=0: pistol_wins[first_duel[2]^side]+=1
    var result=Arena.fight([side],[1-side],0,true,lineups)
    total+=1
    if result[2]>=0: geared_wins[result[2]^side]+=1
    if result[0]>=30 and result[1]<=90: in_window+=1
 check(total>0 and in_window>=total*.75,"Late Warrior versus Shooter duels in 30–90 seconds: %d/%d"%[in_window,total])
 check(pistol_wins[0]>total/2 and pistol_wins.min()>0,"Warrior favored in opening melee, Shooter has counters")
 check(geared_wins[0]>total/2 and geared_wins.min()>0,"Warrior favored in geared melee, Shooter has counters")
 for wizard in Match.Loadouts.count(2):
  for shooter in Match.Loadouts.count(1):
   for side in 2:
    var lineups=[wizard,shooter] if side==0 else [shooter,wizard]
    var opening=Arena.fight([2-side],[1+side],0,false,lineups)
    if opening[2]>=0: opening_wins[opening[2]^side]+=1
 check(opening_wins[1]>total/2 and opening_wins.min()>0,"Shooter favored against opening Wizard, Wizard has counters")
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
