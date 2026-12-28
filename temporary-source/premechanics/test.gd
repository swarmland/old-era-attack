extends SceneTree
const Match = preload("res://match.gd")
var failures = 0

func check(value,description):
 if value: print("PASS ",description)
 else:
  failures+=1
  push_error(description)

func _init():
 var m = Match.new()
 var city = Vector2(-42,-7)
 m.command(3,21,city)
 check(not m.has(0,"armory") and m.banks[0][0]==140,"Missing armory blocks conversion")
 m.command(3,26,city)
 check(m.has(0,"armory") and m.banks[0][1]==35,"Build armory")
 var serial = m.serial
 m.command(3,21,city)
 check(m.serial==serial+1 and m.u[serial].k=="soldier" and m.banks[0][0]==110,"Convert worker")
 m.banks[0]=[500,500,500,500]
 m.command(3,27,Vector2(-47,7))
 m.command(3,24,city)
 check(not m.has(0,"cavalry"),"University gates cavalry")
 m.command(3,28,Vector2(-47,-7))
 m.command(3,24,city)
 check(m.has(0,"cavalry"),"University unlocks cavalry")
 m.command(2,2,Vector2(-39,16))
 check(m.has(0,"treant"),"Awaken tree")
 m.command(2,3,Vector2(-25,0))
 check(m.has(0,"wall") and m.u[2].mana==60,"Wizard wall spends mana")
 m.u[2].hp=100
 m.command(2,0,m.u[2].p)
 check(m.u[2].hp==185,"Heal")
 m.command(0,1,Vector2.ZERO)
 check(m.u[0].p.x>-30 and m.u[0].mana==100,"Warrior charge")
 m=Match.new()
 m.u[1].aim=Vector3.RIGHT
 var victim = m.spawn("guard",2,Vector2(-26,0))
 m.shoot(m.u[1])
 check(victim.hp<95,"Headshot multiplier")
 m.spawn("wall",0,Vector2(-30,0))
 var hp = victim.hp
 m.shoot(m.u[1])
 check(victim.hp==hp,"Wall intercepts shot")
 m.hurt(m.u[0],m.u[7],10000)
 m.tick(.05)
 check(m.winner==-1,"King defeat alone does not win")
 for b in m.u.values():
  if b.k=="palace" and b.t==1: m.hurt(m.u[0],b,9999)
 m.tick(.05)
 check(m.winner==0,"King and palace defeat wins")
 m=Match.new()
 for b in m.u.values():
  if b.k=="palace" and b.t==1: m.hurt(m.u[0],b,9999)
 m.tick(.05)
 check(m.winner==-1,"Palace destruction alone does not win")
 if "full" in OS.get_cmdline_user_args():
  m=Match.new()
  for j in 9000:
   m.tick(.05)
   m.effects.clear()
   if m.winner>=0: break
  check(m.winner>=0,"Bot match finishes in %d seconds"%m.clock)
 quit(failures)
