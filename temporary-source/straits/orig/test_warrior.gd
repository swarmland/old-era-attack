extends SceneTree
const Match=preload("res://match.gd")
const W=preload("res://warrior.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func arena(race):
 var m=Match.new()
 for id in m.u.keys():
  if id>=8: m.u.erase(id)
  else:
   m.humans[id]=true
   m.u[id].p=Vector2(-40+id*3,22)
 m.u[0].p=Vector2.ZERO
 m.u[4].p=Vector2(2,0)
 for b in m.u.values(): b.goal=b.p
 W.claim(m.u[0],race)
 return m

func prime(m):
 for j in 3: W.hit(m,m.u[0],m.u[4])

func check_auras():
 var m=arena(0)
 var leader=m.u[0]
 var ally=m.u[1]
 var enemy=m.u[4]
 ally.p=Vector2.UP*8
 var soldier=m.spawn("soldier",0,ally.p)
 check(W.covers(leader,soldier) and W.covers(leader,ally),"Aura includes troops and heroes on its edge")
 for kind in ["siege","villager","tower","wall"]:
  check(not W.covers(leader,m.spawn(kind,0,ally.p)),kind+" excluded from aura")
 check(not W.covers(leader,leader) and not W.covers(leader,enemy),"No self or enemy aura")
 m.hurt(ally,enemy,100.)
 check(enemy.hp==enemy.cap-106 and m.support[1].has(0),"Vanguard rewards coordinated focus and gets support credit")
 enemy.hp=enemy.cap*.5
 m.hurt(ally,enemy,100.)
 check(enemy.hp==enemy.cap*.5-100,"Vanguard stops at half health")
 enemy.hp=enemy.cap
 enemy.p=Vector2.RIGHT*9
 m.hurt(ally,enemy,100.)
 check(enemy.hp==enemy.cap-100,"Vanguard cannot amplify attacks outside the formation")
 enemy.p=Vector2.RIGHT
 var pet=m.spawn("treant",0,ally.p)
 pet.summoner=2
 m.hurt(pet,enemy,100.)
 check(enemy.hp==enemy.cap-206,"Summons use their own position before credit goes to the caster")
 var tower=m.spawn("tower",1,enemy.p)
 m.u[2].p=ally.p
 m.hurt(m.u[2],tower,100.)
 check(tower.hp==tower.cap-100,"Buildings are immune to focus bonuses")
 m=arena(1)
 leader=m.u[0]
 ally=m.u[2]
 enemy=m.u[4]
 ally.p=Vector2.UP*3
 soldier=m.spawn("soldier",0,ally.p)
 soldier.hp=12
 ally.hp=500
 m.basic_attack(leader,enemy,m.troop_stats(leader),true)
 check(soldier.hp==16 and ally.hp==500,"Sunlight picks the lowest health fraction once per hit")
 soldier.hp=0
 m.basic_attack(leader,enemy,m.troop_stats(leader),true)
 check(ally.hp==508 and m.support[2].has(0),"Sunlight helps a wounded hero and skips corpses")
 ally.hp=ally.cap*.5
 m.basic_attack(leader,enemy,m.troop_stats(leader),true)
 check(ally.hp==ally.cap*.5,"Sunlight stops at half health")
 m=arena(2)
 ally=m.u[1]
 ally.p=Vector2.ZERO
 enemy=m.u[5]
 enemy.p=Vector2.RIGHT*9
 m.hurt(enemy,ally,100.)
 check(ally.hp==ally.cap-92 and W.slow_factor(m,ally)==.8,"Stonewarden protects allies from distant hits and halves slows")
 enemy.p=Vector2.RIGHT*8
 m.hurt(enemy,ally,100.)
 check(ally.hp==ally.cap-192,"Close attacks bypass Stone Veil")
 ally.p=Vector2.UP*8.1
 m.hurt(enemy,ally,100.)
 check(ally.hp==ally.cap-292 and W.slow_factor(m,ally)==.6,"Leaving range removes both passives immediately")
 m=arena(3)
 leader=m.u[0]
 ally=m.u[2]
 ally.p=Vector2.UP*3
 enemy=m.u[4]
 enemy.hp=enemy.cap*.25
 m.hurt(ally,enemy,100.)
 m.hurt(ally,enemy,100.)
 check(enemy.hp==enemy.cap*.25-208,"Blood Hunt starts strictly below one quarter health")
 leader.hp=0
 m.hurt(ally,enemy,100.)
 check(enemy.hp==enemy.cap*.25-308,"A fallen Warrior provides no bonuses")

func _initialize():
 check_guard()
 check_pursuit()
 check_auras()
 var m=arena(0)
 var a=m.u[0]
 var b=m.u[4]
 check(m.claim_crown(0,2) and a.lineage==0,"Warrior is independent of the King")
 check(not W.claim(a,1) and a.lineage==0,"Replacement inherits race")
 check(not W.claim(b,4) and not W.claim(b,-1) and not W.claim(m.u[1],3),"Invalid choices rejected")
 W.hit(m,a,m.spawn("wall",1,Vector2(12,0)))
 check(a.momentum==0,"Buildings give no Momentum")
 for j in 30: m.tick(.05)
 check(a.momentum==3,"Basic attacks fill Momentum")
 b.p=Vector2(10,0)
 m.command(0,0,a.p)
 check(a.momentum==3,"A miss preserves Momentum")
 a.cd[0]=0
 b.p=Vector2(6,0)
 var hp=b.hp
 m.command(0,0,a.p)
 check(b.hp==hp-117 and a.momentum==0,"Empowered Cleave extends reach and damage")
 m.command(0,0,a.p)
 check(b.hp==hp-117,"Cooldown prevents repeat")
 m.command(0,2,a.p)
 check(a.shield==3,"Iron skin protects Vanguard")
 m.command(0,3,Vector2.RIGHT*15)
 check(m.strikes.back().p==a.p and m.strikes.back().r==6,"Quake centered on caster")
 prime(m)
 m.clock+=6.
 m.tick(.05)
 check(a.momentum==0,"Momentum expires out of combat")

 m=arena(1)
 a=m.u[0]
 var ally=m.u[1]
 ally.p=Vector2.UP*5
 a.hp-=100
 ally.hp-=70
 prime(m)
 m.command(0,0,a.p)
 check(a.hp==a.cap-19 and ally.hp==ally.cap-25,"Empowered Siphon heals the party")
 check(m.support[1].has(0),"Healing grants assist credit")
 m.command(0,2,a.p)
 check(ally.shield==2 and ally.boost==4 and m.u[4].shield==0,"War cry only aids allies")
 m.command(0,3,Vector2(30,0))
 check(m.strikes[0].p==Vector2(18,0) and m.strikes[0].r==4,"Sunfall respects cast range")

 m=arena(2)
 a=m.u[0]
 b=m.u[4]
 prime(m)
 m.command(0,0,a.p)
 check(a.shield==2 and b.slow_until==4,"Empowered Crush shields and slows")
 b.goal=b.p+Vector2.RIGHT*5
 m.tick(.05)
 check(is_equal_approx(b.p.x,2.18),"Slow reduces walking speed by 40%")
 m.u[1].p=Vector2(0,5)
 m.command(0,2,a.p)
 check(a.shield==3 and m.u[1].shield==3 and m.u[2].shield==0,"Bulwark has a limited radius")
 m.command(0,3,b.p)
 hp=b.hp
 m.resolve_strikes()
 check(b.hp==hp,"Fault line gives time to dodge")
 m.clock+=.81
 m.resolve_strikes()
 check(b.hp==hp-120 and b.slow_until==m.clock+4,"Fault line applies control on impact")

 m=arena(3)
 a=m.u[0]
 b=m.u[4]
 a.hp=180
 b.hp=160
 for j in 3: m.spawn("soldier",1,Vector2.UP*(j+1))
 prime(m)
 m.command(0,0,a.p)
 check(b.hp==67 and a.hp==255,"Rend rewards wounded targets and caps healing")
 m.command(0,2,a.p)
 m.tick(.05)
 check(a.frenzy==2.5 and a.wait==.32,"Frenzy doubles basic attack speed")
 m.command(0,3,a.p)
 b.hp=160
 m.clock+=.81
 m.resolve_strikes()
 check(b.hp==0,"Ruin checks health on impact")
 m.hurt(m.u[5],a,10000)
 check(a.frenzy==0 and a.momentum==0,"Death clears Momentum and Frenzy")

 m=arena(0)
 a=m.u[0]
 m.command(0,10,m.u[4].p)
 check(a.target==4,"Chase selects a visible enemy")
 m.command(0,1,Vector2.LEFT*9)
 check(a.target==-1 and a.goal==a.p,"Retreating breaks chase")
 for race in 4:
  m=arena(race)
  a=m.u[0]
  m.command(0,1,Vector2.UP*18)
  check(a.p==Vector2.UP*W.RUSH[race] and a.goal==a.p and a.mana==100,W.TITLES[race]+" rush distance and no mana cost")
  check(a.cd[1]==W.TIMES[race][1],W.TITLES[race]+" rush cooldown")
 quit(1 if failures else 0)

func check_guard():
 for race in 4:
  var m=arena(race)
  var a=m.u[0]
  var b=m.u[4]
  m.command(0,0,a.p)
  m.command(0,2,b.p)
  a.face=-PI/2
  b.p=Vector2.LEFT*2
  m.hurt(b,a,100.)
  check(a.hp==a.cap-32 and a.momentum==0,"Rear hit bypasses guard and preserves the normal shield")
  check(a.cd[0]==W.TIMES[race][0],"Rear attacks cannot refresh Q")
  b.p=Vector2.RIGHT.rotated(W.GUARD_HALF_ANGLE)*2
  m.hurt(b,a,100.)
  check(a.hp==a.cap-48 and a.momentum==1 and a.counter_until>0,"Guard catches the edge even after facing changes")
  check(a.cd[0]==0,"Guard refreshes a spent Q")
  m.command(0,0,a.p)
  var after_counter=a.hp
  m.command(0,2,b.p)
  m.hurt(b,a,100.)
  check(a.cd[0]==W.TIMES[race][0],"Counterattack spends Q and cannot refresh twice")
  check(a.hp==after_counter-32 and a.momentum==1,"Only one guard per F cooldown")
  m.hurt(b,a,100000.)
  check(a.counter_until==0 and a.guard_until==0 and a.momentum==0,"Death resets guard")
 var m=arena(0)
 var a=m.u[0]
 var b=m.u[4]
 m.command(0,2,b.p)
 var pet=m.spawn("treant",1,b.p)
 pet.summoner=6
 m.hurt(pet,a,100.)
 check(a.momentum==0 and a.guard_until>0,"Summons cannot trigger or waste a guard")
 m.clock=W.GUARD_TIME
 m.hurt(b,a,100.)
 check(a.momentum==0,"Hit at the deadline is too late")
 a.cd[2]=0.
 W.hit(m,a,b)
 W.hit(m,a,b)
 m.command(0,2,b.p)
 var before=a.hp
 m.hurt(b,a,400.)
 check(a.hp==before-96 and a.momentum==3,"Guard caps prevention and primes the third stack")
 m.command(0,0,a.p)
 check(b.hp==b.cap-117 and a.momentum==0,"Guard can lead directly into empowered Cleave")

func check_pursuit():
 var m=arena(0)
 var a=m.u[0]
 var b=m.u[4]
 b.p=Vector2.RIGHT*7
 var decoy=m.spawn("soldier",1,b.p+Vector2.UP)
 m.command(0,10,b.p)
 check(a.target==b.id,"A later spawn cannot steal a precise click")
 m.command(0,10,decoy.p)
 check(a.target==decoy.id,"Pointing at another unit switches focus")
 m.command(0,1,b.p)
 check(a.target==b.id and b.hp==b.cap-46,"Rush follows the aimed survivor in a crowd")
 m=arena(0)
 a=m.u[0]
 b=m.u[4]
 b.hp=1.
 m.command(0,1,b.p)
 check(b.hp==0 and a.target==-1,"A lethal rush never starts pursuit")
 m=arena(0)
 a=m.u[0]
 b=m.u[4]
 b.p=Vector2.RIGHT*17
 m.command(0,1,b.p)
 check(a.target==-1,"A rush short of contact cannot start a chase")
 b.p=Vector2.RIGHT*40
 m.command(0,10,b.p)
 check(a.target==-1,"Clicking in fog cannot lock a hidden hero")
