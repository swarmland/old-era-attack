extends SceneTree
const Match=preload("res://match.gd")
const Bots=preload("res://bots.gd")
var failures=0

func check(ok,message):
 if ok: print("PASS ",message)
 else:
  failures+=1
  push_error(message)

func _initialize():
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
 Bots.plan(m,0,true,false)
 check(m.u[2].task==Bots.Task.SHRINE,"Wizard covers the player's shrine rotation")
 m.u[2].hp=0
 Bots.plan(m,0,true,false)
 check(m.u[1].task==Bots.Task.SHRINE,"Last combat bot replaces fallen runner")
 warrior.p=m.shrine.p
 Bots.plan(m,0,true,false)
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
 Bots.plan(m,0,false,false)
 check(m.u[1].escort==-1,"Timed escort returns to normal tasks")
 warrior.hp=50
 Bots.plan(m,0,false,false)
 check(m.u[2].escort==0,"Wounded player attracts nearby Wizard")
 m.tick(.05)
 check(warrior.hp>75,"Wizard heals injured player")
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
 Bots.plan(m,0,true,false)
 check(responder.task==Bots.Task.RALLY and [m.u[0].task,m.u[1].task,m.u[2].task].count(Bots.Task.SHRINE)==0,"A shrine rally covers the normal rotation")
 var distance=responder.p.distance_to(point)
 for j in 60: m.tick(.05)
 check(responder.p.distance_to(point)<distance-3.,"Responder moves toward the flag")
 Bots.handoff(m,responder.id,true)
 check(flag.helper==-1 and responder.task==Bots.Task.ADVANCE,"Player takeover releases the responder")
 m.clock=Bots.RALLY_TIME
 Bots.plan(m,0,false,false)
 check(m.rallies[0].is_empty(),"Expired flags disappear")
 m=Match.new()
 for id in 8: Bots.handoff(m,id,true)
 m.command(4,Bots.RALLY,Vector2(500,500))
 check(m.rallies[1][4].helper==-1 and m.rallies[1][4].p==Vector2(51,28),"Full human teams keep a bounded rally marker")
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
 Bots.plan(m,0,false,false)
 check(m.rallies[0][0].helper==-1 and m.u[second].task==Bots.Task.RALLY,"Fallen responder leaves the team marker intact")
 m=Match.new()
 Bots.handoff(m,3,true)
 var hold=Vector2(-18,0)
 m.command(3,Bots.RALLY,hold)
 var guard=m.u[m.rallies[0][3].helper]
 for j in 150: m.tick(.05)
 check(guard.task==Bots.Task.RALLY and guard.p.distance_to(hold)<4.,"Bot holds a nearby rally instead of marching away")
 m.clock=Bots.RALLY_TIME+.1
 Bots.plan(m,0,false,false)
 check(guard.task==Bots.Task.ADVANCE,"Expired rally frees the bot")
 quit(failures)
