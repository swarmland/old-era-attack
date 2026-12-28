extends SceneTree
const Match=preload("res://match.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func _init():
 var m=Match.new()
 var a=m.u[0]
 var enemy=m.u[4]
 m.command(0,m.Cmd.TRAIN_SKILL,a.p)
 m.hurt(a,m.spawn("wall",1,Vector2.ZERO),1000)
 check(a.gold==80 and a.xp==0 and m.banks[0][0]==140,"Walls cannot be farmed for rewards")
 for i in 5: m.hurt(a,m.spawn("soldier",1,Vector2.ZERO),500)
 check(a.level==2 and a.xp==0 and a.points==1 and a.cap==4550 and is_equal_approx(a.power,1.02),"Five troops per level")
 check(a.gold==190 and m.banks[0][0]==180,"Trained soldiers pay full personal and city gold")
 m.command(0,8,a.p)
 check(a.points==0 and is_equal_approx(a.power,1.07),"Warrior Strength adds five percent of base power")
 var wizard=m.u[2]
 m.command(2,m.Cmd.TRAIN_SKILL,wizard.p)
 m.reward(wizard,0,100)
 m.command(2,8,wizard.p)
 check(wizard.cap==4110 and is_equal_approx(wizard.power,1.14),"Wizard level and Strength each grant seven percent")
 m.reward(wizard,0,800)
 check(wizard.level==10 and wizard.cap==4750,"Early Wizard durability converges at level ten")
 for i in 56: m.reward(a,0,50)
 check(a.level==30 and a.points==28 and a.xp==0 and a.cap==8450,"Levels and talents stop at thirty")
 m.command(0,9,a.p)
 check(a.cap==8710 and a.points==27,"Fortitude adds 260 health")
 var money=a.gold
 m.reward(a,45,50)
 check(a.gold==money+45 and a.level==30,"Level cap preserves gold income")
 m=Match.new()
 a=m.u[0]
 enemy=m.u[4]
 var reinforcement=m.spawn("soldier",1,Vector2.ZERO)
 reinforcement.life=20.
 m.hurt(a,reinforcement,500)
 check(a.gold==91 and a.xp==10 and m.banks[0][0]==144,"Temporary infantry pay half gold and XP")
 var spirit=m.spawn("treant",1,Vector2.ZERO)
 spirit.life=18.
 spirit.summoner=6
 m.hurt(m.u[3],spirit,1000)
 check(m.banks[0][0]==159,"King sends both halves of a summon reward to the city")
 var shrine_ally=m.spawn("treant",1,Vector2.ZERO)
 shrine_ally.life=40.
 m.hurt(m.u[1],shrine_ally,1000)
 check(m.u[1].gold==91 and m.u[1].xp==0 and m.banks[0][0]==163,"Shrine treants grant reduced gold and no Shooter XP")
 m=Match.new()
 a=m.u[0]
 enemy=m.u[4]
 for i in 5:
  enemy.hp=enemy.cap
  m.hurt(a,enemy,enemy.cap)
  check(m.bounty(a)==[0,0,15,30,45][i],"Bounty after %d consecutive hero kills"%(i+1))
 enemy.hp=enemy.cap
 m.hurt(enemy,a,a.cap)
 check(enemy.gold==170 and enemy.xp==74 and a.streak==0 and m.bounty(a)==0,"Shutdown pays once and resets")
 m.hurt(enemy,a,a.cap)
 check(enemy.gold==170,"Repeated damage to a corpse does not pay")
 m=Match.new()
 a=m.u[1]
 a.gold=300
 for i in [5,5,6,6,7,8]: m.command(1,i,a.p)
 check(is_equal_approx(a.power,1.) and a.cap==4550 and a.hp==a.cap and a.gold==20 and a.items==m.Armor.NAMES,"Each armor piece charges once and grants HP without changing power")
 var base=m.spawn("tower",1,a.p+Vector2.RIGHT*25)
 m.hurt(a,base,100)
 check(base.hp==350,"Distant Shooter damage against buildings reduced")
 a.p=base.p+Vector2.LEFT*8
 m.hurt(a,base,100)
 check(base.hp==285,"Close Shooter damage against buildings reduced less")
 m.hurt(m.u[0],base,100)
 check(base.hp==185,"Other heroes keep normal building damage")
 m=Match.new()
 a=m.u[0]
 m.equip_bot(a)
 check(a.gold==20 and a.items==["Vitality"],"Bots pay the same prices")
 m.Warrior.claim(a,3)
 a.gold=200
 a.points=1
 m.equip_bot(a)
 check(a.points==1 and a.gold==200 and a.items.size()==1,"Bots preserve a disconnected player's build")
 m.hurt(m.u[4],a,a.cap-100)
 m.command(0,2,a.p)
 check(a.shield==0 and a.guard_until==4.,"Orc protection is directional")
 m.u[4].p=a.p+Vector2.RIGHT*2
 m.u[4].wait=1.
 m.humans[0]=true
 m.humans[4]=true
 m.humans[2]=true
 m.tick(.05)
 check(is_equal_approx(a.hp,100.),"Shield does not steal health")
 m=Match.new()
 var shooter=m.u[1]
 shooter.gold=400
 for i in 7: m.equip_bot(shooter)
 check(shooter.tuning[0]==1 and shooter.gold>=m.Gear.COST[0],"Bot can tune with 400 gold and still afford a refill")
 var caster=m.u[2]
 caster.lineage=3
 var tree=m.spawn("tree",2,caster.p+Vector2.UP*7)
 check(m.Wizard.bot_site(m,caster,{p=tree.p}).id==tree.id,"Wizard bot finds an off-axis tree")
 m=Match.new()
 for step in 1680: m.tick(.05)
 for id in [0,4]:
  check(m.u[id].hp>0 and m.u[id].p.distance_to(m.shrine.p)<6.,"Warrior %d reaches the first ford before capture opens"%id)
 check(not m.shrine_open() and m.shrine.progress==0,"Early arrival grants no capture progress")
 m=Match.new()
 m.humans[0]=true
 var home=m.u[0].p
 for step in 60: m.tick(.05)
 check(m.u[0].p==home,"Opening shrine rotation respects player control")
 m=Match.new()
 m.humans[3]=true
 m.clock=400.
 m.tick(.05)
 check(m.u[7].p==m.u[7].home,"Bot King holds while palace stands")
 m.command(3,10,Vector2.ZERO)
 m.tick(.05)
 check(m.Fort.inside(0,m.u[3].p) and m.u[7].p==m.u[7].home,"Both Kings remain in their castles")
 quit(failures)
