extends SceneTree

const Match=preload("res://.tmp/reuse/original/match.gd")
const G=preload("res://.tmp/reuse/original/guardians.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func camp(m,kind):
 for site in m.u.values():
  if site.get("rich",false) and site.k==m.SITES[kind]:
   return m.u[site.guards[0]]

func approach(m,g):
 var a=m.u[0]
 a.p=g.p+Vector2.RIGHT*1.8
 G.tick(m,g,.05,3.)
 return a

func encounter(kind):
 var m=Match.new()
 var g=camp(m,kind)
 var a=approach(m,g)
 var label=G.NAMES[kind]+"  "
 check(m.strikes.size()==1 and a.hp==a.cap,label+"warns before damage")
 var snap=bytes_to_var(var_to_bytes([m.u,m.strikes]))
 check(snap[0][g.id].casting==snap[1][0].ends,label+"snapshot includes cast time")
 m.clock=g.casting-.1
 m.resolve_strikes()
 check(a.hp==a.cap,label+"no early hit")
 m.clock=g.casting
 m.resolve_strikes()
 check(a.hp==a.cap-G.DAMAGE[kind] and m.strikes.is_empty(),label+"resolves once")
 check((a.get("slow_until",0.)>m.clock)==(kind==1),label+"only brambles slow")
 m.clock=g.special
 g.wait=0.
 G.tick(m,g,.05,3.)
 a.p=a.home
 m.clock=g.casting
 m.resolve_strikes()
 check(a.hp==a.cap-G.DAMAGE[kind],label+"moving out dodges the hit")
 G.tick(m,g,.05,3.)
 check(g.target==-1,label+"abandons distant targets")

func _initialize():
 for i in 4: encounter(i)
 var m=Match.new()
 var g=camp(m,2)
 var a=approach(m,g)
 m.windup(a,g.p,1.,500.,.1)
 m.clock=.15
 m.resolve_strikes()
 check(g.hp==0 and m.strikes.is_empty(),"Lethal spell interrupts a pending slam")
 check(m.Vale.guarded(m,m.u[g.camp]),"Surviving sentinels keep the mine locked")
 m.tick(.05)
 check(not m.u.has(g.id),"Fallen leader removed without dangling strikes")
 g=camp(m,3)
 approach(m,g)
 g.blind=2.
 m.tick(.05)
 check(g.casting==0 and m.strikes.is_empty(),"Blind interrupts casting")
 g=camp(m,0)
 a.p=a.home
 m.hurt(a,g,40.)
 check(g.hp==g.cap-20,"Distant damage reduced outside territory")
 G.tick(m,g,.05,3.)
 check(g.hp==g.cap-20,"Recently damaged guardians cannot recover")
 m.clock+=6
 G.tick(m,g,.05,3.)
 check(g.hp>g.cap-20,"Idle guardians recover")
 g=camp(m,1)
 var tree=m.u[g.camp]
 var wizard=m.u[2]
 wizard.p=tree.p+Vector2.LEFT*5
 check(m.Wizard.summon_site(m,wizard,tree.p).is_empty(),"Guarded grove resists awakening")
 for id in tree.guards: m.hurt(wizard,m.u[id],1000.)
 check(m.Wizard.summon_site(m,wizard,tree.p)==tree,"Cleared grove can be awakened")
 check(m.notices[3][0].contains("Rich Wood"),"King hears when camp is clear")
 quit(1 if failures else 0)
