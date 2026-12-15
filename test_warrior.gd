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
   if m.u[id].has("ranks"): m.u[id].ranks=[1,1,1,1]
   m.u[id].p=Vector2(-40+id*3,22)
 m.u[0].p=Vector2.ZERO
 m.u[4].p=Vector2(2,0)
 for b in m.u.values(): b.goal=b.p
 W.claim(m.u[0],race)
 return m

func _initialize():
 for race in 4:
  var m=arena(race)
  check(W.front(m.u[0])==(race in [0,3]),"Role pairing %d"%race)
  check(not W.claim(m.u[0],1) and not W.claim(m.u[1],2),"Seats keep the original kit")
  check(not W.claim(m.u[4],4) and not W.claim(m.u[4],-1),"Unknown choices rejected")
  if W.front(m.u[0]):
   frontline(race)
   barrier(race)
  else:
   blade(race)
   ghost(race)
 pursuit()
 var world=arena(0)
 var guard=world.u[0]
 var shade=world.u[4]
 world.basic_attack(guard,shade,world.troop_stats(guard),true)
 check(shade.hp==shade.cap-39.5,"Vanguard deals 35 base plus opening damage to units")
 shade.shadow_until=W.SHADOW
 world.use_bot_skills(guard,shade,1.,world.TurnPlan.new())
 check(guard.guard_until>0 and guard.cd[1]==0 and guard.cd[3]==0,"Vanguard saves Stomp and Axe Dance against invulnerability")
 world.clock=W.SHADOW
 world.use_bot_skills(guard,shade,1.,world.TurnPlan.new())
 check(guard.cd[1]>0 and guard.cd[3]>0,"Vanguard retaliates as Dark Side expires")
 quit(failures)

func frontline(race):
 for i in 4:
  var m=arena(race)
  var a=m.u[0]
  a.level=1+i*3
  a.ranks[0]=i+1
  var b=m.u[5]
  b.p=Vector2.RIGHT*(6+i)
  var ally=m.u[2]
  ally.p=Vector2.UP*8
  m.hurt(b,ally,100.)
  check(ally.hp==ally.cap-[82.,77.,67.,57.][i],"Protection at rank %d"%(i+1))
  var hp=ally.hp
  m.hurt(b,ally,10.)
  check(ally.hp==hp-4.5,"Small hits cannot vanish")
  ally.p*=1.1
  hp=ally.hp
  m.hurt(b,ally,100.)
  check(ally.hp==hp-100,"Out of aura")
  m.u[4].p=b.p+Vector2.RIGHT*2
  m.command(0,0,b.p)
  check(is_equal_approx(a.cd[0],(18-i)*(1.-.08*i)) and b.taunt_until==2.+i*.5 and not W.forced(m,m.u[4]),"Cry reach, duration and cooldown")
  m.command(5,0,a.p)
  check(b.cd[0]==0,"Cannot throw during taunt")
  var initial=b.p
  m.tick_unit(b,.05)
  check(b.p.x<initial.x and a.hp==a.cap,"Shooter closes instead of firing")
  b.p=Vector2.RIGHT*2
  m.tick_unit(b,.05)
  check(a.hp<a.cap and b.wait>=.65,"Forced melee")
  m.clock=b.taunt_until
  check(not W.forced(m,b),"Taunt ends")
 var game=arena(race)
 var hero=game.u[0]
 var foe=game.u[4]
 W.claim(foe,0)
 game.u[6].p=Vector2.UP*3
 game.command(6,1,hero.p)
 game.command(0,1,foe.p)
 check(W.locked(game,foe) and not game.u[6].spell and foe.hp==foe.cap-55,"Stomp interrupts nearby channels")
 game.command(0,3,foe.p)
 game.command(0,2,foe.p)
 check(hero.guard_until==0,"Channel excludes shield")
 game.clock=.5
 W.advance(game,hero)
 check(foe.hp==foe.cap-76,"First dance beat")
 game.clock=4.
 W.advance(game,hero)
 check(foe.hp==foe.cap-475 and hero.dance_until==0,"Eight beats at any tick rate")
 hero.cd[3]=0
 game.command(0,3,foe.p)
 game.command(4,1,hero.p)
 check(hero.dance_until==0,"Stomp interrupts the dance")

func barrier(race):
 var m=arena(race)
 var a=m.u[0]
 var b=m.u[5]
 var ally=m.u[2]
 m.u[4].p=Vector2.DOWN*12
 b.p=Vector2(8,1.25)
 b.aim=Vector3.LEFT
 ally.p=Vector2(-2,1.25)
 m.command(0,2,b.p-Vector2.DOWN*1.25)
 m.shoot(b)
 check(ally.hp==ally.cap and a.counter_until>0,"Shield catches a shot outside the owner's body")
 m.hurt(b,a,100.)
 check(a.hp==a.cap-35,"Frontal reduction")
 b.p=Vector2.LEFT*8
 m.hurt(b,a,100.)
 check(a.hp==a.cap-135,"Flanking bypasses shield")
 b.p=Vector2(8,1.25)
 m.clock=4.
 m.shoot(b)
 check(ally.hp<ally.cap,"Expired barrier allows shot")

func blade(race):
 var m=arena(race)
 var a=m.u[0]
 var b=m.u[4]
 b.p=Vector2(8,7)
 var far=m.spawn("soldier",1,Vector2(8,17))
 m.command(0,1,b.p,PackedVector2Array([Vector2(INF,1)]))
 check(a.cd[1]==0,"Reject invalid path")
 var oversized=PackedVector2Array()
 oversized.resize(W.SAMPLES+1)
 m.command(0,1,b.p,oversized)
 check(a.cd[1]==0,"Reject oversized path")
 m.command(0,3,b.p,PackedVector2Array([b.p]))
 check(a.shadow_until==0,"Stroke is only allowed on Knife Motion")
 m.command(0,1,b.p,PackedVector2Array([Vector2(8,0),Vector2(8,8),Vector2(8,6),Vector2(8,17)]))
 check(b.hp==b.cap-100 and far.hp==far.cap,"Bent slash caps total length and hits once")
 m.command(0,0,a.p)
 m.basic_attack(a,b,m.troop_stats(a),true)
 check(is_equal_approx(a.wait,.64/1.55),"Swift attacks")
 m.command(0,2,Vector2.RIGHT*20)
 check(a.p==Vector2.RIGHT*8 and a.goal==a.p,"Poof caps displacement")
 a.cd[2]=0
 m.spawn("wall",1,Vector2.RIGHT*11)
 m.command(0,2,Vector2.RIGHT*18)
 check(a.p.x<11,"Poof respects walls")

func ghost(race):
 var m=arena(race)
 var a=m.u[0]
 var b=m.u[4]
 var rear=m.u[5]
 rear.p=Vector2.LEFT*3
 m.command(0,3,b.p)
 m.hurt(b,a,500)
 check(a.hp==a.cap,"Shadow invulnerable")
 b.shield=2.
 m.hurt(a,b,100.)
 check(a.echo==32,"Echo measures post-defense damage")
 b.shield=0.
 var creep=m.spawn("soldier",1,Vector2.UP*4)
 creep.hp=8
 m.hurt(a,creep,500.)
 check(a.echo==40,"No overkill credit")
 m.clock=W.SHADOW
 W.advance(m,a)
 check(b.hp==b.cap-72 and rear.hp==rear.cap and a.echo==0,"Front cone replays once")
 m.hurt(b,a,100.)
 check(a.hp==a.cap-100,"Vulnerable after release")
 a.cd[3]=0
 m.command(0,3,b.p)
 m.hurt(a,b,1000.)
 check(a.echo==450,"Echo safety cap")
 W.reset(a)
 check(a.echo==0 and a.shadow_until==0,"No carryover")

func pursuit():
 var m=arena(0)
 var a=m.u[0]
 var b=m.u[4]
 b.p=Vector2.RIGHT*7
 var decoy=m.spawn("soldier",1,b.p+Vector2.UP)
 m.command(0,10,b.p)
 check(a.target==b.id,"Precise click")
 m.command(0,10,decoy.p)
 check(a.target==decoy.id,"Switch focus")
 b.p=Vector2.RIGHT*40
 m.command(0,10,b.p)
 check(a.target==-1,"Fog prevents targeting")
