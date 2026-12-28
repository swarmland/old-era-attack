def edit(file,pairs):
 p=file+'.gd'
 s=open('.tmp/food/'+p).read()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b,1)
 open(p,'w').write(s)
edit('kingdoms',[('return {fort=', 'return {town=preload("res://population.gd").create(),fort=')])
edit('match',[
 ('const Fort=', 'const Pop=preload("res://population.gd")\nconst Fort='),
 ('"academy"]','"academy","farm"]'),('"academy","tower"]','"academy","tower","farm"]'),('100,55]','100,55,45]'),
 (' "armory":[380',' "farm":[300,0,0,0,1,2.45],"armory":[380'),
 (' if not open_space(p,STATS',' if i==Pop.FIELD and absf(p.y)<13.: return "Farm beside the castle walls"\n if not open_space(p,STATS'),
 (' if k=="villager": a.manual=false',' if k=="villager": a.merge({manual=false,cargo=0,drop=p})\n if k=="farm": a.merge({crop=0,wet=false})'),
 (' Vale.populate(self)',' Vale.populate(self)\n for t in 2: Pop.install(self,t)'),
 (' if i<0 or i>=10: return',' if i<0 or i>=ORDERS.size(): return'),
 (' if i>=6:\n  var error=', ''' var town=crowns[t].town
 if i in [0,3,4]:
  if town.idle>0: town.idle-=1
  elif i==0 and not has(t,"villager"):
   # Recovery when the last food carrier falls. Reassign a troop first.
   var recruit=null
   for b in u.values():
    if Pop.resident(b,t) and not b.has("royal"):
     recruit=b
     break
   if recruit: recruit.hp=0
   elif Pop.census(self,t)>=Pop.LIMIT: return note(a,"Population limit reached")
   else: money[3]=maxi(money[3],Pop.WATER_PER_PERSON)
  else: return note(a,"No idle residents   ·   Check food and water")
 if i>=6:
  var error='''),('   if b.k=="villager" and b.t==t and b.hp>0 and (not worker or not b.manual): worker=b','''   if b.k!="villager" or b.t!=t or b.hp<=0: continue
   if not worker: worker=b
   if b.cargo>0 or (u.has(b.job) and u[b.job].k=="farm"): continue
   if worker.cargo>0 or (u.has(worker.job) and u[worker.job].k=="farm") or not b.manual: worker=b'''),
 (' var site=Vale.closest(self,p)',' var field=Pop.field_at(self,a.t,p)\n var site=field if field else Vale.closest(self,p)\n if field: single=true'),
 (' if Vale.guarded(self,site):',' if not field and Vale.guarded(self,site):'),
 (' note(a,"%s   ·   %d of %d workers"%[Vale.RESOURCES[SITES.find(site.k)],assigned,workers.size()])',' note(a,"%s   ·   %d of %d workers"%["Farm" if field else Vale.RESOURCES[SITES.find(site.k)],assigned,workers.size()])'),
 (' if i==Fort.REINFORCE',' if i==Pop.BUILD and a.role==3: return order(a,Pop.FIELD,p)\n if i==Fort.REINFORCE'),
 (' var wave=int(clock/8)',' Pop.govern(self,t)\n var wave=int(clock/8)'),
 (' if workers<5 and money[0]>=20:', ' if workers<7 and money[0]>=20:'),
 ('  workers+=1\n if workers<4','  if crowns[t].town.idle>0: workers+=1\n if workers<5'),
 ('for j in 4: bank[j]+= [3,2,1,1][j]','for j in 3: bank[j]+= [3,2,1][j]'),
 ('  for t in 2: Fort.develop(self,t)','  for t in 2:\n   Pop.update(self,t)\n   Fort.develop(self,t)')])
edit('vale',[(' var site=sim.u.get(a.job)\n if not site',''' var site=sim.u.get(a.job)
 if a.cargo>0 or (site and site.hp>0 and site.k=="farm"):
  return sim.Pop.work(sim,a,site,dt,rate)
 if not site''')])
edit('stronghold',[(' sim.banks[t][0]-=60',' if sim.crowns[t].town.idle<2: return sim.note(king,"Guards need two idle residents")\n sim.crowns[t].town.idle-=2\n sim.banks[t][0]-=60'),
 ('  if b.t==t and b.k=="villager": workers.append(b)','''  if b.t==t and b.k=="villager" and b.cargo==0:
   var job=sim.u.get(b.job)
   if not job or (job.k!="farm" and (job.k!="water" or job.rich or sim.banks[t][3]>=60)): workers.append(b)'''),
 ('   var dist=b.p.distance_to(point(t,MUSTER))','   var dist=b.p.distance_to(point(t,MUSTER))-(30. if b.k=="water" else 0.)'),
 (' if sites.size()>=3 or f.ready: f.focus=-1',''' if sites.size()>=3 or f.ready: f.focus=-1
 sites.sort_custom(func(a,b): return a.k=="water" and b.k!="water")''')])
