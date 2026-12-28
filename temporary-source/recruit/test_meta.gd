extends SceneTree
const Match=preload("res://match.gd")
const Bots=preload("res://bots.gd")
const Roster=preload("res://roster.gd")
var failures=0

func check(ok,message):
 if ok: print("PASS ",message)
 else:
  failures+=1
  push_error(message)

func decide(m,a):
 Bots.plan(m,a.t,false)
 return m.plan_turn(a,true,false)

func scenario(t):
 var m=Match.new()
 var a=m.u[Roster.slot(t,Roster.SHOOTER)]
 var read=m.siege_reads[t]
 m.crowns[t].fort.ready=true
 a.p=Vector2.ZERO
 var rear=m.spawn("siege",t,m.Fort.point(t,65.))
 rear.job=-2
 var lead=m.spawn("siege",t,m.Fort.point(1-t,4.))
 lead.job=-2
 var threat=m.spawn("siege",1-t,m.Fort.point(t,77.,39.*(1-2*t)))
 threat.job=-2
 read.observe(m,t)
 check(read.threatened,"Standing towers reveal the incoming wave before a scout arrives")
 for b in m.u.values():
  if b.t==t and b.k=="tower" and b.p.distance_to(threat.p)<m.sight_radius(b): b.hp=0
 read.observe(m,t)
 var plan=decide(m,a)
 check(not read.threatened and plan.screening and plan.destination.distance_to(lead.p)<5.,"Unseen push leaves Shooter covering lead wave")
 check(a.escort==-1 and a.task==Bots.Task.ESCORT,"Screen does not reserve a human escort slot")
 lead.hp=0
 check(decide(m,a).raiding,"Lost engine releases screen immediately")
 read.observe(m,t)
 check(decide(m,a).raiding,"Fresh wave behind front does not pull Shooter back")
 var scout=m.spawn("scout",t,threat.p)
 threat.job=-1
 read.observe(m,t)
 check(not read.threatened,"Ordinary siege cannot bait the royal response")
 threat.job=-2
 read.observe(m,t)
 plan=decide(m,a)
 check(plan.intercepting and a.recall>0 and a.task==Bots.Task.DEFEND,"Scout buys a recall against a royal wave")
 check(decide(m,m.u[Roster.slot(t,Roster.WARRIOR)]).raiding,"Warrior maintains pressure")
 a.recall=0
 a.return_cd=10
 scout.hp=0
 read.observe(m,t)
 check(not read.threatened and decide(m,a).raiding,"Losing sight drops the defensive assignment")
 a.p=threat.p+Vector2(11,0)
 var decoy=m.spawn("soldier",1-t,a.p+Vector2(1,0))
 read.observe(m,t)
 plan=decide(m,a)
 m.indexing=true
 for b in m.u.values(): m.index_unit(b)
 var target=m.select_target(a,m.troop_stats(a),plan,true,false)
 m.reset_index()
 check(plan.intercepting and target==threat,"Responder prioritizes visible engine over nearby soldier")
 decoy.hp=0
 a.task=Bots.Task.RALLY
 check(m.plan_turn(a,true,false).rallying and a.task==Bots.Task.RALLY,"Player rally overrides interception")
 a.escort=Roster.slot(t,Roster.WARRIOR)
 a.task=Bots.Task.ESCORT
 check(m.plan_turn(a,true,false).escort,"Player backup overrides interception")
 a.escort=-1
 scout.hp=1
 a.p=m.Fort.point(1-t,m.Fort.FRONT)
 m.u[m.crowns[1-t].fort.gate].hp=0
 read.observe(m,t)
 check(read.threatened and decide(m,a).raiding,"At an open enemy gate the Shooter commits to the finish")
 m.crowns[t].fort.alarm=10.
 m.crowns[t].fort.rally_home=10.
 plan=decide(m,a)
 check(a.task==Bots.Task.DEFEND and not plan.raiding,"King's home call takes precedence")

func _initialize():
 for t in 2: scenario(t)
 quit(1 if failures else 0)
