p='bots.gd'
s=open('.tmp/rally/'+p).read()
s=s.replace('const RALLY_TIME=14.','const RALLY_TIME=14.\nconst CAMP_TIME=30.')
i=s.index('# A rally belongs')
j=s.index('static func release_rally',i)
s=s[:i]+'''static func responder_for(sim,team,p):
 var best=null
 var score=INF
 for slot in range(team*4,team*4+3):
  var b=sim.u[slot]
  if not available(sim,b) or b.recall>0: continue
  var distance=b.p.distance_to(p)
  if b.task==Task.SHRINE and p.distance_to(sim.shrine.p)>sim.SHRINE_RADIUS: distance+=25.
  if distance<score:
   best=b
   score=distance
 return best

# Objectives use public landmarks only. Never reveal a hidden enemy or
# a camp's remaining guards through a teammate's marker.
static func objective(sim,t,p,site):
 if site and site.rich: return sim.Vale.RESOURCES[sim.SITES.find(site.k)]+" camp"
 if p.distance_to(sim.shrine.p)<=sim.SHRINE_RADIUS: return "Shrine"
 if p.distance_to(sim.Dragon.DEN)<=12.: return "Dragon"
 for side in 2:
  if p.distance_to(sim.Fort.point(side,81.))<12.:
   return "Defend castle" if side==t else "Assault castle"
 return "Rally"

# Orders travel only in the calling team's snapshot. A queued worker
# stays on the existing job until every guardian at this site falls.
static func rally(sim,a,p,worker=-1):
 if not sim.humans.has(a.id): return false
 if a.call_ready>sim.clock:
  sim.note(a,"Ready in %ds"%ceili(a.call_ready-sim.clock))
  return false
 release_rally(sim,a.id)
 var site=sim.Vale.closest(sim,p)
 var camp=site.id if site and site.rich else -1
 var name=objective(sim,a.t,p,site)
 var helper=responder_for(sim,a.t,p)
 var duration=CAMP_TIME if camp>=0 else RALLY_TIME
 if helper:
  var travel=helper.p.distance_to(p)/sim.STATS[helper.k][1]
  duration=maxf(duration,minf(CAMP_TIME,ceilf(travel)+5.))
  helper.task=Task.RALLY
 a.call_ready=sim.clock+COOLDOWN
 sim.rallies[a.t][a.id]={p=p,ends=sim.clock+duration,started=sim.clock,helper=helper.id if helper else -1,title=name,camp=camp,worker=worker}
 var reply=sim.ROLES[helper.role].capitalize()+" en route" if helper else "Team notified"
 sim.note(a,name+"   ·   "+reply if worker<0 else "Clear camp   ·   Worker queued")
 return true

static func cancel_worker(sim,a,id=-1):
 var order=sim.rallies[a.t].get(a.id)
 if order and (id<0 or order.worker==id): order.worker=-1

static func dispatch(sim,caller,order):
 var worker=sim.u.get(order.worker)
 var site=sim.u.get(order.camp)
 if not worker or worker.hp<=0 or not site or site.hp<=0:
  order.worker=-1
  sim.note(sim.u[caller],"Gather cancelled   ·   Worker or site lost")
 elif not sim.Vale.guarded(sim,site):
  worker.job=site.id
  worker.manual=true
  order.worker=-1
  sim.note(sim.u[caller],order.title+" cleared   ·   Worker sent")

''' +s[j:]
s=s.replace('static func rally_point(sim,b):','static func rally_order(sim,b):').replace('  if order.helper==b.id: return order.p\n return b.p','  if order.helper==b.id: return order\n return null')
s=s.replace('    orders.erase(caller)\n    continue\n   if order.helper<0: continue\n   var responder=sim.u[order.helper]\n   if responder.hp<=0 or sim.humans.has(responder.id):\n    order.helper=-1\n    continue\n   responder.task=Task.RALLY','''    if order.worker>=0: sim.note(sim.u[caller],"Camp order expired   ·   Worker stayed")
    release_rally(sim,caller)
    continue
   if order.worker>=0: dispatch(sim,caller,order)
   if order.helper>=0 and (sim.u[order.helper].hp<=0 or sim.humans.has(order.helper)): order.helper=-1
   if order.helper<0 and order.camp>=0 and order.ends-sim.clock>4.:
    var replacement=responder_for(sim,team,order.p)
    if replacement: order.helper=replacement.id
   if order.helper<0: continue
   sim.u[order.helper].task=Task.RALLY''')
open(p,'w').write(s)
p='match.gd'
s=open('.tmp/rally/'+p).read().replace(' if not field and Vale.guarded(self,site):\n  note(a,"Defeat the site guardians first")',''' if not field and Vale.guarded(self,site):
  if single and site.rich:
   var reserve=null
   var best=INF
   for worker in workers:
    var job=u.get(worker.job)
    if worker.cargo>0 or (job and job.k=="farm"): continue
    var score=worker.p.distance_to(site.p)+(250. if worker.manual else 0.)
    if score<best:
     reserve=worker
     best=score
   if reserve: return Bots.rally(self,a,site.p,reserve.id)
   note(a,"Need a free worker outside the farms")
   return false
  note(a,"Clear the camp or use Shift + Q")''')
s=s.replace('  if not single:\n   worker.job','  if not single:\n   Bots.cancel_worker(self,a,worker.id)\n   worker.job').replace('  nearest.job=site.id','  Bots.cancel_worker(self,a,nearest.id)\n  nearest.job=site.id').replace('  var count=0\n  for worker in u.values():','  Bots.cancel_worker(self,a)\n  var count=0\n  for worker in u.values():')
s=s.replace('  if rallying: dest=Bots.rally_point(self,a)','  var mission=Bots.rally_order(self,a) if rallying else null\n  if mission: dest=mission.p').replace('  var hunting=false','  var hunting=mission!=null and mission.title=="Dragon"').replace('  var clearing=false','  var clearing=mission!=null and mission.camp>=0').replace('   if rallying and b.p.distance_to(dest)>6.: continue','   if rallying and b.p.distance_to(dest)>(10. if clearing or hunting else 6.): continue').replace('   if raiding and b.has("royal"):', '   if clearing and mission and b.get("camp",-1)==mission.camp: score-=16.\n   if raiding and b.has("royal"):')
open(p,'w').write(s)
p='game.gd'
s=open('.tmp/rally/'+p).read().replace('  if e.keycode==KEY_V:', '''  if e.keycode==KEY_Z and not roster and not studying_map():
   if hud.atlas.expanded: rally_at(hud.get_local_mouse_position())
   elif placement<0: issue(sim.Bots.RALLY,aim_point())
   return
  if e.keycode==KEY_V:''')
open(p,'w').write(s)
