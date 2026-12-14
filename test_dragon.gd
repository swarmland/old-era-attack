extends SceneTree
const Match=preload("res://match.gd")
const D=preload("res://dragon.gd")
var failures=0

func check(ok,what):
 if ok: print("PASS ",what)
 else:
  failures+=1
  push_error(what)

func _initialize():
 var m=Match.new()
 var r=m.raid
 check(r.opens==2190. and D.WARNING==30.,"First raid opens at 36:30 with a half-minute warning")
 m.clock=r.opens-D.WARNING-.05
 D.update(m)
 check(not r.warning and not D.awake(m),"No early warning or raid")
 m.clock=r.opens-D.WARNING
 D.update(m)
 check(r.warning and not D.awake(m),"Both teams get advance warning at 36:00")
 var notices=m.feed.duplicate(true)
 m.clock=r.opens-.05
 D.update(m)
 check(not D.awake(m) and m.feed==notices and notices.front()[1]==2,"Single public warning before the first spawn")
 m.clock=D.WAKE
 D.update(m)
 var boss=m.u[r.id]
 var hero=m.u[0]
 var shooter=m.u[1]
 check(D.awake(m) and boss.p==D.DEN and not r.fight,"Dragon waits in the north basin")
 m.hurt(hero,boss,500.)
 check(boss.hp==boss.cap and not r.fight,"Distant damage cannot start the raid")
 hero.p=D.DEN+Vector2.DOWN*7.
 m.hurt(hero,boss,100.)
 check(r.brood.size()==2 and boss.hp==boss.cap-76.,"Two hatchlings absorb 24 percent")
 var w=m.u[r.brood[0]]
 var dir=D.DEN.direction_to(w.p)
 shooter.p=w.p+dir*4.
 shooter.aim=Vector3(-dir.x,-.25,-dir.y).normalized()
 m.shoot(shooter)
 check(w.hp==w.cap,"Low aim misses a flying hatchling")
 shooter.aim=Vector3(-dir.x*4.,D.height(w,m.clock)-1.62,-dir.y*4.).normalized()
 m.shoot(shooter)
 check(w.hp<w.cap,"Shooter can hit the moving target at flight height")
 m.hurt(shooter,w,200.)
 check(r.brood.size()==1 and shooter.kills==0,"Clearing a hatchling removes one shield stack")
 shooter.p=Vector2.ZERO
 m.clock=r.cast
 D.tick(m,boss,.05)
 check(m.strikes.size()==4 and hero.hp==hero.cap,"Breath telegraphs before dealing damage")
 hero.p=D.DEN+Vector2.LEFT*7.
 m.clock+=2.
 m.resolve_strikes()
 check(hero.hp==hero.cap,"Sidestepping avoids the rolling breath")
 m.hurt(hero,boss,3400.)
 m.clock=r.cast
 hero.p=D.DEN+Vector2.LEFT*4.
 D.tick(m,boss,.05)
 check(r.angry and r.brood.size()==4 and m.strikes.size()==1,"Enrage fills the brood and warns of a quake")
 m.clock+=1.51
 m.resolve_strikes()
 check(hero.hp==hero.cap-656.,"Quake damages nearby heroes")
 hero.p=Vector2.ZERO
 m.clock=r.reset
 D.update(m)
 check(not r.fight and boss.hp==boss.cap and r.brood.is_empty() and r.owner==-1,"Abandoned raid resets without loot")
 hero.p=D.DEN+Vector2.RIGHT*6.
 var rival=m.u[4]
 rival.p=D.DEN+Vector2.LEFT*6.
 var old=m.banks.duplicate(true)
 m.hurt(hero,boss,7000.)
 D.warn(m,boss,D.DEN,6.,80.,1.)
 m.hurt(rival,boss,200.)
 m.hurt(hero,boss,9999.)
 check(r.owner==1 and m.banks[0]==old[0] and not D.awake(m),"Contested last hit awards only the winning team")
 for i in 4: check(m.banks[1][i]-old[1][i]==D.LOOT[i],"Single payout of "+m.Vale.RESOURCES[i])
 check(m.strikes.is_empty() and r.brood.is_empty(),"Victory clears hazards")
 var remote=bytes_to_var(var_to_bytes(r))
 check(remote.owner==1 and remote.until==m.clock+300.,"Five minute buff survives snapshot serialization")
 m.clock=r.until-.01
 var soldier=m.spawn("soldier",1,Vector2.ZERO)
 for unit in [rival,soldier]:
  var hp=unit.hp
  m.hurt(hero,unit,50.)
  check(unit.hp==hp-40.,"Scale protects "+unit.k)
 check(D.protected_unit(m,m.u[7]) and not D.protected_unit(m,hero) and not D.protected_unit(m,m.spawn("tower",1,Vector2.ZERO)),"King protected, opponents and buildings excluded")
 for kind in ["siege","palace","wall"]:
  check(not D.protected_unit(m,{k=kind,t=1}),"Scale leaves "+kind+" vulnerable to counterplay")
 m.clock=r.until
 m.hurt(hero,soldier,50.)
 check(soldier.hp==soldier.cap-90.,"Full damage returns at exactly five minutes")
 D.update(m)
 check(not D.awake(m),"Den remains empty after Scale expires")
 m.clock=r.opens-D.WARNING
 D.update(m)
 check(r.warning and not D.awake(m),"Returning dragon warns again before spawning")
 m.clock=r.opens
 D.update(m)
 check(D.awake(m) and r.id!=boss.id and not r.fight,"Fresh dragon after seven minutes")
 quit(failures)
