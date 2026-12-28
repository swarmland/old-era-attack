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
  var before=hash([m.banks,m.u,m.crowns])
  for action in [0,1,2,3,m.Cmd.RECALL]:
   check(not m.Cmd.allowed(3,action),name+" refuses hero command "+str(action))
   m.command(3,action,king.p)
  check(before==hash([m.banks,m.u,m.crowns]),name+" ignores hero actions in local play")
 var m=Match.new()
 check(not m.claim_crown(1,3),"Reject invalid race")
 var dest=Vector2(-18,9)
 m.command(3,36,dest)
 var crown=m.crowns[0]
 check(crown.orders[2]==dest and crown.orders[1]!=dest and crown.guard[2],"Ranged guards independently")
 m.command(3,33,Vector2.ZERO)
 check(crown.orders[3]==Vector2.ZERO and not crown.guard[3] and crown.orders[2]==dest,"Riders advance separately")
 m.command(3,m.Cmd.HOME_GUARD,Vector2.ZERO)
 check(crown.guard.all(func(b): return b) and crown.orders[2]==m.Fort.point(0,68,0),"Full recall resets groups")
 m=Match.new()
 m.govern(0)
 var project=m.u.values().filter(func(b):return b.k=="foundation")[0]
 check(not m.has(0,"armory") and project.blueprint=="armory" and m.banks[0][1]==35 and m.banks[0][0]<140,"Bot pays for a staffed site and training")
 var builder=m.u.values().filter(func(b):return b.has("directive"))[0]
 builder.hp=0
 m.govern(0)
 check(m.banks[0][1]==35,"Bot replaces a fallen builder without paying twice")
 for i in 600:
  m.navigation.begin_turn()
  for b in m.u.values():
   if b.hp>0 and b.has("directive"): m.tick_unit(b,.05)
  if m.has(0,"armory"): break
 check(m.has(0,"armory") and project.hp==0,"Replacement villager completes bot armory")
 m.crowns[1].race=2
 var engine=m.spawn("siege",1,Vector2.ZERO)
 check(is_equal_approx(m.troop_stats(engine)[3],m.STATS.siege[3]*1.3),"Dwarf siege gains the Breaker bonus")
 m.hurt(m.u[0],m.u[4],m.u[4].cap)
 check(m.u[4].respawn==60,"Combat heroes respawn while the keep stands")
 quit(failures)
