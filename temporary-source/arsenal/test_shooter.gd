extends SceneTree
const Match=preload("res://match.gd")
const Shooter=preload("res://shooter.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func arena(race):
 var m=Match.new()
 Shooter.claim(m.u[1],race)
 for b in m.u.values(): b.p=Vector2(-40,20)
 m.u[1].p=Vector2.ZERO
 m.u[4].p=Vector2(10,0)
 m.u[4].hp=500.
 return m

func volley(m,n=3):
 for i in n: m.shoot(m.u[1])

func _initialize():
 var m=arena(0)
 var a=m.u[1]
 var b=m.u[4]
 m.claim_crown(0,2)
 check(a.lineage==0 and m.crowns[0].race==2,"King can join with a different race")
 check(not Shooter.claim(a,1) and a.lineage==0,"Replacement inherits the Shooter")
 check(not Shooter.claim(m.u[5],-1) and not Shooter.claim(m.u[0],2),"Invalid choices rejected")
 volley(m,2)
 check(a.charge==2 and not b.has("mark_end"),"Two hits prime Sunmark")
 m.clock=4.1
 Shooter.tick(m,a)
 check(a.charge==0,"Charge expires")
 volley(m)
 check(b.mark_end==m.clock+4 and a.charge==0,"Three hits mark the enemy")
 var hp=b.hp
 m.hurt(m.u[0],b,10)
 check(b.hp==hp-11.2,"Ally benefits from mark")
 m.hurt(m.spawn("guard",2,Vector2.UP),b,10)
 check(is_equal_approx(b.hp,hp-91.2),"Neutral pressure gets no Sunmark bonus")
 m.clock+=4.
 m.hurt(a,b,10)
 check(is_equal_approx(b.hp,hp-101.2),"Mark expires")
 m.u[0].p=Vector2.UP
 m.command(1,3,a.p)
 check(a.boost==4 and m.u[0].boost==4 and b.boost==0 and m.u[2].boost==0,"Rally only hastens nearby allies")
 m.command(1,8,a.p)
 check(a.items.is_empty() and a.cap==3550,"Prism requires funds")
 var before_prism=a.hp
 a.gold=200
 for i in 2: m.command(1,8,a.p)
 check(a.cap==3650 and a.hp==before_prism+100,"Prism grants gear health exactly once")
 check(a.items==["Prism"] and a.gold==100,"Prism is unique and costs 100")
 volley(m,2)
 check(b.mark_end>m.clock,"Prism charges in two hits")
 b.hp=1
 volley(m,1)
 check(a.gold>100 and a.level==1 and a.xp==0,"Kill grants gold without XP")
 m.hurt(m.u[5],a,a.cap)
 check(a.charge==0 and a.hp==0,"Death clears charge")

 m=arena(1)
 a=m.u[1]
 a.hp-=30
 volley(m)
 check(a.hp==a.cap-5 and a.boost>0,"Renewal restores health and speed")
 check(a.renew_at==0,"Renewal saves team heal when no ally is hurt")
 m.u[0].p=Vector2.UP*15
 m.u[0].hp=120
 m.u[2].p=Vector2.DOWN*4
 m.u[2].hp=150
 m.u[3].p=Vector2.DOWN*15.1
 m.u[3].hp=1
 volley(m)
 check(m.u[0].hp==155 and m.u[2].hp==150 and m.u[3].hp==1,"Renewal picks lowest health fraction within 15 m")
 check(m.support[0].has(1),"Renewal earns support credit")
 m.clock=2.99
 a.hp-=30
 volley(m)
 check(a.hp==a.cap-5 and m.u[0].hp==155,"Only ally healing has a cooldown")
 m.clock=3.
 m.u[0].hp=0
 volley(m)
 check(m.u[0].hp==0 and m.u[2].hp==185,"Renewal recharges and skips fallen heroes")
 m.command(1,3,Vector2.RIGHT)
 check(a.p==Vector2(7,0) and a.cd[3]==8,"Slipstep follows aim")
 m.command(1,3,Vector2.RIGHT)
 check(a.p==Vector2(7,0),"Cooldown prevents second dash")
 a.cd[3]=0
 a.move=Vector2.UP
 var tree=m.spawn("tree",-1,a.p+Vector2.UP*4)
 m.command(1,3,Vector2.RIGHT)
 check(a.p.y<0 and a.p.y>tree.p.y and a.p.distance_to(tree.p)>=tree.r+a.r,"Movement overrides aim and trees stop the dash")
 a.cd[3]=0
 a.p=Vector2(0,-m.Vale.LIMIT.y)
 m.command(1,3,a.p)
 check(a.p.y==-m.Vale.LIMIT.y and a.cd[3]==0,"Blocked dash keeps cooldown ready")

 m=arena(2)
 a=m.u[1]
 var wall=m.spawn("wall",1,Vector2(5,0))
 volley(m,1)
 check(a.charge==0,"Structures do not build charge")
 wall.hp=0
 volley(m,6)
 check(a.barrier==30,"Stoneguard refreshes without stacking")
 m.hurt(m.u[4],a,35)
 check(a.barrier==0 and a.hp==a.cap-5,"Excess damage reaches health")
 m.u[0].p=Vector2.UP
 m.u[5].p=Vector2.DOWN
 m.command(1,3,a.p)
 check(a.shield>0 and m.u[0].shield>0 and m.u[5].shield==0 and m.u[2].shield==0,"Haven protects allies inside only")
 a.p=Vector2(8,0)
 a.shield=0
 Shooter.tick(m,a)
 check(a.shield==0,"Haven stays at cast position")
 m.clock=5.1
 m.u[0].shield=0
 Shooter.tick(m,a)
 check(m.u[0].shield==0,"Haven expires")
 quit(1 if failures else 0)
