extends SceneTree
const Match=preload("res://.tmp/reuse/original/match.gd")
const Z=preload("res://.tmp/reuse/original/wizard.gd")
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
 m.u[2].p=Vector2.ZERO
 for b in m.u.values(): b.goal=b.p
 Z.claim(m.u[2],race)
 return m

func check_kit(race):
 var m=arena(race)
 var a=m.u[2]
 var friend=m.u[0]
 var enemy=m.u[4]
 var label=Z.TITLES[race]+" "
 friend.p=Vector2(2,0)
 friend.hp-=100
 enemy.p=friend.p
 enemy.hp-=20
 m.command(2,0,friend.p)
 check(friend.hp==friend.cap-100+Z.HEAL[race] and enemy.hp==enemy.cap-20,label+"heals allies only")
 check(m.support[0].has(2) and a.mana==80,label+"healing assist and cost")
 if race==2: check(friend.shield==1.5 and enemy.shield==0,"Ward shields friends")
 if race==3: check(friend.boost==3 and enemy.boost==0,"Surge hastens friends")
 a.hp=100
 var hp=enemy.hp
 m.command(2,1,enemy.p)
 m.command(2,1,enemy.p)
 check(a.mana==60 and m.strikes.size()==1 and hp==enemy.hp,label+"cooldown and cast delay")
 m.clock=.66
 m.resolve_strikes()
 check(enemy.hp==hp-Z.DAMAGE[race],label+"damage on impact")
 if race==2: check(enemy.slow_until==m.clock+3,"Rift slows on impact")
 if race==3: check(a.hp==125,"Tempest drains once per enemy")
 var at=Vector2(0,-8)
 var tree=m.spawn("tree",2,at+Vector2.LEFT*3)
 var near=m.spawn("tree",2,at)
 if race==2: at=Vector2(0,-14)
 m.command(2,2,at)
 var ally=m.u[m.serial-1]
 check(ally.k=="treant" and ally.p==at and ally.summoner==2 and ally.life==Z.LIFE[race] and ally.hp==Z.HEALTH[race],label+"summon stats and position")
 check(tree.hp>0 and (near.hp>0)==(race==2),label+"tree consumption")
 m.hurt(ally,enemy,1000)
 check(a.gold==125 and a.xp==50,label+"summon awards kill to caster")
 var q=Vector2(13,0)
 var plan=Z.layout(m,a,q,true)
 var start=m.serial
 m.command(2,3,q)
 var ok=m.serial-start==plan.size() and plan.size()==(3 if race==0 else 5)
 for j in m.serial-start:
  var wall=m.u[start+j]
  ok=ok and wall.p==plan[j].p and wall.life==Z.WALL_LIFE[race] and wall.hp==(450 if race==2 else 270)
 check(ok and a.mana==20,label+"wall matches preview")
 for j in 4: check(a.cd[j]==Z.TIMES[race][j],label+Z.SKILLS[race][j]+" cooldown")
 m.u[start].life=.01
 ally.life=.01
 m.tick(.05)
 check(not m.u.has(start) and not m.u.has(ally.id),label+"wall and summon expire")

func _initialize():
 for race in 4: check_kit(race)
 var m=arena(3)
 var a=m.u[2]
 check(m.claim_crown(0,1) and not Z.claim(a,2) and a.lineage==3,"Race independent of King and retained on replacement")
 check(not Z.claim(m.u[6],4) and not Z.claim(m.u[6],-1) and not Z.claim(m.u[0],0),"Reject invalid claims")
 m.command(2,2,Vector2.RIGHT*8)
 check(a.mana==100 and a.cd[2]==0,"No tree costs nothing")
 m.spawn("tree",2,Vector2.RIGHT*19)
 m.command(2,2,Vector2.RIGHT*40)
 check(a.mana==100 and a.cd[2]==0,"Tree beyond reach cannot be consumed")
 m=arena(2)
 a=m.u[2]
 m.command(2,2,a.p)
 check(a.mana==100 and a.cd[2]==0,"Blocked golem is free")
 a.mana=19
 for i in 4: m.command(2,i,Vector2.RIGHT*8)
 check(a.mana==19 and a.cd==[0.,0.,0.,0.],"Insufficient mana cancels every spell")
 a.fire=true
 a.aim=Vector3(1,-2,0).normalized()
 m.u[4].p=Vector2(6,0)
 m.tick(.05)
 check(is_equal_approx(a.mana,23.2) and a.refund_until>0,"Basic hit restores mana even while looking down")
 m=arena(0)
 a=m.u[2]
 var q=Vector2(12,0)
 m.spawn("tree",2,q)
 var plan=Z.layout(m,a,q,true)
 m.command(2,3,q)
 check(not plan[1].free and m.u[m.serial-1].p==plan[2].p and m.u[m.serial-2].p==plan[0].p,"Partial wall skips occupied sections")
 a.cd[3]=0
 m.command(2,3,q)
 check(a.mana==80 and a.cd[3]==0,"Fully blocked wall is free")
 m=arena(3)
 a=m.u[2]
 a.hp=100
 for i in 5: m.spawn("guard",2,q+Vector2.UP*i*.5)
 m.command(2,1,q)
 m.clock=1
 m.resolve_strikes()
 check(a.hp==145,"Tempest healing capped against groups")
 quit(1 if failures else 0)
