extends SceneTree
const Match=preload("res://.tmp/reuse/original/match.gd")
const W=preload("res://.tmp/reuse/original/warrior.gd")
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

func _initialize():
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
 check(a.frenzy==4 and a.wait==.32,"Frenzy doubles basic attack speed")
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
