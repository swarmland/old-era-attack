extends SceneTree
const Match=preload("res://match.gd")
const Bots=preload("res://bots.gd")
var failures=0

func check(ok,message):
 if ok: print("PASS ",message)
 else:
  failures+=1
  push_error(message)

func handoff_control():
 const Loadouts=preload("res://loadouts.gd")
 for taunt in [true,false]:
  var m=Match.new()
  var hero=m.u[0]
  m.u[4].ranks[0]=1
  m.Warrior.control(m,m.u[4],hero,taunt)
  var until=hero.taunt_until if taunt else hero.stun_until
  Loadouts.take_seat(m,0,1)
  var point=hero.p+Vector2.RIGHT
  m.command(0,m.Cmd.MOVE,point)
  check(m.Warrior.locked(m,hero) and hero.goal!=point,"Claiming a Warrior preserves "+("taunt" if taunt else "stun"))
  m.clock=until
  m.command(0,m.Cmd.MOVE,point)
  check(hero.goal==point,"Control returns when the original effect expires")
 var m=Match.new()
 var mage=m.u[2]
 mage.lineage=0
 mage.ranks[0]=1
 m.humans[2]=true
 m.command(2,m.Cmd.PRIMARY,mage.p)
 m.clock=.5
 m.resolve_strikes()
 m.humans.erase(2)
 check(mage.spell.get("charge",0.)>0,"Mid-channel takeover has charge to discard")
 mage.arcane_end=20.
 Loadouts.take_seat(m,2,1)
 check(not mage.spell and not mage.has("orb") and not mage.has("arcane_end"),"Changing schools drops the old Wizard's private spells")

 var other=Match.new()
 var human=other.u[2]
 human.lineage=0
 human.arcane_end=12.
 human.orb=25.
 human.orb_end=7.
 Loadouts.take_seat(other,2,0)
 check(human.arcane_end==12. and human.orb==25.,"A same-school takeover keeps the existing shield and orb")

func _initialize():
 handoff_control()
 var m=Match.new()
 for i in Bots.LINEUPS.size():
  Bots.draft(m,i)
  var valid=true
  for slot in 8:
   var a=m.u[slot]
   var race=m.crowns[a.t].race if a.role==3 else a.lineage
   if race!=int(Bots.LINEUPS[i][a.t][a.role]) or race<0 or race> (3 if a.role in [0,2] else 2): valid=false
  check(valid,"Valid roster %d"%i)
 var warrior=m.u[0]
 check(m.Warrior.claim(warrior,3) and m.claim_crown(1,2),"Initial bot drafting leaves seats open")
 Bots.handoff(m,0,true)
 Bots.draft(m,1)
 check(warrior.lineage==3 and m.crowns[1].race==2,"Draft respects human choices")
 Bots.plan(m,0,true)
 check(m.u[2].task==Bots.Task.SHRINE,"Wizard covers the player's shrine rotation")
 m.u[2].hp=0
 Bots.plan(m,0,true)
 check(m.u[1].task==Bots.Task.SHRINE,"Last combat bot replaces fallen runner")
 warrior.p=m.shrine.p
 Bots.plan(m,0,true)
 check(m.u[1].task==Bots.Task.ADVANCE,"Human covering the shrine frees the runner")
 warrior.p=warrior.home
 m.u[2].hp=m.u[2].cap
 m.command(0,Bots.CALL,Vector2.ZERO)
 check(m.u[1].escort==0 and m.u[2].escort==-1 and m.u[3].escort==-1,"Call activates one AI and keeps King in town")
 m.command(0,Bots.CALL,Vector2.ZERO)
 check(m.u[2].escort==-1 and warrior.call_ready==15.,"Repeated calls cannot stack")
 var d=m.u[1].p.distance_to(warrior.p)
 for i in 20: m.tick(.05)
 check(m.u[1].p.distance_to(warrior.p)<d,"AI physically moves to caller")
 m.clock=10.01
 Bots.plan(m,0,false)
 check(m.u[1].escort==-1,"Timed escort returns to normal tasks")
 warrior.hp=50
 Bots.plan(m,0,false)
 check(m.u[2].escort==0,"Wounded player attracts nearby Wizard")
 check(m.u[2].ranks==[1,0,0,0] and m.u[2].points==0,"Support bot invests its point in healing")
 m.tick(.05)
 check(m.u[2].spell and warrior.hp<75,"AI begins healing without an instant effect")
 for j in 11: m.tick(.05)
 check(warrior.hp>75 and m.u[2].cd[0]>0,"Wizard heals injured player after casting")
 var hp=warrior.hp
 warrior.items.append("Power")
 warrior.fire=true
 warrior.target=4
 Bots.handoff(m,0,false)
 check(m.u[2].escort==-1 and not warrior.fire and warrior.target==-1 and not m.humans.has(0),"Disconnect clears input and releases companion")
 Bots.handoff(m,0,true)
 check(warrior.hp==hp and warrior.items==["Power"] and warrior.lineage==3,"Health, equipment and race survive takeover")
 for id in 8: Bots.handoff(m,id,true)
 m.clock=30.
 var shooter=m.u[1]
 shooter.gold=m.Gear.PRICE[0]
 m.command(1,m.Cmd.BUY_GUN,shooter.p)
 m.Shooter.equip(shooter,0)
 m.Shooter.trigger(m,shooter)
 var ammo=shooter.ammo[0]
 check(shooter.buffer_until>m.clock,"Draw animation buffers a shot")
 Bots.handoff(m,1,false)
 Bots.handoff(m,1,true)
 for i in 5:
  m.clock+=.05
  m.tick_unit(shooter,.05)
 check(shooter.ammo[0]==ammo and shooter.buffer_until<0,"A new player cannot inherit a queued shot")
 m.command(0,Bots.CALL,Vector2.ZERO)
 check(warrior.call_ready==15. and m.humans.size()==8,"Full human lobby spends no cooldown")
 Bots.handoff(m,2,false)
 m.command(0,Bots.CALL,Vector2.ZERO)
 check(m.u[2].escort==0,"Disconnected slot immediately helps as AI")
 Bots.handoff(m,2,true)
 check(m.u[2].escort==-1,"Human takeover cancels AI task")
 m.give_order(0,0,Vector2.ZERO,true)
 Bots.handoff(m,3,false)
 check(m.u[3].goal==m.u[3].home and not m.crowns[0].guard[1],"AI King resumes city command")
 m=Match.new()
 Bots.handoff(m,3,true)
 var point=m.shrine.p
 m.command(3,Bots.RALLY,point)
 var flag=m.rallies[0][3]
 var responder=m.u[flag.helper]
 check(flag.p==point and m.rallies[1].is_empty() and responder.role!=3,"Team rally selects a combat bot")
 m.command(3,Bots.CALL,Vector2.ZERO)
 m.command(3,Bots.RALLY,Vector2.ZERO)
 check(m.rallies[0][3].p==point and responder.escort<0 and m.u[3].call_ready==15.,"Escort and rally share the cooldown")
 Bots.plan(m,0,true)
 check(responder.task==Bots.Task.RALLY and [m.u[0].task,m.u[1].task,m.u[2].task].count(Bots.Task.SHRINE)==0,"A shrine rally covers the normal rotation")
 var distance=responder.p.distance_to(point)
 for j in 60: m.tick(.05)
 check(responder.p.distance_to(point)<distance-3.,"Responder moves toward the flag")
 Bots.handoff(m,responder.id,true)
 check(flag.helper==-1 and responder.task==Bots.Task.ADVANCE,"Player takeover releases the responder")
 check(flag.ends>Bots.RALLY_TIME,"Cross-map travel extends shrine coverage")
 m.clock=flag.ends
 Bots.plan(m,0,false)
 check(m.rallies[0].is_empty(),"Expired flags disappear")
 m=Match.new()
 for id in 8: Bots.handoff(m,id,true)
 m.command(4,Bots.RALLY,m.Vale.LIMIT+Vector2.ONE*50.)
 check(m.rallies[1][4].helper==-1 and m.rallies[1][4].p==m.Vale.LIMIT,"Full human teams keep a bounded rally marker")
 Bots.handoff(m,4,false)
 check(m.rallies[1].is_empty(),"Disconnect removes the caller's flag")
 m.command(4,Bots.RALLY,Vector2.ZERO)
 m.u[5].hp=0
 m.command(5,Bots.RALLY,Vector2.ZERO)
 check(m.rallies[1].is_empty(),"Bots and fallen players cannot request a rally")
 m=Match.new()
 Bots.handoff(m,0,true)
 Bots.handoff(m,3,true)
 m.command(0,Bots.RALLY,Vector2.ZERO)
 m.command(3,Bots.RALLY,Vector2.ZERO)
 var first=m.rallies[0][0].helper
 var second=m.rallies[0][3].helper
 check(first>=0 and second>=0 and first!=second,"Simultaneous calls reserve different teammates")
 m.u[first].hp=0
 Bots.plan(m,0,false)
 check(m.rallies[0][0].helper==-1 and m.u[second].task==Bots.Task.RALLY,"Fallen responder leaves the team marker intact")
 m=Match.new()
 Bots.handoff(m,3,true)
 var hold=m.Fort.point(0,57.)
 m.command(3,Bots.RALLY,hold)
 var guard=m.u[m.rallies[0][3].helper]
 for j in 150: m.tick(.05)
 check(guard.task==Bots.Task.RALLY and guard.p.distance_to(hold)<4.,"Bot holds a nearby rally instead of marching away")
 m.clock=Bots.RALLY_TIME+.1
 Bots.plan(m,0,false)
 check(guard.task==Bots.Task.ADVANCE,"Expired rally frees the bot")
 for point_to_clear in [Vector2(-23,-14),Vector2(-23,33)]:
  m=Match.new()
  m.humans[3]=true
  # Test the two-stage order against neutral guards. Opposing players stay
  # home so a successful interception cannot be mistaken for a failed order.
  for opponent in m.Roster.members(1): m.humans[opponent]=true
  var site=m.Vale.closest(m,point_to_clear)
  m.command(3,12,site.p)
  var raid=m.rallies[0][3]
  var worker=m.u[raid.worker]
  check(raid.camp==site.id and raid.ends>60. and worker.job!=site.id,"Worker waits for the camp to clear")
  var early=false
  # The worker must wait for the hero and then make a second crossing.
  # Bound both journeys to 210 seconds and stop at the first delivery.
  for j in 4200:
   m.tick(.05)
   m.effects.clear()
   if worker.job==site.id and m.Vale.guarded(m,site): early=true
   if site.owner==0: break
  check(not early and worker.manual and worker.job==site.id,"Worker leaves after the last guard falls")
  check(site.owner==0 and site.claim_end>m.clock,"First harvest secures "+raid.title)
 m=Match.new()
 m.humans[3]=true
 m.command(3,12,Vector2(-23,33))
 var mission=m.rallies[0][3]
 var lost=mission.helper
 m.u[lost].hp=0
 Bots.plan(m,0,false)
 check(mission.helper>=0 and mission.helper!=lost,"Camp rally replaces a fallen helper")
 m.u[3].cd[0]=0
 m.command(3,13,Vector2.ZERO)
 check(mission.worker==-1 and mission.helper>=0,"Auto gather releases the worker without recalling the hero")
 m=Match.new()
 for i in 4: m.humans[i]=true
 m.command(3,12,Vector2(-23,33))
 mission=m.rallies[0][3]
 var reserved=m.u[mission.worker]
 m.clock=mission.ends
 Bots.plan(m,0,false)
 check(m.rallies[0].is_empty() and reserved.job!=mission.camp,"Unanswered order expires without dispatch")
 quit(failures)
