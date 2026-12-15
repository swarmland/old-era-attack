extends SceneTree
const Match=preload("res://match.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func _initialize():
 for t in 2:
  var m=Match.new()
  var hero=m.u[4*t]
  for i in 3:
   m.clock=m.shrine.opens
   hero.p=m.shrine.p
   for tick in 81: m.update_shrine(.05)
   m.clock=m.shrine.closes
   m.update_shrine(.05)
  check(m.shrine.p==Vector2(75*(1-2*t),0) and m.open_space(m.shrine.p,4.5),"Three wins move the shrine to open ground toward rival %d"%(1-t))
  m.clock=m.shrine.closes
  m.update_shrine(.05)
  check(m.shrine.p==Vector2(0,-15),"Central ford returns after side shrine")
 var m=Match.new()
 var a=m.u[1]
 m.humans[1]=true
 m.Rescue.revive(m,a)
 a.move=Vector2.RIGHT
 var before=a.p
 m.tick_unit(a,.05)
 check(a.p.distance_to(before)>.45,"Revival speeds the journey from home")
 m.hurt(m.u[4],a,5)
 check(not a.has("return_until"),"Taking damage cancels travel speed")
 m.Rescue.revive(m,a)
 m.clock+=31
 m.tick_unit(a,.05)
 check(not a.has("return_until"),"Travel speed expires")
 m.Rescue.revive(m,a)
 a.p=Vector2.ZERO
 m.tick_unit(a,.05)
 check(not a.has("return_until"),"Travel speed ends before reaching the far side")
 m.Rescue.revive(m,a)
 m.shoot(a)
 check(not a.has("return_until"),"Firing cancels travel speed")
 var free=m.spawn("villager",0,Vector2(-80,10))
 var busy=m.spawn("villager",0,Vector2(-48,14))
 busy.manual=true
 busy.job=m.Vale.closest(m,Vector2(-35,-15)).id
 m.command(3,m.Cmd.GATHER_ONE,Vector2(-48,14))
 check(free.job==m.Vale.closest(m,Vector2(-48,14)).id and busy.job!=free.job,"A second gather command preserves the first manual route")
 tonics()
 agent_input()
 quit(failures)

func tonics():
 for role in 3:
  var m=Match.new()
  var a=m.u[role]
  a.gold=1000
  var item=m.Cmd.EMBER_TONIC+role
  m.command(role,item,a.p)
  check(a.gold==1000 and not a.has("tonic"),"No tonic before four items")
  for i in 4: m.command(role,m.Cmd.HELMET+i if role==m.Roster.SHOOTER else m.Cmd.POWER,a.p)
  var bank=a.gold
  m.command(role,item,a.p)
  check(a.gold==bank,"Brief shop transition protects against double clicks")
  m.clock=2.
  m.command(role,item,a.p)
  m.command(role,m.Cmd.GALE_TONIC,a.p)
  check(a.gold==bank-m.Tonics.PRICE and a.items.size()==4 and m.Tonics.active(a,m.clock)==role,"One timed choice and one charge per cooldown")
  var enemy=m.u[4]
  if role==0:
   var hp=enemy.hp
   m.hurt(a,enemy,100)
   check(is_equal_approx(hp-enemy.hp,110.),"Ember boosts damage to units")
   check(m.Tonics.damage(m,a,m.u[m.crowns[1].fort.keep])==1.,"No bonus against palace")
  if role==1:
   a.p+=Vector2.RIGHT*20 # Outside Shield Wall
   var hp=a.hp
   m.hurt(enemy,a,100)
   check(is_equal_approx(hp-a.hp,88.),"Oak reduces incoming damage")
  if role==2:
   a.p=Vector2(-120,86)
   m.humans[role]=true
   a.goal=a.p+Vector2.RIGHT*10
   var before=a.p
   m.tick_unit(a,.05)
   check(a.p.distance_to(before)>.316,"Gale improves movement")
  m.clock+=m.Tonics.DURATION
  m.command(role,item,a.p)
  check(m.Tonics.active(a,m.clock)==-1 and a.gold==bank-m.Tonics.PRICE,"Effect expires before cooldown")
  m.clock=a.tonic_ready
  a.gold=0
  m.command(role,item,a.p)
  check(m.Tonics.active(a,m.clock)==-1 and a.gold==0,"Server rejects overspending")
  a.gold=m.Tonics.PRICE
  m.command(role,item,a.p)
  check(m.Tonics.active(a,m.clock)==role and a.gold==0,"Cooldown ends cleanly")
 check(not Match.Cmd.allowed(3,Match.Cmd.OAK_TONIC),"King retains the RTS command set")

func agent_input():
 var pilot=preload("res://playtest/controller.gd").new()
 var m=Match.new()
 var hero={route=["plain"],leash=12,focus="closest",recall=.25,raid=true,push=true,defend=true,items=[6],skills=[],talent=8,weapon=1,reason="Mainland"}
 var king={sites=["plain"],workers=10,farms=2,build=["armory"],train=["archer"],orders=["plain","mid","gate"],reinforce=true,reason="Escort"}
 var batch=[hero,hero,hero,king]
 check(pilot.valid(JSON.parse_string(JSON.stringify(batch))),"Live JSON orders pass validation")
 var bad=batch.duplicate(true)
 bad[0].skills=[30]
 check(not pilot.valid(bad),"Player input cannot inject an army order through a skill")
 pilot.accept(batch)
 for id in 4: m.Bots.handoff(m,id,true)
 for tick in 380:
  pilot.update(m,tick)
  m.tick(.05)
  m.effects.clear()
 check(m.u[1].p.x>-310 and m.u[1].p.y<215,"Shooter crosses the initial mainland waypoint without oscillating")
 var shooter=m.u[1]
 check(shooter.weapon==m.Gear.PISTOL and shooter.gold==80,"Agent saves for the requested weapon while using the pistol")
 shooter.gold=m.Gear.PRICE[1]
 pilot.update(m,380)
 check(shooter.weapon==1 and shooter.gold==0,"Agent equips its requested weapon once affordable")
 check(m.humans.size()==4 and pilot.counters.min()>0,"All allied roles occupy player slots and receive orders")
