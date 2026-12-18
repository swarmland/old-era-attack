extends "res://tests/test_wizard.gd"
const View=preload("res://net/team_view.gd")

func dwarves():
 var m=arena(2)
 var a=m.u[2]
 var q=Vector2.RIGHT*10
 m.command(2,3,q)
 finish(m)
 var ally=m.u[1]
 ally.p=q+Vector2.UP*7
 ally.hp-=250
 m.command(2,0,q)
 finish(m)
 check(ally.hp==ally.cap-160 and ally.shield==1.5,"Overlapping runes extend Ward exactly once")
 var enemy=m.u[6]
 enemy.p=q+Vector2.UP*3
 m.command(6,0,enemy.p)
 m.command(2,1,q)
 finish(m)
 check(enemy.get("stun_until",0.)==m.clock+1.5 and not enemy.spell,"Runes interrupt a channel inside Fault Line")
 check(enemy.hp==enemy.cap-75,"Five walls still yield one hit")
 m=arena(2)
 m.command(2,2,q)
 finish(m)
 var golem=m.u[m.serial-1]
 enemy=m.u[4]
 enemy.p=q
 m.command(2,1,q)
 golem.hp=0
 finish(m)
 check(enemy.slow_until>m.clock and not enemy.has("stun_until"),"Destroying the golem during windup prevents the stun")

func orcs():
 for empowered in [false,true]:
  var m=arena(3)
  var a=m.u[2]
  if empowered:
   m.spawn("tree",2,Vector2.UP*3)
   m.command(2,2,Vector2.UP*3)
   finish(m)
  var targets=[]
  var friends=[]
  for i in 5:
   var p=Vector2.RIGHT*i*5.5
   targets.append(m.spawn("soldier",1,p))
   var ally=m.spawn("soldier",0,p)
   ally.hp-=80.
   friends.append(ally)
  m.command(2,0,a.p)
  finish(m)
  a.hp=100
  m.command(2,1,a.p)
  finish(m)
  for j in 5:
   var chained=j<=2 or empowered
   var dmg=85 if j==0 else (45 if chained else 0)
   var heal=50 if j==0 else (40 if chained else 0)
   check(targets[j].hp==targets[j].cap-dmg,"Distinct chain target %d empowered=%s"%[j,empowered])
   check(friends[j].hp==friends[j].cap-80+heal,"Surge jump %d empowered=%s"%[j,empowered])
  check(a.hp==145,"Chain Storm restores at most 45 across all targets")

 # A finishing hit can only drain the victim's remaining health.
 var m=arena(3)
 var a=m.u[2]
 a.hp=100
 var weak=m.spawn("soldier",1,Vector2.ZERO)
 weak.hp=12
 m.spawn("soldier",1,Vector2.RIGHT*6)
 m.command(2,1,a.p)
 finish(m)
 check(a.hp==112,"Overkill and secondary arcs grant no extra healing")

func bolts():
 var elf=arena(1).u[2]
 for level in [1,2,9,10,30]:
  elf.level=level
  check(Z.bolt_bonus(elf)==mini(level/2,5),"Wildkeeper bonus at level %d"%level)
 for race in 4:
  var m=arena(race)
  var a=m.u[2]
  var troop=m.spawn("soldier",1,Vector2.RIGHT)
  var wall=m.spawn("wall",1,Vector2.LEFT)
  for target in [troop,wall]:
   var before=target.hp
   m.basic_attack(a,target,m.troop_stats(a),true)
   var expected=28 if target==wall else [28,28,36,38][race]+15.75
   check(before-target.hp==expected,"Wizard bolt damage against %s for lineage %d"%[target.k,race])

func blast():
 var m=arena(3)
 var a=m.u[2]
 a.items.append("Blast")
 var target=m.u[1]
 target.hp-=200
 target.p=Vector2.RIGHT*11.7
 var outside=m.spawn("soldier",0,Vector2.LEFT*11.9)
 outside.hp-=80
 m.command(2,0,a.p)
 finish(m)
 check(target.hp==target.cap-160,"Blast extends first Surge jump from the edge of the larger circle")
 check(outside.hp==outside.cap-80,"Subsequent jumps only reach six meters from previous target")

func cage():
 var m=arena(3)
 var q=Vector2.RIGHT*11
 var b=m.u[4]
 b.p=q
 m.command(2,3,q)
 finish(m)
 check(m.strikes.size()==1 and b.hp==b.cap,"Cage warns before the first pulse")
 var view=View.new().build(m,1,[])
 check(view.strikes.size()==1 and not view.strikes[0].has("anchors"),"Enemies see warning without hidden wall IDs")
 m.clock+=1.5
 m.resolve_strikes()
 check(b.hp==b.cap-55 and m.strikes.size()==1,"First thunder hit and fresh warning")
 b.p+=Vector2.UP*5
 m.clock+=1.5
 m.resolve_strikes()
 check(b.hp==b.cap-55,"Leaving the eye avoids damage")
 b.p=q
 m.clock+=1.5
 m.resolve_strikes()
 check(b.hp==b.cap-110 and m.strikes.is_empty(),"Exactly three pulses")
 m=arena(3)
 m.command(2,3,q)
 finish(m)
 m.u[6].p=q
 m.command(6,Cmd.SHATTER,q)
 m.clock=m.u[6].spell.ends
 m.resolve_strikes()
 check(m.strikes.is_empty() and m.u[6].cd[3]>0,"Shatter grounds the entire cage")

func _initialize():
 bolts()
 dwarves()
 orcs()
 blast()
 cage()
 quit(1 if failures else 0)
