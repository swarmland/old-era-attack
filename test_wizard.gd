extends SceneTree
const Match=preload("res://match.gd")
const Roster=preload("res://roster.gd")
const Cmd=preload("res://commands.gd")
const Z=preload("res://wizard.gd")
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
 m.u[2].p=Vector2.ZERO
 for b in m.u.values(): b.goal=b.p
 Z.claim(m.u[2],race)
 return m

func finish(m):
 var a=m.u[2]
 if not a.spell:
  check(false,"Expected a pending cast")
  return
 var slot=a.spell.slot
 var mana=a.mana
 var end=a.spell.ends
 m.clock=end-.001
 m.resolve_strikes()
 check(a.spell and a.mana==mana and a.cd[slot]==0,"No early release or cost for slot "+str(slot))
 m.clock=end
 m.resolve_strikes()
 check(not a.spell,"Cast finishes at the deadline")

func check_kit(race):
 var m=arena(race)
 var a=m.u[2]
 # Keep Vanguard out of range when measuring base spell damage.
 var friend=m.u[1]
 var enemy=m.u[4]
 var label=Z.TITLES[race]+" "
 friend.p=Vector2(2,0)
 friend.hp-=200
 enemy.p=friend.p
 enemy.hp-=20
 m.command(2,0,friend.p)
 finish(m)
 check(friend.hp==friend.cap-200+2*Z.HEAL[race] and enemy.hp==enemy.cap-20,label+"heals allies only")
 check(m.support[friend.id].has(2) and a.mana==80,label+"healing assist and cost")
 if race==2: check(friend.shield==1.5 and enemy.shield==0,"Ward shields friends")
 if race==3: check(friend.boost==3 and enemy.boost==0,"Surge hastens friends")
 a.hp=100
 var hp=enemy.hp
 m.command(2,1,enemy.p)
 m.command(2,1,enemy.p)
 check(a.mana==80 and m.strikes.size()==1 and hp==enemy.hp,label+"cooldown and cast delay")
 finish(m)
 check(a.mana==60 and m.strikes.is_empty(),label+"single impact cost")
 check(enemy.hp==hp-Z.DAMAGE[race],label+"damage on impact")
 if race==2: check(enemy.slow_until==m.clock+3,"Rift slows on impact")
 if race==3: check(a.hp==145,"Chain Storm can drain 45 from a single target")
 var at=Vector2(0,-8)
 var tree=m.spawn("tree",2,at+Vector2.LEFT*3)
 var near=m.spawn("tree",2,at)
 if race==2: at=Vector2(0,-14)
 m.command(2,2,at)
 finish(m)
 var ally=m.u[m.serial-1]
 check(ally.k=="treant" and ally.p==at and ally.summoner==2 and ally.life==Z.LIFE[race] and ally.hp==Z.HEALTH[race],label+"summon stats and position")
 check(tree.hp>0 and (near.hp>0)==(race==2),label+"tree consumption")
 m.hurt(ally,enemy,enemy.cap)
 check(a.gold==125 and a.xp==50,label+"summon awards kill to caster")
 var q=Vector2(13,0)
 var plan=Z.layout(m,a,q,true)
 var start=m.serial
 m.command(2,3,q)
 finish(m)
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

func check_shift(race):
 var m=arena(race)
 var a=m.u[2]
 var ally=m.u[1]
 var enemy=m.u[4]
 var q=Vector2(12,0)
 var hp=enemy.hp
 var label=Z.TITLES[race]+" "
 enemy.p=Vector2.RIGHT*5
 ally.p=enemy.p
 var tower=m.spawn("tower",1,enemy.p)
 var neutral=m.spawn("guard",2,enemy.p)
 m.command(2,Cmd.FROST,q)
 m.command(2,1,q)
 finish(m)
 check(a.mana==80 and a.cd[1]==Z.TIMES[race][1] and m.strikes.is_empty(),label+"Frost shares E")
 check(enemy.hp==hp-45 and enemy.slow_until==m.clock+2 and ally.hp==ally.cap,label+"Frost centers on caster")
 check(tower.hp==tower.cap and neutral.hp==neutral.cap,label+"Frost skips forts and neutrals")
 ally.p=q
 ally.blind=2.
 ally.slow_until=3.
 ally.mark_end=4.
 var captive=m.spawn("soldier",0,q)
 captive.taunt_until=m.clock+3.
 captive.taunter=4
 var stunned=m.spawn("archer",0,q)
 stunned.stun_until=m.clock+3.
 enemy.p=q
 enemy.blind=2.
 var healthy=m.spawn("soldier",0,q)
 var protected=m.spawn("soldier",0,q+Vector2.UP*5)
 protected.slow_until=2.
 protected.shield=3.
 var outside=m.spawn("soldier",0,q+Vector2.UP*5.1)
 outside.blind=1.
 check(Z.cleanse_target(m,a,protected,q) and not Z.cleanse_target(m,a,enemy,q) and not Z.cleanse_target(m,a,outside,q),label+"Purify preview checks range and side")
 m.command(2,Cmd.PURIFY,q)
 finish(m)
 check(captive.shield==1. and not m.Warrior.locked(m,captive) and not captive.has("taunter"),label+"Purify breaks forced melee")
 check(stunned.shield==1. and not m.Warrior.locked(m,stunned),label+"Purify breaks Stomp")
 check(ally.shield==1. and healthy.shield==0 and enemy.shield==0,label+"Only cleansed allies gain a shield")
 check(protected.shield==3. and protected.slow_until==0. and outside.blind>0 and outside.shield==0,label+"Purify preserves longer shields and respects the edge")
 check(ally.blind==0 and ally.slow_until==0 and ally.mark_end==0 and m.support[ally.id].has(2),label+"Purify cleanses and earns support")
 check(a.mana==60 and a.cd[2]==Z.TIMES[race][2] and enemy.blind==2,label+"Purify affects only allies")
 var wall=m.spawn("wall",1,q)
 wall.summoner=6
 var own=m.spawn("wall",0,q+Vector2.UP*3)
 own.summoner=2
 var permanent=m.spawn("wall",1,q)
 var far=m.spawn("wall",1,q+Vector2.RIGHT*12)
 far.summoner=6
 m.command(2,Cmd.SHATTER,q)
 finish(m)
 check(a.mana==40 and a.cd[3]==Z.TIMES[race][3] and wall.hp==0 and own.hp==0,label+"Shatter clears both teams' conjured walls")
 check(permanent.hp>0 and far.hp>0 and a.xp==0,label+"Shatter respects range and protects permanent defenses")

func check_limits():
 var m=arena(0)
 var a=m.u[2]
 var enemy=m.u[4]
 for action in [Cmd.FROST,Cmd.PURIFY,Cmd.SHATTER]:
  for role in 4: check(Cmd.allowed(role,action)==(role==2),"Wizard authorization %d/%d"%[role,action])
  m.command(2,action,a.p)
  finish(m)
 check(a.mana==100 and a.cd==[0.,0.,0.,0.],"Empty alternate casts cost nothing")
 enemy.p=Vector2.RIGHT
 a.blind=1.
 m.command(2,Cmd.FROST,a.p)
 a.blind=0.
 a.mana=19
 m.command(2,Cmd.FROST,a.p)
 check(enemy.hp==enemy.cap and a.mana==19,"Blindness and mana gate Frost")
 a.mana=100
 m.command(2,1,enemy.p)
 m.command(2,Cmd.FROST,a.p)
 check(a.spell.action==1 and enemy.hp==enemy.cap,"Regular spell locks alternate")
 finish(m)
 m.u[0].p=Vector2.LEFT
 m.u[0].blind=1.
 Z.bot_response(m,a,enemy,1.)
 finish(m)
 check(m.u[0].blind==0 and a.cd[2]>0,"Bot cleanses a blinded teammate")

 m=arena(0)
 a=m.u[2]
 a.hp=500
 enemy=m.u[4]
 enemy.p=Vector2.RIGHT*5
 Z.bot_response(m,a,enemy,5-enemy.r)
 finish(m)
 check(enemy.get("slow_until",0)>m.clock,"Wounded bot slows approaching melee enemies")
 var wall=m.spawn("wall",1,enemy.p)
 wall.summoner=6
 Z.bot_response(m,a,wall,5-wall.r)
 finish(m)
 check(wall.hp==0,"Bot breaks summoned walls")

func check_vanguard():
 var m=arena(0)
 var leader=m.u[0]
 var enemy=m.u[4]
 enemy.p=Vector2.RIGHT*4
 leader.p=Vector2.UP
 m.command(2,Cmd.FROST,Vector2.ZERO)
 finish(m)
 check(is_equal_approx(enemy.hp,enemy.cap-45),"Defensive aura does not amplify Frost pulse")
 m.u[2].cd[1]=0
 var hp=enemy.hp
 m.command(2,Cmd.SECONDARY,enemy.p)
 leader.p=Vector2.LEFT*10
 finish(m)
 check(is_equal_approx(enemy.hp,hp-Z.DAMAGE[0]),"Moving the Vanguard does not change spell damage")

func check_channel():
 var m=arena(0)
 var a=m.u[2]
 var b=m.u[4]
 b.p=Vector2.RIGHT*3
 m.command(2,Cmd.MOVE,Vector2.LEFT*6)
 m.command(2,1,b.p)
 for i in 5: m.tick(.05)
 check(a.p==Vector2.ZERO and b.hp==b.cap and a.spell,"Casting holds position and suspends basic attacks")
 m.command(2,Cmd.CANCEL_CAST,a.p)
 check(not a.spell and m.strikes.is_empty() and a.mana==100 and a.cd[1]==0,"Cancel clears the pending strike without cost")
 m.command(2,1,b.p)
 m.burst(b,a.p,4,0,false,true)
 check(not a.spell and m.strikes.is_empty(),"Blind interrupts a spell")
 a.blind=0.
 m.command(2,1,b.p)
 m.hurt(b,a,a.cap*2.)
 check(not a.spell and m.strikes.is_empty(),"Death removes the telegraph and impact")
 m=arena(3)
 a=m.u[2]
 var tree=m.spawn("tree",2,Vector2.RIGHT*7)
 var spare=m.spawn("tree",2,Vector2.RIGHT*9)
 m.command(2,2,tree.p)
 check(tree.hp>0 and not m.has(0,"treant"),"Tree survives until release")
 tree.hp=0
 finish(m)
 check(spare.hp>0 and a.mana==100 and not m.has(0,"treant"),"Lost target cannot consume another tree")
 m.command(2,3,Vector2.RIGHT*12)
 check(not m.has(0,"wall"),"Wall is not solid during casting")
 m.Bots.handoff(m,2,false)
 check(not a.spell,"Control transfer clears the pending cast")

func check_click_orders():
 var m=arena(0)
 var a=m.u[2]
 var enemy=m.u[4]
 enemy.p=Vector2(17,0)
 enemy.goal=enemy.p
 m.command(2,Cmd.MOVE,enemy.p)
 check(a.target==enemy.id,"Clicking a visible enemy locks the Wizard target")
 for i in 12: m.tick(.05)
 check(a.p.x>0. and a.p.x<3. and enemy.hp<enemy.cap,"Wizard approaches and attacks at spell range")
 m.command(2,Cmd.MOVE,Vector2(-4,0))
 check(a.target==-1 and a.goal==Vector2(-4,0),"Ground order clears the Wizard lock")

func _initialize():
 check_click_orders()
 check_channel()
 check_vanguard()
 check_limits()
 for race in 4:
  if race in [2,3]: check_kit(race)
  check_shift(race)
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
 m.u[4].p=Vector2(6,0)
 m.tick(.05)
 check(is_equal_approx(a.mana,23.2) and a.refund_until>0,"Automatic basic hit restores mana")
 m=arena(2)
 a=m.u[2]
 var q=Vector2(12,0)
 m.spawn("tree",2,q)
 var plan=Z.layout(m,a,q,true)
 m.command(2,3,q)
 finish(m)
 check(not plan[2].free and m.u[m.serial-1].p==plan[4].p and m.u[m.serial-4].p==plan[0].p,"Partial wall skips occupied sections")
 a.cd[3]=0
 m.command(2,3,q)
 check(a.mana==80 and a.cd[3]==0,"Fully blocked wall is free")
 m=arena(3)
 a=m.u[2]
 a.hp=100
 for i in 5: m.spawn("guard",2,q+Vector2.UP*i*.5)
 m.command(2,1,q)
 finish(m)
 check(a.hp==145,"Tempest healing capped against groups")
 quit(1 if failures else 0)
