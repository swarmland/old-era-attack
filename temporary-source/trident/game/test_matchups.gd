extends SceneTree

const Arena=preload("res://fight_times.gd")
const Army=preload("res://test_king_army.gd")
const Match=preload("res://match.gd")
const R=preload("res://roster.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

# Endgame, both initiative orders. Give the Shooter different amounts of
# space to retreat before holding ground and aim high every third round.
func duels(left,right,ranged=false):
 var wins=0
 var rounds=0
 var kits=[0,0]
 for retreat in ([15.,20.,25.] if ranged else [0.]):
  for i in Match.Loadouts.count(left):
   for j in Match.Loadouts.count(right):
    for side in 2:
     var pair=[left,right]
     var lineup=[i,j] if side==0 else [j,i]
     var result=Arena.fight([pair[side]],[pair[1-side]],0,true,lineup,[30,30],3000,48. if ranged else 2.8,3 if ranged else 0,retreat)
     rounds+=1
     if result[2]==side:
      wins+=1
      if ranged: kits[int(not Match.Warrior.front({lineage=i}))]+=1
     if result[2]<0: check(false,"Unresolved duel %s %s"%[pair,lineup])
 var label="%s vs %s   %d/%d"%[R.ROLES[left],R.ROLES[right],wins,rounds]
 if ranged:
  check(wins>=rounds*.4 and wins<=rounds*.6,label+" at 48 m, Vanguard and Shade wins %s"%[kits])
 else: check(wins>rounds*.55,label+" at 2.8 m")

func field(arena,role,count,spacing,favored=true):
 var wins=0
 var rounds=0
 for race in 3:
  for drill in [false,true]:
   for lineage in Match.Loadouts.count(role):
    var result=arena.duel(role,lineage,race,"field",spacing,drill,Match.Cmd.Invest.ENGINES,count)
    rounds+=1
    if result and result.hp>0 and result.survivors==0: wins+=1
    elif not result or result.time>=90.: check(false,"Invalid or timed out field battle")
 check(wins>=rounds*.75 if favored else wins<rounds*.5,"%s vs %d troops at %.1f m   %d/%d"%[R.ROLES[role],count,spacing,wins,rounds])

func _initialize():
 duels(R.WARRIOR,R.SHOOTER,true)
 duels(R.WARRIOR,R.SHOOTER)
 duels(R.WARRIOR,R.WIZARD)
 duels(R.SHOOTER,R.WIZARD)
 var arena=Army.new()
 field(arena,R.WARRIOR,35,14.)
 field(arena,R.SHOOTER,25,2.8)
 field(arena,R.SHOOTER,40,2.8,false)
 field(arena,R.SHOOTER,40,48.)
 field(arena,R.WIZARD,45,14.)
 arena.free()
 quit(int(failures>0))
