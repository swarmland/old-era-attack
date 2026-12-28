exec(open('.tmp/recruit/base.py').read())
edit('population',(('# Idle residents','const LIMIT'),''),('const WATER_PER_PERSON=3','const SPRING_CREW=2'),((' return {idle=','static func farming'),''' return {food=60,harvest_at=PERIOD,claims=0,staffing={},supplied=0,delivered=0}

'''),('b.k in JOBS','(b.k in JOBS or b.k in ["warship","transport"])'),(' var n=sim.crowns[t].town.idle',' var n=0'),(('static func access','static func irrigation'),'''static func capacity(sim,t):
 return mini(LIMIT,15+45*sim.crowns[t].town.supplied)

# Only count workers who have arrived. A deposit resting between harvests
# keeps supplying the city as long as the crew and claim remain in place.
static func supply(sim,t,workers):
 var town=sim.crowns[t].town
 var staffing={}
 for id in sim.crowns[t].fort.sites:
  var site=sim.u.get(id)
  if site and site.k=="water" and site.hp>0 and site.owner==t and site.claim_end>sim.clock:
   staffing[id]=0
 for a in workers:
  if not staffing.has(a.job) or a.has("directive") or a.cargo>0: continue
  if a.p.distance_to(sim.u[a.job].p)<sim.Vale.GATHER_RANGE: staffing[a.job]+=1
 town.staffing=staffing
 town.claims=staffing.size()
 town.supplied=0
 for count in staffing.values():
  if count>=SPRING_CREW: town.supplied+=1

'''),(('static func watered','static func pause_reason'),'''static func watered(sim,t):
 return mini(plots(sim.crowns[t].town),sim.banks[t][3]/irrigation(sim.crowns[t].fort))

'''),('watered(sim,t,census(sim,t))','watered(sim,t)'),(('static func rate','static func install'),''),(('static func starve',' for i in fields.size():'),'''static func update(sim,t):
 var town=sim.crowns[t].town
 var bank=sim.banks[t]
 var workers=[]
 var fields=[]
 for b in sim.u.values():
  if b.hp<=0 or b.t!=t: continue
  if b.k=="villager": workers.append(b)
  if b.k=="farm": fields.append(b)
 supply(sim,t,workers)
 var harvest=sim.clock>=town.harvest_at
 if harvest:
  town.harvest_at=(floorf(sim.clock/PERIOD)+1.)*PERIOD
  # A city that lost its final worker can afford to restart its farm.
  if workers.is_empty() and town.food<Production.FOOD: town.food=Production.FOOD
 var supply_count=watered(sim,t)
 var slots=plots(town)
'''),('field.pause=pause_reason(i,supply,slots)','field.pause=pause_reason(i,supply_count,slots)'),('if meal and field.wet','if harvest and field.wet'),((' if n>=capacity(sim,t):','static func govern'),'\n'))
edit('match',('if bank[3]<Pop.WATER_PER_PERSON:','if bank[3]<Pop.IRRIGATION:'))
edit('playtest/session',('losses=t.losses,idle=t.idle','population=m.Pop.census(m,0),capacity=m.Pop.capacity(m,0)'))
edit('playtest/controller',('town.idle>0','town.food>=m.Production.FOOD and m.Pop.census(m,0)<m.Pop.capacity(m,0)'))
edit('balance',('population=peak_population,famine=[m.crowns[0].town.losses,m.crowns[1].town.losses],','population=peak_population,'))
edit('stronghold',('   assigned[worker.job]=true','   assigned[worker.job]=assigned.get(worker.job,0)+1'),('   assigned[site.id]=true\n   break','''   assigned[site.id]=1
   break
 # Cover distinct research sites first. Then complete water crews.
 for site in sites:
  if site.k!="water" or not assigned.has(site.id): continue
  for worker in workers:
   if assigned[site.id]>=sim.Pop.SPRING_CREW: break
   if worker.manual: continue
   worker.job=site.id
   worker.manual=true
   assigned[site.id]+=1'''))
