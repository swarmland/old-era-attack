extends SceneTree
const Harness=preload("res://balance.gd")
const Match = preload("res://match.gd")
var failures = 0

func check(value,description):
 if value: print("PASS ",description)
 else:
  failures+=1
  push_error(description)

func mechanics():
 var m=Match.new()
 m.clock=m.shrine.opens
 m.u[0].p=m.shrine.p
 for j in 40: m.update_shrine(.05)
 var held=m.shrine.progress
 m.u[4].p=m.shrine.p
 for j in 60: m.update_shrine(.05)
 check(m.shrine.contested and is_equal_approx(held,m.shrine.progress),"Contested shrine pauses capture")
 m.u[4].p=m.u[4].home
 for j in 100: m.update_shrine(.05)
 check(m.shrine.owner==0 and m.u[0].gold==100 and m.banks[0]==[190,100,85,70],"Shrine grants team rewards once")
 check(m.u[3].captures==1 and m.u[7].captures==0,"Roster credits a shrine once to its kingdom")
 check(m.u[m.serial-1].k=="treant" and m.u[m.serial-2].life==40,"Shrine sends two timed treants")
 m.clock=m.shrine.closes
 m.update_shrine(.05)
 check(m.shrine.p.y>0 and not m.shrine_open() and m.shrine.progress==0,"Shrine rotates and resets")
 m=Match.new()
 var hero=m.u[0]
 hero.p=Vector2(-14,0)
 hero.hp=90
 m.command(0,11,hero.p)
 m.hurt(m.u[5],hero,1)
 check(hero.recall==0 and hero.return_cd==0,"Damage breaks recall")
 m.command(0,11,hero.p)
 m.command(0,10,Vector2.ZERO)
 check(hero.recall==0,"Move order breaks recall")
 m.command(0,11,hero.p)
 for j in 60: m.channel(hero,.05)
 check(hero.p==hero.home and hero.hp>180 and hero.return_cd>0,"Recall restores health at home")
 m.command(0,11,hero.p)
 check(hero.recall==0,"Recall cooldown enforced")
 m=Match.new()
 m.u[1].p=Vector2(-30,0)
 m.u[2].p=Vector2(-30,3)
 var victim=m.u[4]
 victim.p=Vector2(-18,0)
 m.command(1,m.Cmd.BUY_GUN+2,victim.p)
 m.command(1,0,victim.p)
 check(m.strikes.size()==1 and victim.hp==victim.cap,"Area damage starts with a warning")
 victim.p=Vector2(-18,9)
 m.clock=1.
 m.resolve_strikes()
 check(victim.hp==victim.cap and m.strikes.is_empty(),"Leaving warning avoids damage")
 m.command(2,m.Cmd.TRAIN_SKILL+1,victim.p)
 m.command(2,1,victim.p)
 m.clock=2.
 m.resolve_strikes()
 check(victim.hp==victim.cap-110,"Fireball hits once after windup")
 m=Match.new()
 m.u[0].hp-=50
 m.u[2].lineage=3
 m.command(2,m.Cmd.TRAIN_SKILL,m.u[0].p)
 m.command(2,0,m.u[0].p)
 m.clock=m.u[2].spell.ends
 m.resolve_strikes()
 m.hurt(m.u[0],m.u[4],50)
 m.hurt(m.u[1],m.u[4],m.u[4].cap)
 check(m.u[2].gold==100 and m.u[0].gold==100 and m.u[1].gold==125,"Healing and damage assists pay separately from kills")
 check(m.u[1].kills==1 and m.u[4].deaths==1 and m.u[1].assists==0,"Roster counts one hero kill and death")
 check(m.u[0].assists==1 and m.u[2].assists==1,"Roster credits damage and support once each")
 check(m.u[0].xp==25 and m.u[2].xp==25 and m.u[1].xp==0,"Shooter gets gold only")
 m.hurt(m.u[0],m.u[5],50)
 m.clock=7.
 m.hurt(m.u[1],m.u[5],m.u[5].cap)
 check(m.u[0].gold==100 and m.u[0].assists==1,"Assist window expires")
 m.hurt(m.spawn("soldier",1,Vector2.ZERO),m.u[0],m.u[0].cap)
 check(m.u[0].deaths==1 and m.u[4].kills==0,"Army kills count as deaths without inventing a hero kill")
 m=Match.new()
 var site=Vector2(-35,-15)
 m.command(3,12,site)
 var assigned=0
 for b in m.u.values():
  if b.k=="villager" and b.job>=0 and m.u[b.job].p==site: assigned+=1
 check(assigned==1,"Assign one villager")
 m.u[3].cd[0]=0
 m.command(3,m.Cmd.GATHER,site)
 assigned=0
 for b in m.u.values():
  if b.k=="villager" and b.job>=0 and m.u[b.job].p==site: assigned+=1
 check(assigned==2,"Gather all still works")
 m.u[2].lineage=2
 m.u[2].ranks[3]=1
 m.command(2,3,m.u[2].p)
 check(m.u[2].mana==100 and m.u[2].cd[3]==0,"Invalid rampart costs no mana or cooldown")

func complete(m,action,p):
 var serial=m.serial
 if not m.command(3,action,p): return false
 for tick in 600:
  m.navigation.begin_turn()
  for b in m.u.values():
   if b.k=="villager" and b.has("directive"): m.tick_unit(b,.05)
  if m.u[serial].hp<=0: return true
 return false

func _init():
 mechanics()
 var m = Match.new()
 var city = m.Fort.point(0,82,-18)
 m.command(3,21,city)
 check(not m.has(0,"armory") and m.banks[0][0]==140,"Missing armory blocks conversion")
 check(complete(m,26,city),"Armory construction finishes")
 check(m.has(0,"armory") and m.banks[0][1]==35,"Build armory")
 var serial = m.serial
 m.command(3,21,city)
 check(m.serial==serial+1 and m.u[serial].k=="soldier" and m.banks[0][0]==110,"Recruit soldier")
 m.banks[0]=[500,500,500,500]
 check(complete(m,27,m.Fort.point(0,86,14)),"Stable construction finishes")
 m.command(3,24,city)
 check(not m.has(0,"cavalry"),"University gates cavalry")
 check(complete(m,28,m.Fort.point(0,86,-14)),"University construction finishes")
 m.command(3,24,city)
 check(m.has(0,"cavalry"),"University unlocks cavalry")
 m.u[2].lineage=3
 m.u[2].p=Vector2(-36,4)
 m.u[2].ranks=[1,1,1,1]
 m.command(2,2,Vector2(-39,16))
 m.clock=m.u[2].spell.ends
 m.resolve_strikes()
 check(m.has(0,"treant"),"Awaken tree")
 m.command(2,3,Vector2(-25,0))
 m.clock=m.u[2].spell.ends
 m.resolve_strikes()
 check(m.has(0,"wall") and m.u[2].mana==60,"Wizard wall spends mana")
 m.u[2].hp=100
 m.command(2,0,m.u[2].p)
 m.clock=m.u[2].spell.ends
 m.resolve_strikes()
 check(m.u[2].hp==150,"Surge heal")
 m.command(0,m.Cmd.TRAIN_SKILL+1,Vector2.ZERO)
 m.command(0,1,Vector2.ZERO)
 check(m.u[0].cd[1]==14 and m.u[0].mana==100,"Stomp spends no mana")
 m=Match.new()
 m.u[1].p=Vector2(-34,0)
 m.u[1].aim=Vector3.RIGHT
 var victim = m.spawn("guard",2,Vector2(-26,0))
 m.shoot(m.u[1])
 check(victim.hp<95,"Headshot multiplier")
 m.spawn("wall",0,Vector2(-30,0))
 var hp = victim.hp
 m.shoot(m.u[1])
 check(victim.hp==hp,"Wall intercepts shot")
 m.hurt(m.u[0],m.u[7],10000)
 m.tick(.05)
 check(m.winner==-1 and m.u[7].hp==m.u[7].cap,"An early attack cannot kill the King")
 var f=m.crowns[1].fort
 var palace=m.u[f.keep]
 m.hurt(m.u[0],palace,9999)
 check(palace.hp==palace.cap,"Heroes cannot destroy the keep")
 m.crowns[0].fort.ready=true
 var engine=m.spawn("siege",0,m.Fort.point(1,70,0))
 m.hurt(engine,palace,9999)
 check(m.winner==0 and m.u[7].hp>0,"Siege victory with a living King")
 if "full" in OS.get_cmdline_user_args():
  m=Match.new()
  m.navigation=load("res://.tmp/skill/perf.gd").new()
  var nav=m.navigation
  var stamp=Time.get_ticks_msec()
  for j in Harness.MAX_STEPS:
   m.tick(1./Harness.STEPS_PER_SECOND)
   m.effects.clear()
   if j%6000==0: print("Time ", int(m.clock)," units ",m.u.size()," levels ",[m.u[0].level,m.u[2].level,m.u[4].level,m.u[6].level]," gear ",[m.u[1].owned,m.u[5].owned]," forts ",[m.crowns[0].fort.ready,m.crowns[1].fort.ready])
   if j%1200==0:
    print("STAT ",int(m.clock)," wall ",Time.get_ticks_msec()-stamp," nav ",nav.us/1000," searches ",nav.searches," failed ",nav.failed," grids ",nav.grids_built," hits ",nav.hits)
    stamp=Time.get_ticks_msec()
    nav.us=0
    nav.searches=0
    nav.failed=0
    nav.grids_built=0
    nav.hits=0
   if m.winner>=0: break
  check(m.winner>=0,"Bot match finishes in %d seconds"%m.clock)
 quit(failures)
