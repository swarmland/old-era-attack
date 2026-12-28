extends SceneTree
const Match=preload("res://match.gd")
const A=preload("res://arcana.gd")
const View=preload("res://team_view.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func arena():
 var m=Match.new()
 for id in m.u.keys():
  if id>=8: m.u.erase(id)
  else:
   m.humans[id]=true
   if m.u[id].has("ranks"): m.u[id].ranks=[1,1,1,1]
   m.u[id].p=Vector2(-42+id*3,22)
 m.u[2].p=Vector2.ZERO
 for b in m.u.values(): b.goal=b.p
 m.Wizard.claim(m.u[2],0)
 m.Wizard.claim(m.u[6],0)
 return m

func drain():
 var m=arena()
 var a=m.u[2]
 var ally=m.u[1]
 var enemy=m.u[5]
 var q=Vector2.RIGHT*12
 ally.p=q
 enemy.p=q+Vector2.UP*5
 m.command(2,0,q)
 m.clock=.49
 m.resolve_strikes()
 check(a.mana==100 and a.spell and ally.hp==ally.cap,"Startup before first drain")
 m.clock=.5
 m.resolve_strikes()
 check(a.mana==80 and a.cd[0]==26 and ally.hp==ally.cap-16 and enemy.hp==enemy.cap,"Inner drain damages allies and spends once")
 m.clock=5.
 m.resolve_strikes()
 check(ally.hp==ally.cap-160 and enemy.hp==enemy.cap-16 and a.spell.charge==176,"Growth catches enemies and tracks losses")
 a.hp-=500.
 m.command(2,0,a.p)
 check(not a.spell and is_equal_approx(a.hp,a.cap-324.) and is_equal_approx(a.mana,97.6),"Recast delivers life and mana elsewhere")
 check(not A.orb_ready(a,m.clock) and ally.hp==ally.cap-160,"Single-use orb respects range")
 a.cd[0]=0
 m.command(2,0,q)
 m.clock+=20.
 m.resolve_strikes()
 check(not a.spell and a.orb==600 and a.orb_end==37.,"20-second channel caps at 600")
 m.clock+=12.
 m.resolve_strikes()
 check(not a.has("orb"),"Stored orb expires")
 a.cd[0]=0
 ally.hp=1
 enemy.p=Vector2.UP*20
 m.command(2,0,q)
 m.clock+=.5
 m.resolve_strikes()
 check(ally.hp==0 and ally.deaths==1 and a.kills==0 and a.gold==80 and a.xp==0,"Friendly fire counts death without kill rewards")
 check(a.spell.charge==1,"No overkill charge")
 m.command(2,m.Cmd.CANCEL_CAST,a.p)
 check(a.orb==1 and not a.spell,"Cancel banks earned charge")
 m.hurt(enemy,a,99999.)
 check(not a.has("orb"),"Death clears the orb")

func defense():
 var m=arena()
 var a=m.u[2]
 var b=m.u[6]
 var foe=m.u[5]
 b.p=Vector2.RIGHT*6
 foe.p=b.p+Vector2.RIGHT*3
 m.command(2,1,b.p)
 m.clock=.64
 m.resolve_strikes()
 check(b.hp==b.cap and m.strikes.size()==1,"Fireball telegraph")
 m.clock=.65
 m.resolve_strikes()
 check(b.hp==b.cap-110 and foe.hp==foe.cap-110 and a.mana==80,"Fireball damages all enemies in radius")
 check(m.effects.any(func(e): return e[2]==Color.ORANGE and e[0]==b.p and e[1]==b.p),"Human fireball emits the fire impact at the resolved point")
 m.command(2,2,b.p)
 m.clock=a.spell.ends
 m.resolve_strikes()
 check(a.arcane_end==m.clock+30. and a.mana==60 and not m.has(0,"treant"),"Shield lasts 30 seconds")
 m.hurt(b,a,100)
 check(a.hp==a.cap-60 and b.hp==b.cap-150,"Shield absorbs and returns 40 percent")
 b.arcane_end=a.arcane_end
 m.hurt(b,a,100)
 check(a.hp==a.cap-120 and b.hp==b.cap-174,"Double shield cannot recurse")
 m.clock=a.arcane_end
 m.hurt(b,a,100)
 check(a.hp==a.cap-220 and b.hp==b.cap-174,"No protection at deadline")

func mountain():
 var m=arena()
 var a=m.u[2]
 var p=Vector2.RIGHT*9
 var ally=m.u[1]
 var enemy=m.u[5]
 ally.p=p
 enemy.p=p+Vector2.UP*6
 var siege=m.spawn("siege",1,p)
 m.command(2,3,p)
 m.clock=a.spell.ends
 m.resolve_strikes()
 check(A.elevation(m.crowns,p)==5.5 and A.elevation(m.crowns,p+Vector2.RIGHT*11)==0,"Peak has a summit and a walkable edge")
 check(View.new().build(m,1,[]).crowns[0].summit.p==p,"Visible terrain replicated")
 check(not A.valid_peak(m,p),"No overlapping peaks")
 check(A.ground_hit(m.crowns,Vector3(0,1,0),Vector3.RIGHT,18.)<9.,"Peak interrupts a low trajectory")
 check(A.ground_hit(m.crowns,Vector3(0,8,0),Vector3.RIGHT,18.)==18.,"Travel over the summit is clear")
 var hp=siege.hp
 m.command(2,3,Vector2.ZERO)
 check(not m.crowns[0].has("summit") and a.cd[3]==65 and a.mana==80,"Recast collapses during cooldown without another charge")
 check(ally.hp==ally.cap-330 and enemy.hp<enemy.cap and enemy.hp>enemy.cap-330,"Fall damages both teams by height")
 check(siege.hp==hp,"Ground-level siege takes no fall damage")
 a.cd[3]=0
 m.command(2,3,p)
 m.clock=a.spell.ends
 m.resolve_strikes()
 m.clock+=30.
 m.resolve_strikes()
 check(ally.hp==ally.cap-660 and not m.crowns[0].has("summit"),"Expiry triggers the same fall")
 m.resolve_strikes()
 check(ally.hp==ally.cap-660,"Fall applied once")

func traversal():
 var travel=[]
 for raised in [false,true]:
  var m=arena()
  var start=Vector2(0,0)
  m.u[2].p=Vector2.UP*8
  var cart=m.spawn("siege",0,start)
  if raised: m.crowns[0].summit={p=start,ends=30.}
  m.give_order(0,0,Vector2.RIGHT*15,false)
  m.tick_unit(cart,.1)
  travel.append(cart.p.distance_to(start))
 check(travel[0]>0 and is_equal_approx(travel[1],travel[0]*.4),"Siege makes progress at 40 percent speed")

func _initialize():
 traversal()
 drain()
 defense()
 mountain()
 quit(failures)
