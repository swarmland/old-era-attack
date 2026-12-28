extends SceneTree
const Match=preload("res://match.gd")
const K=preload("res://kingdoms.gd")
var failures=0
func check(ok,msg):
 if ok: print("PASS ",msg)
 else:
  failures+=1
  push_error(msg)

func _init():
 for race in 3:
  var m=Match.new()
  var king=m.u[3]
  var name=K.NAMES[race]
  check(m.claim_crown(0,race) and not m.claim_crown(0,(race+1)%3) and m.crowns[0].race==race,name+" locked for reconnect")
  var specialist=m.spawn(K.SPECIALTY[race],0,Vector2(-40,7))
  var stats=m.troop_stats(specialist)
  var base=m.STATS[specialist.k]
  check(stats[2]==base[2]+2 if race==1 else is_equal_approx(stats[3],base[3]*(1.30 if race==2 else 1.35)),name+" military bonus")
  var worker=m.spawn("villager",0,Vector2(-49,17))
  var site=m.spawn(m.SITES[race],2,Vector2(-49,18))
  worker.job=site.id
  var start=m.banks[0][race]
  m.tick(.05)
  check(m.banks[0][race]==start+9,name+" nine per gather")
  m.command(3,3,Vector2(49,27))
  check(king.cd[3]==0 and m.banks[0][3]==55,name+" no cost without allies")
  var before=m.serial
  var tower=m.u[9]
  tower.hp=50
  m.u[0].hp=100
  var aim=m.Fort.point(0,68,-5)
  var targets=K.decree_targets(m,king,aim)
  check(m.u[0] in targets and m.u[4] not in targets and m.banks[0][3]==55,name+" preview is friendly and costs nothing")
  m.command(3,3,aim)
  check(targets.all(func(b): return b.shield==4),name+" preview and protection agree")
  check(m.banks[0][3]==40 and king.cd[3]==20 and m.u[0].shield==4 and m.u[4].shield==0,name+" power shields allies only")
  m.command(3,3,m.Fort.point(0,68,-5))
  check(m.banks[0][3]==40,name+" cooldown")
  match race:
   0:
    check(m.serial==before+2 and m.u[before].life==20 and m.u[before].k=="soldier","Muster reinforcements")
    check(m.u[before].shield==1.5 and m.u[before+1].shield==1.5,"Both Vanguard arrive protected by Muster")
   1: check(m.u[0].hp==150 and m.u[0].boost==3 and tower.hp==50,"Bloom heals living allies")
   2: check(tower.hp==210 and m.u[0].hp==100,"Reforge repairs buildings")
 var m=Match.new()
 check(not m.claim_crown(1,3),"Reject invalid race")
 var dest=Vector2(-18,9)
 m.command(3,36,dest)
 var crown=m.crowns[0]
 check(crown.orders[2]==dest and crown.orders[1]!=dest and crown.guard[2],"Ranged guards independently")
 m.u[3].cd[1]=0
 m.command(3,33,Vector2.ZERO)
 check(crown.orders[3]==Vector2.ZERO and not crown.guard[3] and crown.orders[2]==dest,"Riders advance separately")
 m.command(3,2,Vector2.ZERO)
 check(crown.guard.all(func(b): return b) and crown.orders[2]==m.Fort.point(0,68,0),"Full recall resets groups")
 m=Match.new()
 m.govern(0)
 check(m.has(0,"armory") and m.banks[0][1]==35 and m.banks[0][0]<140,"Bot pays construction and training")
 m.crowns[1].race=2
 var royal=m.spawn("siege",1,Vector2.ZERO)
 royal.job=-2
 check(m.troop_stats(royal)[3]==m.STATS.siege[3],"Royal siege unaffected")
 m.hurt(m.u[0],m.u[4],m.u[4].cap)
 check(m.u[4].respawn==12,"Combat heroes respawn while the keep stands")
 quit(failures)
